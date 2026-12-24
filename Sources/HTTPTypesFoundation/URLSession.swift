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

public import Foundation

#if canImport(FoundationNetworking)
    public import FoundationNetworking
#endif

extension URLSession {
    @concurrent
    public func data(
        for request: HTTPRequest,
        delegate: (any URLSessionTaskDelegate)? = nil
    ) async throws -> (Data, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (data, urlResponse) = try await self.data(for: urlRequest, delegate: delegate)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (data, response)
    }

    @concurrent
    public func upload(
        for request: HTTPRequest,
        fromFile fileURL: URL,
        delegate: (any URLSessionTaskDelegate)? = nil
    ) async throws -> (Data, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (data, urlResponse) = try await self.upload(for: urlRequest, fromFile: fileURL, delegate: delegate)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (data, response)
    }

    @concurrent
    public func upload(
        for request: HTTPRequest,
        from bodyData: Data,
        delegate: (any URLSessionTaskDelegate)? = nil
    ) async throws -> (Data, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (data, urlResponse) = try await self.upload(for: urlRequest, from: bodyData, delegate: delegate)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (data, response)
    }

    @concurrent
    public func download(
        for request: HTTPRequest,
        delegate: (any URLSessionTaskDelegate)? = nil
    ) async throws -> (URL, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (location, urlResponse) = try await self.download(for: urlRequest, delegate: delegate)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (location, response)
    }

    #if canImport(Darwin)
        @concurrent
        public func bytes(
            for request: HTTPRequest,
            delegate: (any URLSessionTaskDelegate)? = nil
        ) async throws -> (AsyncBytes, HTTPResponse) {
            guard let urlRequest = URLRequest(httpRequest: request) else {
                throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
            }
            let (data, urlResponse) = try await self.bytes(for: urlRequest, delegate: delegate)
            guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
                throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
            }
            return (data, response)
        }
    #endif
}

extension URLSession {
    @concurrent
    public func data(for request: HTTPRequest) async throws -> (Data, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (data, urlResponse) = try await self.data(for: urlRequest)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (data, response)
    }

    @concurrent
    public func upload(for request: HTTPRequest, fromFile fileURL: URL) async throws -> (Data, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (data, urlResponse) = try await self.upload(for: urlRequest, fromFile: fileURL)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (data, response)
    }

    @concurrent
    public func upload(for request: HTTPRequest, from bodyData: Data) async throws -> (Data, HTTPResponse) {
        guard let urlRequest = URLRequest(httpRequest: request) else {
            throw HTTPTypeConversionError.failedToConvertHTTPRequestToURLRequest
        }
        let (data, urlResponse) = try await self.upload(for: urlRequest, from: bodyData)
        guard let response = (urlResponse as? HTTPURLResponse)?.httpResponse else {
            throw HTTPTypeConversionError.failedToConvertURLResponseToHTTPResponse
        }
        return (data, response)
    }
}
