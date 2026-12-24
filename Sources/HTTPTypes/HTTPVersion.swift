// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public struct HTTPVersion: Sendable, Hashable {
    @usableFromInline
    enum Representation: UInt8, Sendable, Hashable {
        case http1
        case http2
        case http3
    }

    @usableFromInline
    let representation: Representation

    @inlinable
    init(_ representation: Representation) {
        self.representation = representation
    }

    @inlinable
    public static var http1: Self { .init(.http1) }

    @inlinable
    public static var http2: Self { .init(.http2) }

    @inlinable
    public static var http3: Self { .init(.http3) }
}

extension HTTPVersion: CustomStringConvertible {
    public var description: String {
        switch self.representation {
        case .http1: "HTTP/1"
        case .http2: "HTTP/2"
        case .http3: "HTTP/3"
        }
    }
}
