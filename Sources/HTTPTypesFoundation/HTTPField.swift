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

extension HTTPField {
    init(name: Name, isoLatin1Value: String) {
        self.init(name: name, value: isoLatin1Value.unicodeScalars.map { $0.value <= 0xFF ? UInt8($0.value) : 0x20 })
    }

    var isoLatin1Value: String {
        unsafe self.withUnsafeBytesOfValue { octets in
            var string = ""
            unsafe string.unicodeScalars.append(contentsOf: octets.lazy.map { Unicode.Scalar($0) })
            return string
        }
    }
}
