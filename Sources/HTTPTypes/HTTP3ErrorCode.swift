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
import IETF_RFC_9114
import IETF_RFC_9204
import IETF_RFC_9297

public struct HTTP3ErrorCode: Sendable, Hashable, RawRepresentable {
    public let rawValue: UInt64

    public init(rawValue: UInt64) {
        precondition(rawValue <= 0x3FFF_FFFF_FFFF_FFFF, "Invalid HTTP/3 error code")
        self.rawValue = rawValue
    }

    init(_ code: IETF.RFC.`9114`.Error.Code) {
        self.rawValue = code.rawValue
    }
}

extension HTTP3ErrorCode {
    public static var noError: Self { .init(.none) }

    public static var generalProtocolError: Self { .init(.protocol) }

    public static var internalError: Self { .init(.internal) }

    public static var streamCreationError: Self { .init(.streamCreation) }

    public static var closedCriticalStream: Self { .init(.closedCriticalStream) }

    public static var frameUnexpected: Self { .init(.frameUnexpected) }

    public static var frameError: Self { .init(.frame) }

    public static var excessiveLoad: Self { .init(.excessiveLoad) }

    public static var idError: Self { .init(.id) }

    public static var settingsError: Self { .init(.settings) }

    public static var missingSettings: Self { .init(.missingSettings) }

    public static var requestRejected: Self { .init(.requestRejected) }

    public static var requestCancelled: Self { .init(.requestCancelled) }

    public static var requestIncomplete: Self { .init(.requestIncomplete) }

    public static var messageError: Self { .init(.message) }

    public static var connectError: Self { .init(.connect) }

    public static var versionFallback: Self { .init(.versionFallback) }

    public static var qpackDecompressionFailed: Self { .init(.qpackDecompressionFailed) }

    public static var qpackEncoderStreamError: Self { .init(.qpackEncoderStream) }

    public static var qpackDecoderStreamError: Self { .init(.qpackDecoderStream) }

    public static var datagramError: Self { .init(.datagram) }
}

extension HTTP3ErrorCode: CustomStringConvertible {
    private var name: String? {
        let code = IETF.RFC.`9114`.Error.Code(rawValue: self.rawValue)
        return code.name ?? IETF.RFC.`9204`.name(for: code)
    }

    public var description: String {
        let value = "0x\(String(self.rawValue, radix: 16))"
        return self.name.map { "\($0) (\(value))" } ?? value
    }
}
