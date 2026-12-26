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

import Byte
import IETF_RFC_9110

extension HTTPField {
    @usableFromInline
    struct Value: Sendable {
        let octets: IETF.RFC.`9110`.Field.Value

        private init(_ octets: IETF.RFC.`9110`.Field.Value) {
            self.octets = octets
        }

        @usableFromInline
        init(unchecked text: String) {
            self.init(IETF.RFC.`9110`.Field.Value(unchecked: text))
        }

        @usableFromInline
        init(legalize text: String) {
            if Self.isValid(text) {
                self.init(unchecked: text)
            } else {
                self.init(replacing: Array(text.utf8))
            }
        }

        @inlinable
        init(legalize octets: some Swift.Collection<UInt8>) {
            if Self.isValid(octets) {
                self.init(unchanged: octets)
            } else {
                self.init(replacing: Array(octets))
            }
        }

        @inlinable
        init(lenient octets: some Swift.Collection<UInt8>) {
            if octets.contains(where: Self.breaksMessage) {
                self.init(unchanged: octets.map { Self.breaksMessage($0) ? 0x20 : $0 })
            } else {
                self.init(unchanged: octets)
            }
        }

        @inlinable
        init(unchanged octets: some Swift.Collection<UInt8>) {
            let text = String(decoding: octets, as: UTF8.self)
            if text.utf8.elementsEqual(octets) {
                self.init(unchecked: text)
            } else {
                self.init(notText: Array(octets))
            }
        }

        @usableFromInline
        init(notText octets: [UInt8]) {
            let bytes = octets.map(Byte.init(bitPattern:))
            if let first = octets.first, let last = octets.last, !Self.isBlank(first), !Self.isBlank(last) {
                self.init(IETF.RFC.`9110`.Field.Value(received: bytes))
            } else {
                self.init(IETF.RFC.`9110`.Field.Value(unchecked: bytes))
            }
        }

        @usableFromInline
        init(replacing octets: [UInt8]) {
            self.init(
                IETF.RFC.`9110`.Field.Value(
                    received: octets.map { Byte(bitPattern: Self.isLegal($0) ? $0 : 0x20) }
                )
            )
        }
    }
}

extension HTTPField.Value {
    @usableFromInline
    var string: String {
        self.octets.text
    }

    @usableFromInline
    func withUnsafeBytes<Return, Failure: Swift.Error>(
        _ body: (UnsafeBufferPointer<UInt8>) throws(Failure) -> Return
    ) throws(Failure) -> Return {
        guard self.octets.isText else {
            return try self.octets.bytes.withUnsafeBufferPointer { bytes throws(Failure) in
                try unsafe bytes.withMemoryRebound(to: UInt8.self) { buffer throws(Failure) in
                    try unsafe body(buffer)
                }
            }
        }
        var text = self.octets.text
        return try text.withUTF8 { buffer in
            Result { () throws(Failure) in
                try unsafe body(buffer)
            }
        }.get()
    }
}

extension HTTPField.Value: Hashable {
    @usableFromInline
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.octets.isText && rhs.octets.isText
            ? lhs.octets.text == rhs.octets.text
            : lhs.octets == rhs.octets
    }

    @usableFromInline
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.octets)
    }
}

extension HTTPField.Value {
    @usableFromInline
    static func isValid(_ text: String) -> Bool {
        Self.isValid(text.utf8)
    }

    @inlinable
    static func isValid(_ octets: some Swift.Collection<UInt8>) -> Bool {
        var last: UInt8?
        for octet in octets {
            guard Self.isLegal(octet), last != nil || !Self.isBlank(octet) else {
                return false
            }
            last = octet
        }
        return !(last.map(Self.isBlank) ?? false)
    }

    var isValidToken: Bool {
        unsafe self.withUnsafeBytes { unsafe HTTPField.isToken($0) }
    }

    @inlinable
    static func isLegal(_ octet: UInt8) -> Bool {
        octet == 0x09 || (octet >= 0x20 && octet != 0x7F)
    }

    @inlinable
    static func isBlank(_ octet: UInt8) -> Bool {
        octet == 0x09 || octet == 0x20
    }

    @inlinable
    static func breaksMessage(_ octet: UInt8) -> Bool {
        octet == 0x00 || octet == 0x0A || octet == 0x0D
    }
}

#if !hasFeature(Embedded)

    extension HTTPField.Value: Codable {
        @usableFromInline
        func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.isoLatin1)
        }

        @usableFromInline
        init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let isoLatin1 = try container.decode(String.self)
            guard isoLatin1.unicodeScalars.allSatisfy({ $0.value <= 0xFF }) && Self.isValid(isoLatin1) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "HTTP field value \"\(isoLatin1)\" contains invalid characters"
                )
            }
            self.octets = IETF.RFC.`9110`.Field.Value(
                unchecked: isoLatin1.unicodeScalars.map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0.value)) }
            )
        }

        private var isoLatin1: String {
            var string = ""
            string.unicodeScalars.append(contentsOf: self.octets.bytes.lazy.map { Unicode.Scalar($0.bitPattern) })
            return string
        }
    }

#endif
