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

import IETF_RFC
import IETF_RFC_9113

public struct HTTP2ErrorCode: Sendable, Hashable, RawRepresentable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    init(_ code: IETF.RFC.`9113`.Error.Code) {
        self.rawValue = code.rawValue
    }
}

extension HTTP2ErrorCode {
    public static var noError: Self { .init(.none) }

    public static var protocolError: Self { .init(.protocol) }

    public static var internalError: Self { .init(.internal) }

    public static var flowControlError: Self { .init(.flowControl) }

    public static var settingsTimeout: Self { .init(.settingsTimeout) }

    public static var streamClosed: Self { .init(.streamClosed) }

    public static var frameSizeError: Self { .init(.frameSize) }

    public static var refusedStream: Self { .init(.refusedStream) }

    public static var cancel: Self { .init(.cancel) }

    public static var compressionError: Self { .init(.compression) }

    public static var connectError: Self { .init(.connect) }

    public static var enhanceYourCalm: Self { .init(.enhanceYourCalm) }

    public static var inadequateSecurity: Self { .init(.inadequateSecurity) }

    public static var http11Required: Self { .init(.http11Required) }
}

extension HTTP2ErrorCode: CustomStringConvertible {
    private var name: String? {
        IETF.RFC.`9113`.Error.Code(rawValue: self.rawValue).name
    }

    public var description: String {
        let value = "0x\(String(self.rawValue, radix: 16))"
        return self.name.map { "\($0) (\(value))" } ?? value
    }
}
