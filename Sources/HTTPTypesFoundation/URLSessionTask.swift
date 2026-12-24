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

#if canImport(FoundationNetworking)
    public import FoundationNetworking
#else
    public import Foundation
#endif

#if !os(WASI)

    extension URLSessionTask {
        public var originalHTTPRequest: HTTPRequest? {
            self.originalRequest?.httpRequest
        }

        public var currentHTTPRequest: HTTPRequest? {
            self.currentRequest?.httpRequest
        }

        public var httpResponse: HTTPResponse? {
            (self.response as? HTTPURLResponse)?.httpResponse
        }
    }

#endif
