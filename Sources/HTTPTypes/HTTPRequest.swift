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

import IETF_RFC_10008
import IETF_RFC_9110

public struct HTTPRequest: Sendable, Hashable {
    public struct Method: Sendable, Hashable, RawRepresentable, LosslessStringConvertible {
        public let rawValue: String

        public init?(_ method: String) {
            guard HTTPField.isToken(method.utf8) else {
                return nil
            }
            self.init(unchecked: method)
        }

        public init?(rawValue: String) {
            self.init(rawValue)
        }

        init(unchecked method: String) {
            self.rawValue = method
        }

        init(_ method: IETF.RFC.`9110`.Method) {
            self.rawValue = method.rawValue
        }

        public var description: String {
            self.rawValue
        }
    }

    public var method: Method {
        get {
            Method(unchecked: self.pseudoHeaderFields.method.value)
        }
        set {
            self.pseudoHeaderFields.method.octets = HTTPField.Value(unchecked: newValue.description)
        }
    }

    public var scheme: String? {
        get {
            self.pseudoHeaderFields.scheme?.value
        }
        set {
            if let newValue {
                if var field = pseudoHeaderFields.scheme {
                    field.value = newValue
                    self.pseudoHeaderFields.scheme = field
                } else {
                    self.pseudoHeaderFields.scheme = HTTPField(name: .scheme, value: newValue)
                }
            } else {
                self.pseudoHeaderFields.scheme = nil
            }
        }
    }

    public var authority: String? {
        get {
            self.pseudoHeaderFields.authority?.value
        }
        set {
            if let newValue {
                if var field = pseudoHeaderFields.authority {
                    field.value = newValue
                    self.pseudoHeaderFields.authority = field
                } else {
                    self.pseudoHeaderFields.authority = HTTPField(name: .authority, value: newValue)
                }
            } else {
                self.pseudoHeaderFields.authority = nil
            }
        }
    }

    public var path: String? {
        get {
            self.pseudoHeaderFields.path?.value
        }
        set {
            if let newValue {
                if var field = pseudoHeaderFields.path {
                    field.value = newValue
                    self.pseudoHeaderFields.path = field
                } else {
                    self.pseudoHeaderFields.path = HTTPField(name: .path, value: newValue)
                }
            } else {
                self.pseudoHeaderFields.path = nil
            }
        }
    }

    public var extendedConnectProtocol: String? {
        get {
            self.pseudoHeaderFields.extendedConnectProtocol?.value
        }
        set {
            if let newValue {
                if var field = pseudoHeaderFields.extendedConnectProtocol {
                    field.value = newValue
                    self.pseudoHeaderFields.extendedConnectProtocol = field
                } else {
                    self.pseudoHeaderFields.extendedConnectProtocol = HTTPField(name: .protocol, value: newValue)
                }
            } else {
                self.pseudoHeaderFields.extendedConnectProtocol = nil
            }
        }
    }

    public struct PseudoHeaderFields: Sendable, Hashable {
        // SAFETY: the storage is private to a value that writes it only while it holds the one reference.
        private final class _Storage: @unchecked Sendable, Hashable {
            var method: HTTPField
            var scheme: HTTPField?
            var authority: HTTPField?
            var path: HTTPField?
            var extendedConnectProtocol: HTTPField?

            init(
                method: HTTPField,
                scheme: HTTPField?,
                authority: HTTPField?,
                path: HTTPField?,
                extendedConnectProtocol: HTTPField?
            ) {
                self.method = method
                self.scheme = scheme
                self.authority = authority
                self.path = path
                self.extendedConnectProtocol = extendedConnectProtocol
            }

            func copy() -> Self {
                .init(
                    method: self.method,
                    scheme: self.scheme,
                    authority: self.authority,
                    path: self.path,
                    extendedConnectProtocol: self.extendedConnectProtocol
                )
            }

            static func == (lhs: _Storage, rhs: _Storage) -> Bool {
                lhs.method == rhs.method && lhs.scheme == rhs.scheme && lhs.authority == rhs.authority
                    && lhs.path == rhs.path && lhs.extendedConnectProtocol == rhs.extendedConnectProtocol
            }

            func hash(into hasher: inout Hasher) {
                hasher.combine(self.method)
                hasher.combine(self.scheme)
                hasher.combine(self.authority)
                hasher.combine(self.path)
                hasher.combine(self.extendedConnectProtocol)
            }
        }

        private var _storage: _Storage

        public var method: HTTPField {
            get {
                self._storage.method
            }
            set {
                precondition(newValue.name == .method, "Cannot change pseudo-header field name")
                precondition(newValue.octets.isValidToken, "Invalid character in method field")

                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.method = newValue
            }
        }

        public var scheme: HTTPField? {
            get {
                self._storage.scheme
            }
            set {
                if let name = newValue?.name {
                    precondition(name == .scheme, "Cannot change pseudo-header field name")
                }

                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.scheme = newValue
            }
        }

        public var authority: HTTPField? {
            get {
                self._storage.authority
            }
            set {
                if let name = newValue?.name {
                    precondition(name == .authority, "Cannot change pseudo-header field name")
                }

                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.authority = newValue
            }
        }

        public var path: HTTPField? {
            get {
                self._storage.path
            }
            set {
                if let name = newValue?.name {
                    precondition(name == .path, "Cannot change pseudo-header field name")
                }

                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.path = newValue
            }
        }

        public var extendedConnectProtocol: HTTPField? {
            get {
                self._storage.extendedConnectProtocol
            }
            set {
                if let name = newValue?.name {
                    precondition(name == .protocol, "Cannot change pseudo-header field name")
                }

                if !isKnownUniquelyReferenced(&self._storage) {
                    self._storage = self._storage.copy()
                }
                self._storage.extendedConnectProtocol = newValue
            }
        }

        init(
            method: HTTPField,
            scheme: HTTPField?,
            authority: HTTPField?,
            path: HTTPField?,
            extendedConnectProtocol: HTTPField? = nil
        ) {
            self._storage = .init(
                method: method,
                scheme: scheme,
                authority: authority,
                path: path,
                extendedConnectProtocol: extendedConnectProtocol
            )
        }
    }

    public var pseudoHeaderFields: PseudoHeaderFields

    public var headerFields: HTTPFields

    public init(method: Method, scheme: String?, authority: String?, path: String?, headerFields: HTTPFields = [:]) {
        let methodField = HTTPField(name: .method, uncheckedValue: HTTPField.Value(unchecked: method.description))
        let schemeField = scheme.map { HTTPField(name: .scheme, value: $0) }
        let authorityField = authority.map { HTTPField(name: .authority, value: $0) }
        let pathField = path.map { HTTPField(name: .path, value: $0) }
        self.pseudoHeaderFields = .init(
            method: methodField,
            scheme: schemeField,
            authority: authorityField,
            path: pathField
        )
        self.headerFields = headerFields
    }
}

extension HTTPRequest: CustomDebugStringConvertible {
    public var debugDescription: String {
        "(\(self.pseudoHeaderFields.method.value)) \((self.pseudoHeaderFields.scheme?.value).map { "\($0)://" } ?? "")\(self.pseudoHeaderFields.authority?.value ?? "")\(self.pseudoHeaderFields.path?.value ?? "")"
    }
}

#if !hasFeature(Embedded)

    extension HTTPRequest.PseudoHeaderFields: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(self.method)
            if let scheme = self.scheme {
                try container.encode(scheme)
            }
            if let authority = self.authority {
                try container.encode(authority)
            }
            if let path = self.path {
                try container.encode(path)
            }
            if let extendedConnectProtocol = self.extendedConnectProtocol {
                try container.encode(extendedConnectProtocol)
            }
        }

        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            var method: HTTPField?
            var scheme: HTTPField?
            var authority: HTTPField?
            var path: HTTPField?
            var extendedConnectProtocol: HTTPField?
            while !container.isAtEnd {
                let field = try container.decode(HTTPField.self)
                switch field.name {
                case .method:
                    guard method == nil else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "Multiple \":method\" pseudo header fields"
                        )
                    }
                    method = field

                case .scheme:
                    guard scheme == nil else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "Multiple \":scheme\" pseudo header fields"
                        )
                    }
                    scheme = field

                case .authority:
                    guard authority == nil else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "Multiple \":authority\" pseudo header fields"
                        )
                    }
                    authority = field

                case .path:
                    guard path == nil else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "Multiple \":path\" pseudo header fields"
                        )
                    }
                    path = field

                case .protocol:
                    guard extendedConnectProtocol == nil else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "Multiple \":protocol\" pseudo header fields"
                        )
                    }
                    extendedConnectProtocol = field

                default:
                    guard field.name.rawName.utf8.first == UInt8(ascii: ":") else {
                        throw DecodingError.dataCorruptedError(
                            in: container,
                            debugDescription: "\"\(field)\" is not a pseudo header field"
                        )
                    }
                }
            }
            guard let method else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "\":method\" pseudo header field is missing"
                )
            }
            guard method.octets.isValidToken else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "\"\(method.value)\" is not a valid method"
                )
            }
            self.init(
                method: method,
                scheme: scheme,
                authority: authority,
                path: path,
                extendedConnectProtocol: extendedConnectProtocol
            )
        }
    }

    extension HTTPRequest: Codable {
        enum CodingKeys: String, CodingKey {
            case pseudoHeaderFields
            case headerFields
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.pseudoHeaderFields, forKey: .pseudoHeaderFields)
            try container.encode(self.headerFields, forKey: .headerFields)
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.pseudoHeaderFields = try container.decode(PseudoHeaderFields.self, forKey: .pseudoHeaderFields)
            self.headerFields = try container.decode(HTTPFields.self, forKey: .headerFields)
        }
    }

#endif

extension HTTPRequest.Method {
    public static var get: Self { .init(.get) }

    public static var head: Self { .init(.head) }

    public static var post: Self { .init(.post) }

    public static var put: Self { .init(.put) }

    public static var delete: Self { .init(.delete) }

    public static var connect: Self { .init(.connect) }
    public static var options: Self { .init(.options) }

    public static var trace: Self { .init(.trace) }

    public static var patch: Self { .init(.patch) }

    public static var query: Self { .init(.query) }
}
