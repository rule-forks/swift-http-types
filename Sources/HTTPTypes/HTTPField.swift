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

public struct HTTPField: Sendable, Hashable {
    public struct DynamicTableIndexingStrategy: Sendable, Hashable {
        @inlinable
        public static var automatic: Self { .init(uncheckedValue: 0) }

        @inlinable
        public static var prefer: Self { .init(uncheckedValue: 1) }

        @inlinable
        public static var avoid: Self { .init(uncheckedValue: 2) }

        @inlinable
        public static var disallow: Self { .init(uncheckedValue: 3) }

        @usableFromInline
        let code: UInt8

        @inlinable
        static var maxRawValue: UInt8 { 3 }

        @inlinable
        init(uncheckedValue: UInt8) {
            assert(uncheckedValue <= Self.maxRawValue)
            self.code = uncheckedValue
        }

        @inlinable
        init?(code: UInt8) {
            if code > Self.maxRawValue {
                return nil
            }
            self.code = code
        }
    }

    @inlinable
    public init(name: Name, value: String) {
        self.name = name
        self.octets = HTTPField.Value(legalize: value)
    }

    @inlinable
    public init(name: Name, value: some Swift.Collection<UInt8>) {
        self.name = name
        self.octets = HTTPField.Value(legalize: value)
    }

    @inlinable
    public init(name: Name, lenientValue: some Swift.Collection<UInt8>) {
        self.name = name
        self.octets = HTTPField.Value(lenient: lenientValue)
    }

    init(name: Name, uncheckedValue: HTTPField.Value) {
        self.name = name
        self.octets = uncheckedValue
    }

    public var name: Name

    @inlinable
    public var value: String {
        get {
            self.octets.string
        }
        set {
            self.octets = HTTPField.Value(legalize: newValue)
        }
    }

    @inlinable
    @unsafe
    public func withUnsafeBytesOfValue<Result, Failure: Swift.Error>(
        _ body: (UnsafeBufferPointer<UInt8>) throws(Failure) -> Result
    ) throws(Failure) -> Result {
        try unsafe self.octets.withUnsafeBytes(body)
    }

    public var indexingStrategy: DynamicTableIndexingStrategy = .automatic

    @usableFromInline
    var octets: HTTPField.Value

    @inlinable
    public static func isValidValue(_ value: String) -> Bool {
        Self.Value.isValid(value)
    }

    @inlinable
    public static func isValidValue(_ value: some Swift.Collection<UInt8>) -> Bool {
        Self.Value.isValid(value)
    }
}

extension HTTPField: CustomStringConvertible {
    public var description: String {
        "\(self.name): \(self.value)"
    }
}

#if !hasFeature(Embedded)

    extension HTTPField: CustomPlaygroundDisplayConvertible {
        public var playgroundDescription: Any {
            self.description
        }
    }

    extension HTTPField: Codable {
        enum CodingKeys: String, CodingKey {
            case name
            case value
            case indexingStrategy
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.name, forKey: .name)
            try container.encode(self.octets, forKey: .value)
            if self.indexingStrategy != .automatic {
                try container.encode(self.indexingStrategy.code, forKey: .indexingStrategy)
            }
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let name = try container.decode(Name.self, forKey: .name)
            let value = try container.decode(HTTPField.Value.self, forKey: .value)
            self.init(name: name, uncheckedValue: value)
            if let indexingStrategyValue = try container.decodeIfPresent(UInt8.self, forKey: .indexingStrategy),
                let indexingStrategy = DynamicTableIndexingStrategy(code: indexingStrategyValue)
            {
                self.indexingStrategy = indexingStrategy
            }
        }
    }

#endif

extension HTTPField {
    @usableFromInline
    static func isToken(_ octets: some Swift.Collection<UInt8>) -> Bool {
        !octets.isEmpty && octets.allSatisfy(IETF.RFC.`9110`.Token.isTchar)
    }

    @usableFromInline
    static func hasUppercase(_ octets: some Swift.Collection<UInt8>) -> Bool {
        octets.contains { (0x41...0x5A).contains($0) }
    }
}
