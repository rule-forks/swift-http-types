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

    public static var qpackDecompressionFailed: Self { .init(rawValue: 0x0200) }

    public static var qpackEncoderStreamError: Self { .init(rawValue: 0x0201) }

    public static var qpackDecoderStreamError: Self { .init(rawValue: 0x0202) }

    public static var datagramError: Self { .init(rawValue: 0x33) }
}

extension HTTP3ErrorCode: CustomStringConvertible {
    private var name: String? {
        switch self {
        case .qpackDecompressionFailed: "QPACK_DECOMPRESSION_FAILED"
        case .qpackEncoderStreamError: "QPACK_ENCODER_STREAM_ERROR"
        case .qpackDecoderStreamError: "QPACK_DECODER_STREAM_ERROR"
        default: IETF.RFC.`9114`.Error.Code(rawValue: self.rawValue).name
        }
    }

    public var description: String {
        let value = "0x\(String(self.rawValue, radix: 16))"
        return self.name.map { "\($0) (\(value))" } ?? value
    }
}
