// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import IETF_RFC
import IETF_RFC_9113

struct HTTPParsedFields {
    private var pseudo: [IETF.RFC.`9113`.Field.Pseudo: HTTPField.Value] = [:]

    private var contentLength: HTTPField.Value?
    private var contentDisposition: HTTPField.Value?
    private var location: HTTPField.Value?

    private var fields: HTTPFields

    enum ParsingError: Swift.Error {
        case invalidName
        case invalidPseudoName
        case invalidPseudoValue
        case multiplePseudo
        case pseudoNotFirst

        case requestWithoutMethod
        case invalidMethod
        case requestWithResponsePseudo

        case responseWithoutStatus
        case invalidStatus
        case responseWithRequestPseudo

        case trailerFieldsWithPseudo

        case multipleContentLength
        case multipleContentDisposition
        case multipleLocation
    }

    init() {
        self.fields = .init()
    }

    init(parsed: [HTTPFields.Element]) throws {
        self.fields = .init()
        self.fields.reserveCapacity(parsed.count)
        for field in parsed {
            try self.add(field: field)
        }
    }

    mutating func add(field: HTTPField) throws {
        if field.name.isPseudo {
            if !self.fields.isEmpty {
                throw ParsingError.pseudoNotFirst
            }
            guard let name = IETF.RFC.`9113`.Field.Pseudo(name: field.name.rawName) else {
                throw ParsingError.invalidPseudoName
            }
            guard self.pseudo.updateValue(field.octets, forKey: name) == nil else {
                throw ParsingError.multiplePseudo
            }
        } else {
            switch field.name {
            case .contentLength:
                if let contentLength = self.contentLength, contentLength != field.octets {
                    throw ParsingError.multipleContentLength
                }
                self.contentLength = field.octets

            case .contentDisposition:
                if let contentDisposition = self.contentDisposition, contentDisposition != field.octets {
                    throw ParsingError.multipleContentDisposition
                }
                self.contentDisposition = field.octets

            case .location:
                if let location = self.location, location != field.octets {
                    throw ParsingError.multipleLocation
                }
                self.location = field.octets

            default:
                break
            }
            self.fields.append(field)
        }
    }

    var request: HTTPRequest {
        get throws {
            guard let method = self.pseudo[.method] else {
                throw ParsingError.requestWithoutMethod
            }
            guard let requestMethod = HTTPRequest.Method(method.string) else {
                throw ParsingError.invalidMethod
            }
            if self.pseudo[.status] != nil {
                throw ParsingError.requestWithResponsePseudo
            }
            var request = HTTPRequest(
                method: requestMethod,
                scheme: self.pseudo[.scheme],
                authority: self.pseudo[.authority],
                path: self.pseudo[.path],
                headerFields: self.fields
            )
            if let extendedConnectProtocol = self.pseudo[.protocol] {
                request.pseudoHeaderFields.extendedConnectProtocol = HTTPField(
                    name: .protocol,
                    uncheckedValue: extendedConnectProtocol
                )
            }
            return request
        }
    }

    var response: HTTPResponse {
        get throws {
            guard let statusString = self.pseudo[.status]?.string else {
                throw ParsingError.responseWithoutStatus
            }
            if self.pseudo.count > 1 {
                throw ParsingError.responseWithRequestPseudo
            }
            guard HTTPResponse.Status.isValidStatus(statusString), let code = Int(statusString) else {
                throw ParsingError.invalidStatus
            }
            return HTTPResponse(status: .init(code: code), headerFields: self.fields)
        }
    }

    var trailerFields: HTTPFields {
        get throws {
            if !self.pseudo.isEmpty {
                throw ParsingError.trailerFieldsWithPseudo
            }
            return self.fields
        }
    }
}

extension HTTPRequest {
    fileprivate init(
        method: Method,
        scheme: HTTPField.Value?,
        authority: HTTPField.Value?,
        path: HTTPField.Value?,
        headerFields: HTTPFields
    ) {
        let methodField = HTTPField(name: .method, uncheckedValue: HTTPField.Value(unchecked: method.description))
        let schemeField = scheme.map { HTTPField(name: .scheme, uncheckedValue: $0) }
        let authorityField = authority.map { HTTPField(name: .authority, uncheckedValue: $0) }
        let pathField = path.map { HTTPField(name: .path, uncheckedValue: $0) }
        self.pseudoHeaderFields = .init(
            method: methodField,
            scheme: schemeField,
            authority: authorityField,
            path: pathField
        )
        self.headerFields = headerFields
    }
}

extension HTTPRequest {
    public init(parsed fields: [HTTPField]) throws {
        let parsedFields = try HTTPParsedFields(parsed: fields)
        self = try parsedFields.request
    }
}

extension HTTPResponse {
    public init(parsed fields: [HTTPField]) throws {
        let parsedFields = try HTTPParsedFields(parsed: fields)
        self = try parsedFields.response
    }
}

extension HTTPFields {
    public init(parsedTrailerFields fields: [HTTPField]) throws {
        let parsedFields = try HTTPParsedFields(parsed: fields)
        self = try parsedFields.trailerFields
    }
}
