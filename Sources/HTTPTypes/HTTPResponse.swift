// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2023 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import IETF_RFC_9110
import IETF_RFC_9110_Additional_Status_Codes

public struct HTTPResponse: Sendable, Hashable {
    public struct Status: Sendable, Hashable, ExpressibleByIntegerLiteral, CustomStringConvertible {
        public let code: Int

        public let reasonPhrase: String

        public init(code: Int, reasonPhrase: String = "") {
            precondition((0...999).contains(code), "Invalid status code")
            self.init(IETF.RFC.`9110`.Status(code), Self.legalizingReasonPhrase(reasonPhrase))
        }

        public init(integerLiteral value: Int) {
            self.init(code: value)
        }

        init(_ status: IETF.RFC.`9110`.Status, _ reasonPhrase: String) {
            self.code = status.code
            self.reasonPhrase = reasonPhrase
        }

        @frozen public enum Kind {
            case invalid
            case informational
            case successful
            case redirection
            case clientError
            case serverError
        }

        public var kind: Kind {
            let status = IETF.RFC.`9110`.Status(self.code)
            if status.isInformational { return .informational }
            if status.isSuccessful { return .successful }
            if status.isRedirection { return .redirection }
            if status.isClientError { return .clientError }
            return status.isServerError ? .serverError : .invalid
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(self.code)
        }

        public static func == (lhs: Status, rhs: Status) -> Bool {
            lhs.code == rhs.code
        }

        public var description: String {
            "\(self.code) \(self.reasonPhrase)"
        }

        var fieldValue: String {
            String(String(1000 + self.code).dropFirst())
        }

        static func isValidStatus(_ status: String) -> Bool {
            status.count == 3 && status.utf8.allSatisfy { (0x30...0x39).contains($0) }
        }

        static func isValidReasonPhrase(_ reasonPhrase: String) -> Bool {
            reasonPhrase.utf8.allSatisfy { $0 == 0x09 || $0 >= 0x20 && $0 != 0x7F }
        }

        static func legalizingReasonPhrase(_ reasonPhrase: String) -> String {
            guard !self.isValidReasonPhrase(reasonPhrase) else {
                return reasonPhrase
            }
            var string = ""
            string.unicodeScalars.append(
                contentsOf: reasonPhrase.unicodeScalars.lazy.map { scalar -> Unicode.Scalar in
                    scalar.value == 0x09 || (0x20...0xFF).contains(scalar.value) && scalar.value != 0x7F ? scalar : " "
                }
            )
            return string
        }
    }

    public var status: Status {
        get {
            Status(
                IETF.RFC.`9110`.Status(self.pseudoHeaderFields.status.value.utf8.reduce(0) { $0 * 10 + Int($1 - 0x30) }),
                self.pseudoHeaderFields.reasonPhrase
            )
        }
        set {
            self.pseudoHeaderFields.status.octets = HTTPField.Value(unchecked: newValue.fieldValue)
            self.pseudoHeaderFields.reasonPhrase = newValue.reasonPhrase
        }
    }

    public struct PseudoHeaderFields: Sendable, Hashable {
        // SAFETY: the storage is private to a value that writes it only while it holds the one reference.
        private final class _Storage: @unchecked Sendable, Hashable {
            var status: HTTPField
            var reasonPhrase: String

            init(status: HTTPField, reasonPhrase: String) {
                self.status = status
                self.reasonPhrase = reasonPhrase
            }

            func copy() -> Self {
                .init(
                    status: self.status,
                    reasonPhrase: self.reasonPhrase
                )
            }

            static func == (lhs: _Storage, rhs: _Storage) -> Bool {
                lhs.status == rhs.status
            }

            func hash(into hasher: inout Hasher) {
                hasher.combine(self.status)
            }
        }

        private var _storage: _Storage

        public var status: HTTPField {
            get {
                self._storage.status
            }
            set {
                precondition(newValue.name == .status, "Cannot change pseudo-header field name")
                precondition(Status.isValidStatus(newValue.value), "Invalid status code")

                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.status = newValue
            }
        }

        var reasonPhrase: String {
            get {
                self._storage.reasonPhrase
            }
            set {
                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.reasonPhrase = newValue
            }
        }

        private init(status: HTTPField) {
            self._storage = .init(status: status, reasonPhrase: "")
        }

        init(status: Status) {
            self._storage = .init(
                status: HTTPField(name: .status, uncheckedValue: HTTPField.Value(unchecked: status.fieldValue)),
                reasonPhrase: status.reasonPhrase
            )
        }
    }

    public var pseudoHeaderFields: PseudoHeaderFields

    public var headerFields: HTTPFields

    public init(status: Status, headerFields: HTTPFields = [:]) {
        self.pseudoHeaderFields = .init(status: status)
        self.headerFields = headerFields
    }
}

extension HTTPResponse: CustomDebugStringConvertible {
    public var debugDescription: String {
        "\(self.status)"
    }
}

#if !hasFeature(Embedded)

    extension HTTPResponse.PseudoHeaderFields: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(self.status)
        }

        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            var status: HTTPField?
            while !container.isAtEnd {
                let field = try container.decode(HTTPField.self)
                switch field.name {
                case .status:
                    guard status == nil else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "Multiple \":status\" pseudo header fields"
                        )
                    }
                    status = field

                default:
                    guard field.name.rawName.utf8.first == UInt8(ascii: ":") else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "\"\(field)\" is not a pseudo header field"
                        )
                    }
                }
            }
            guard let status else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "\":status\" pseudo header field is missing"
                )
            }
            guard HTTPResponse.Status.isValidStatus(status.value) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "\"\(status.value)\" is not a valid status code"
                )
            }
            self.init(status: status)
        }
    }

    extension HTTPResponse: Codable {
        enum CodingKeys: String, CodingKey {
            case pseudoHeaderFields
            case headerFields
            case reasonPhrase
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.pseudoHeaderFields, forKey: .pseudoHeaderFields)
            try container.encode(self.pseudoHeaderFields.reasonPhrase, forKey: .reasonPhrase)
            try container.encode(self.headerFields, forKey: .headerFields)
        }

        private enum DecodingError: Swift.Error {
            case invalidReasonPhrase(String)
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.pseudoHeaderFields = try container.decode(PseudoHeaderFields.self, forKey: .pseudoHeaderFields)
            let reasonPhrase = try container.decode(String.self, forKey: .reasonPhrase)
            guard Status.isValidReasonPhrase(reasonPhrase) else {
                throw DecodingError.invalidReasonPhrase(reasonPhrase)
            }
            self.pseudoHeaderFields.reasonPhrase = reasonPhrase
            self.headerFields = try container.decode(HTTPFields.self, forKey: .headerFields)
        }
    }

#endif

extension HTTPResponse.Status {
    public static var `continue`: Self { .init(.`continue`, "Continue") }

    public static var switchingProtocols: Self { .init(.switchingProtocols, "Switching Protocols") }

    public static var earlyHints: Self { .init(.earlyHints, "Early Hints") }

    public static var ok: Self { .init(.ok, "OK") }

    public static var created: Self { .init(.created, "Created") }

    public static var accepted: Self { .init(.accepted, "Accepted") }

    public static var nonAuthoritativeInformation: Self { .init(.nonAuthoritativeInformation, "Non-Authoritative Information") }

    public static var noContent: Self { .init(.noContent, "No Content") }

    public static var resetContent: Self { .init(.resetContent, "Reset Content") }

    public static var partialContent: Self { .init(.partialContent, "Partial Content") }

    public static var multipleChoices: Self { .init(.multipleChoices, "Multiple Choices") }

    public static var movedPermanently: Self { .init(.movedPermanently, "Moved Permanently") }

    public static var found: Self { .init(.found, "Found") }

    public static var seeOther: Self { .init(.seeOther, "See Other") }

    public static var notModified: Self { .init(.notModified, "Not Modified") }

    public static var temporaryRedirect: Self { .init(.temporaryRedirect, "Temporary Redirect") }

    public static var permanentRedirect: Self { .init(.permanentRedirect, "Permanent Redirect") }

    public static var badRequest: Self { .init(.badRequest, "Bad Request") }

    public static var unauthorized: Self { .init(.unauthorized, "Unauthorized") }

    public static var forbidden: Self { .init(.forbidden, "Forbidden") }

    public static var notFound: Self { .init(.notFound, "Not Found") }

    public static var methodNotAllowed: Self { .init(.methodNotAllowed, "Method Not Allowed") }

    public static var notAcceptable: Self { .init(.notAcceptable, "Not Acceptable") }

    public static var proxyAuthenticationRequired: Self { .init(.proxyAuthenticationRequired, "Proxy Authentication Required") }

    public static var requestTimeout: Self { .init(.requestTimeout, "Request Timeout") }

    public static var conflict: Self { .init(.conflict, "Conflict") }

    public static var gone: Self { .init(.gone, "Gone") }

    public static var lengthRequired: Self { .init(.lengthRequired, "Length Required") }

    public static var preconditionFailed: Self { .init(.preconditionFailed, "Precondition Failed") }

    public static var contentTooLarge: Self { .init(.contentTooLarge, "Content Too Large") }

    public static var uriTooLong: Self { .init(.uriTooLong, "URI Too Long") }

    public static var unsupportedMediaType: Self { .init(.unsupportedMediaType, "Unsupported Media Type") }

    public static var rangeNotSatisfiable: Self { .init(.rangeNotSatisfiable, "Range Not Satisfiable") }

    public static var expectationFailed: Self { .init(.expectationFailed, "Expectation Failed") }

    public static var misdirectedRequest: Self { .init(.misdirectedRequest, "Misdirected Request") }

    public static var unprocessableContent: Self { .init(.unprocessableContent, "Unprocessable Content") }

    public static var tooEarly: Self { .init(.tooEarly, "Too Early") }

    public static var upgradeRequired: Self { .init(.upgradeRequired, "Upgrade Required") }

    public static var preconditionRequired: Self { .init(.preconditionRequired, "Precondition Required") }

    public static var tooManyRequests: Self { .init(.tooManyRequests, "Too Many Requests") }

    public static var requestHeaderFieldsTooLarge: Self { .init(.requestHeaderFieldsTooLarge, "Request Header Fields Too Large") }

    public static var unavailableForLegalReasons: Self { .init(.unavailableForLegalReasons, "Unavailable For Legal Reasons") }

    public static var internalServerError: Self { .init(.internalServerError, "Internal Server Error") }

    public static var notImplemented: Self { .init(.notImplemented, "Not Implemented") }

    public static var badGateway: Self { .init(.badGateway, "Bad Gateway") }

    public static var serviceUnavailable: Self { .init(.serviceUnavailable, "Service Unavailable") }

    public static var gatewayTimeout: Self { .init(.gatewayTimeout, "Gateway Timeout") }

    public static var httpVersionNotSupported: Self { .init(.httpVersionNotSupported, "HTTP Version Not Supported") }

    public static var networkAuthenticationRequired: Self { .init(.networkAuthenticationRequired, "Network Authentication Required") }
}
