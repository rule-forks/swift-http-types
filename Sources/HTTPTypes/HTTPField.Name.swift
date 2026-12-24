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

import IETF_RFC
import IETF_RFC_9113

extension HTTPField {
    public struct Name: Sendable {
        public let rawName: String

        public let canonicalName: String

        @inlinable
        public init?(_ name: String) {
            guard HTTPField.isToken(name.utf8) else {
                return nil
            }
            self.rawName = name
            self.canonicalName = HTTPField.hasUppercase(name.utf8) ? name.lowercased() : name
        }

        @inlinable
        public init?(parsed name: String) {
            guard Self.isParsed(name) else {
                return nil
            }
            self.rawName = name
            self.canonicalName = name
        }

        @usableFromInline
        static func isParsed(_ name: String) -> Bool {
            let token = name.utf8.first == UInt8(ascii: ":") ? name.utf8.dropFirst() : name.utf8[...]
            return HTTPField.isToken(token) && !HTTPField.hasUppercase(token)
        }

        @inlinable
        init(rawName: String, canonicalName: String) {
            self.rawName = rawName
            self.canonicalName = canonicalName
        }

        @inlinable
        var isPseudo: Bool {
            self.rawName.utf8.first == UInt8(ascii: ":")
        }
    }
}

extension HTTPField.Name: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.canonicalName)
    }

    public static func == (lhs: HTTPField.Name, rhs: HTTPField.Name) -> Bool {
        lhs.canonicalName == rhs.canonicalName
    }
}

extension HTTPField.Name: LosslessStringConvertible {
    public var description: String {
        self.rawName
    }
}

#if !hasFeature(Embedded)

    extension HTTPField.Name: CustomPlaygroundDisplayConvertible {
        public var playgroundDescription: Any {
            self.description
        }
    }

    extension HTTPField.Name: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.rawName)
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let nameString = try container.decode(String.self)
            if nameString.utf8.first == UInt8(ascii: ":") {
                guard let name = Self(parsed: nameString) else {
                    throw DecodingError.dataCorruptedError(
                        in: container,
                        debugDescription: "HTTP pseudo field name \"\(nameString)\" contains invalid characters"
                    )
                }
                self = name
            } else {
                guard let name = Self(nameString) else {
                    throw DecodingError.dataCorruptedError(
                        in: container,
                        debugDescription: "HTTP field name \"\(nameString)\" contains invalid characters"
                    )
                }
                self = name
            }
        }
    }

#endif

extension HTTPField.Name {
    init(_ pseudo: IETF.RFC.`9113`.Field.Pseudo) {
        self.init(rawName: pseudo.name, canonicalName: pseudo.name)
    }

    static var method: Self { .init(.method) }
    static var scheme: Self { .init(.scheme) }
    static var authority: Self { .init(.authority) }
    static var path: Self { .init(.path) }
    static var `protocol`: Self { .init(.protocol) }
    static var status: Self { .init(.status) }

    @inlinable
    public static var accept: Self { .init(rawName: "Accept", canonicalName: "accept") }

    @inlinable
    public static var acceptEncoding: Self { .init(rawName: "Accept-Encoding", canonicalName: "accept-encoding") }

    @inlinable
    public static var acceptLanguage: Self { .init(rawName: "Accept-Language", canonicalName: "accept-language") }

    @inlinable
    public static var acceptRanges: Self { .init(rawName: "Accept-Ranges", canonicalName: "accept-ranges") }

    @inlinable
    public static var accessControlAllowCredentials: Self {
        .init(rawName: "Access-Control-Allow-Credentials", canonicalName: "access-control-allow-credentials")
    }

    @inlinable
    public static var accessControlAllowHeaders: Self {
        .init(rawName: "Access-Control-Allow-Headers", canonicalName: "access-control-allow-headers")
    }

    @inlinable
    public static var accessControlAllowMethods: Self {
        .init(rawName: "Access-Control-Allow-Methods", canonicalName: "access-control-allow-methods")
    }

    @inlinable
    public static var accessControlAllowOrigin: Self {
        .init(rawName: "Access-Control-Allow-Origin", canonicalName: "access-control-allow-origin")
    }

    @inlinable
    public static var accessControlExposeHeaders: Self {
        .init(rawName: "Access-Control-Expose-Headers", canonicalName: "access-control-expose-headers")
    }

    @inlinable
    public static var accessControlMaxAge: Self {
        .init(rawName: "Access-Control-Max-Age", canonicalName: "access-control-max-age")
    }

    @inlinable
    public static var accessControlRequestHeaders: Self {
        .init(rawName: "Access-Control-Request-Headers", canonicalName: "access-control-request-headers")
    }

    @inlinable
    public static var accessControlRequestMethod: Self {
        .init(rawName: "Access-Control-Request-Method", canonicalName: "access-control-request-method")
    }

    @inlinable
    public static var age: Self { .init(rawName: "Age", canonicalName: "age") }

    @inlinable
    public static var allow: Self { .init(rawName: "Allow", canonicalName: "allow") }

    @inlinable
    public static var authenticationInfo: Self {
        .init(rawName: "Authentication-Info", canonicalName: "authentication-info")
    }

    @inlinable
    public static var authorization: Self { .init(rawName: "Authorization", canonicalName: "authorization") }

    @inlinable
    public static var availableDictionary: Self {
        .init(rawName: "Available-Dictionary", canonicalName: "available-dictionary")
    }

    @inlinable
    public static var cacheControl: Self { .init(rawName: "Cache-Control", canonicalName: "cache-control") }

    @inlinable
    public static var connection: Self { .init(rawName: "Connection", canonicalName: "connection") }

    @inlinable
    public static var contentDisposition: Self {
        .init(rawName: "Content-Disposition", canonicalName: "content-disposition")
    }

    @inlinable
    public static var contentEncoding: Self { .init(rawName: "Content-Encoding", canonicalName: "content-encoding") }

    @inlinable
    public static var contentLanguage: Self { .init(rawName: "Content-Language", canonicalName: "content-language") }

    @inlinable
    public static var contentLength: Self { .init(rawName: "Content-Length", canonicalName: "content-length") }

    @inlinable
    public static var contentLocation: Self { .init(rawName: "Content-Location", canonicalName: "content-location") }

    @inlinable
    public static var contentRange: Self { .init(rawName: "Content-Range", canonicalName: "content-range") }

    @inlinable
    public static var contentSecurityPolicy: Self {
        .init(rawName: "Content-Security-Policy", canonicalName: "content-security-policy")
    }

    @inlinable
    public static var contentSecurityPolicyReportOnly: Self {
        .init(rawName: "Content-Security-Policy-Report-Only", canonicalName: "content-security-policy-report-only")
    }

    @inlinable
    public static var contentType: Self { .init(rawName: "Content-Type", canonicalName: "content-type") }

    @inlinable
    public static var cookie: Self { .init(rawName: "Cookie", canonicalName: "cookie") }

    @inlinable
    public static var crossOriginResourcePolicy: Self {
        .init(rawName: "Cross-Origin-Resource-Policy", canonicalName: "cross-origin-resource-policy")
    }

    @inlinable
    public static var date: Self { .init(rawName: "Date", canonicalName: "date") }

    @inlinable
    public static var dictionaryID: Self { .init(rawName: "Dictionary-ID", canonicalName: "dictionary-id") }

    @inlinable
    public static var earlyData: Self { .init(rawName: "Early-Data", canonicalName: "early-data") }

    @inlinable
    public static var eTag: Self { .init(rawName: "ETag", canonicalName: "etag") }

    @inlinable
    public static var expect: Self { .init(rawName: "Expect", canonicalName: "expect") }

    @inlinable
    public static var expires: Self { .init(rawName: "Expires", canonicalName: "expires") }

    @inlinable
    public static var from: Self { .init(rawName: "From", canonicalName: "from") }

    @available(*, unavailable, message: "Use HTTPRequest.authority instead")
    @inlinable
    public static var host: Self { .init(rawName: "Host", canonicalName: "host") }

    @inlinable
    public static var ifMatch: Self { .init(rawName: "If-Match", canonicalName: "if-match") }

    @inlinable
    public static var ifModifiedSince: Self { .init(rawName: "If-Modified-Since", canonicalName: "if-modified-since") }

    @inlinable
    public static var ifNoneMatch: Self { .init(rawName: "If-None-Match", canonicalName: "if-none-match") }

    @inlinable
    public static var ifRange: Self { .init(rawName: "If-Range", canonicalName: "if-range") }

    @inlinable
    public static var ifUnmodifiedSince: Self {
        .init(rawName: "If-Unmodified-Since", canonicalName: "if-unmodified-since")
    }

    @inlinable
    public static var lastModified: Self { .init(rawName: "Last-Modified", canonicalName: "last-modified") }

    @inlinable
    public static var location: Self { .init(rawName: "Location", canonicalName: "location") }

    @inlinable
    public static var maxForwards: Self { .init(rawName: "Max-Forwards", canonicalName: "max-forwards") }

    @inlinable
    public static var origin: Self { .init(rawName: "Origin", canonicalName: "origin") }

    @inlinable
    public static var priority: Self { .init(rawName: "Priority", canonicalName: "priority") }

    @inlinable
    public static var proxyAuthenticate: Self {
        .init(rawName: "Proxy-Authenticate", canonicalName: "proxy-authenticate")
    }

    @inlinable
    public static var proxyAuthenticationInfo: Self {
        .init(rawName: "Proxy-Authentication-Info", canonicalName: "proxy-authentication-info")
    }

    @inlinable
    public static var proxyAuthorization: Self {
        .init(rawName: "Proxy-Authorization", canonicalName: "proxy-authorization")
    }

    @inlinable
    public static var proxyStatus: Self { .init(rawName: "Proxy-Status", canonicalName: "proxy-status") }

    @inlinable
    public static var range: Self { .init(rawName: "Range", canonicalName: "range") }

    @inlinable
    public static var referer: Self { .init(rawName: "Referer", canonicalName: "referer") }

    @inlinable
    public static var retryAfter: Self { .init(rawName: "Retry-After", canonicalName: "retry-after") }

    @inlinable
    public static var secPurpose: Self { .init(rawName: "Sec-Purpose", canonicalName: "sec-purpose") }

    @inlinable
    public static var secWebSocketAccept: Self {
        .init(rawName: "Sec-WebSocket-Accept", canonicalName: "sec-websocket-accept")
    }

    @inlinable
    public static var secWebSocketExtensions: Self {
        .init(rawName: "Sec-WebSocket-Extensions", canonicalName: "sec-websocket-extensions")
    }

    @inlinable
    public static var secWebSocketKey: Self { .init(rawName: "Sec-WebSocket-Key", canonicalName: "sec-websocket-key") }

    @inlinable
    public static var secWebSocketProtocol: Self {
        .init(rawName: "Sec-WebSocket-Protocol", canonicalName: "sec-websocket-protocol")
    }

    @inlinable
    public static var secWebSocketVersion: Self {
        .init(rawName: "Sec-WebSocket-Version", canonicalName: "sec-websocket-version")
    }

    @inlinable
    public static var server: Self { .init(rawName: "Server", canonicalName: "server") }

    @inlinable
    public static var setCookie: Self { .init(rawName: "Set-Cookie", canonicalName: "set-cookie") }

    @inlinable
    public static var strictTransportSecurity: Self {
        .init(rawName: "Strict-Transport-Security", canonicalName: "strict-transport-security")
    }

    @inlinable
    public static var te: Self { .init(rawName: "TE", canonicalName: "te") }

    @inlinable
    public static var traceparent: Self { .init(rawName: "Traceparent", canonicalName: "traceparent") }

    @inlinable
    public static var tracestate: Self { .init(rawName: "Tracestate", canonicalName: "tracestate") }

    @inlinable
    public static var trailer: Self { .init(rawName: "Trailer", canonicalName: "trailer") }

    @inlinable
    public static var transferEncoding: Self { .init(rawName: "Transfer-Encoding", canonicalName: "transfer-encoding") }

    @inlinable
    public static var upgrade: Self { .init(rawName: "Upgrade", canonicalName: "upgrade") }

    @inlinable
    public static var useAsDictionary: Self { .init(rawName: "Use-As-Dictionary", canonicalName: "use-as-dictionary") }

    @inlinable
    public static var userAgent: Self { .init(rawName: "User-Agent", canonicalName: "user-agent") }

    @inlinable
    public static var vary: Self { .init(rawName: "Vary", canonicalName: "vary") }

    @inlinable
    public static var via: Self { .init(rawName: "Via", canonicalName: "via") }

    @inlinable
    public static var wwwAuthenticate: Self { .init(rawName: "WWW-Authenticate", canonicalName: "www-authenticate") }

    @inlinable
    public static var xContentTypeOptions: Self {
        .init(rawName: "X-Content-Type-Options", canonicalName: "x-content-type-options")
    }
}
