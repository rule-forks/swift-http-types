// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2023-2025 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Swift project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if FoundationURL && !hasFeature(Embedded)

    #if canImport(FoundationEssentials)
        public import FoundationEssentials
    #else
        public import Foundation
        #if canImport(CoreFoundation)
            import CoreFoundation
        #endif
    #endif

    extension HTTPRequest {
        public var url: URL? {
            get {
                if (self.method == .connect && self.extendedConnectProtocol == nil)
                    || (self.method == .options && self.path == "*")
                {
                    return nil
                }
                guard let schemeField = self.pseudoHeaderFields.scheme,
                    let authorityField = self.pseudoHeaderFields.authority,
                    let pathField = self.pseudoHeaderFields.path
                else {
                    return nil
                }
                return unsafe schemeField.withUnsafeBytesOfValue { scheme in
                    unsafe authorityField.withUnsafeBytesOfValue { authority in
                        unsafe pathField.withUnsafeBytesOfValue { path in
                            unsafe URL(scheme: scheme, authority: authority, path: path)
                        }
                    }
                }
            }
            set {
                if let newValue {
                    let (scheme, authority, path) = newValue.httpRequestComponents
                    self.scheme = String(decoding: scheme, as: UTF8.self)
                    self.authority = authority.map { String(decoding: $0, as: UTF8.self) }
                    self.path = String(decoding: path, as: UTF8.self)
                } else {
                    self.pseudoHeaderFields.scheme = nil
                    self.pseudoHeaderFields.authority = nil
                    self.pseudoHeaderFields.path = nil
                }
            }
        }

        public init(method: Method = .get, url: URL, headerFields: HTTPFields = [:]) {
            let (scheme, authority, path) = url.httpRequestComponents
            let schemeString = String(decoding: scheme, as: UTF8.self)
            let authorityString = authority.map { String(decoding: $0, as: UTF8.self) }
            let pathString = String(decoding: path, as: UTF8.self)

            self.init(
                method: method,
                scheme: schemeString,
                authority: authorityString,
                path: pathString,
                headerFields: headerFields
            )
        }
    }

    extension URL {
        fileprivate init?(scheme: some Swift.Collection<UInt8>, authority: some Swift.Collection<UInt8>, path: some Swift.Collection<UInt8>) {
            var buffer = [UInt8]()
            buffer.reserveCapacity(scheme.count + 3 + authority.count + path.count)
            buffer.append(contentsOf: scheme)
            buffer.append(contentsOf: "://".utf8)
            buffer.append(contentsOf: authority)
            buffer.append(contentsOf: path)

            #if !canImport(FoundationEssentials) && canImport(CoreFoundation)
                guard
                    let url = unsafe CFURLCreateAbsoluteURLWithBytes(
                        kCFAllocatorDefault,
                        buffer,
                        buffer.count,
                        CFStringBuiltInEncodings.ASCII.rawValue,
                        nil,
                        false
                    )
                else {
                    return nil
                }
                self = url as URL
            #else
                self.init(string: String(decoding: buffer, as: UTF8.self))
            #endif
        }

        fileprivate var httpRequestComponents: (scheme: [UInt8], authority: [UInt8]?, path: [UInt8]) {
            #if !canImport(FoundationEssentials) && canImport(CoreFoundation)
                let url = self.absoluteURL as CFURL
                let length = unsafe CFURLGetBytes(url, nil, 0)
                let bytes = unsafe [UInt8](unsafeUninitializedCapacity: length) { buffer, count in
                    count = unsafe CFURLGetBytes(url, buffer.baseAddress, buffer.count)
                }

                func range(_ component: CFURLComponentType) -> Range<Int>? {
                    let range = unsafe CFURLGetByteRangeForComponent(url, component, nil)
                    return range.location == kCFNotFound ? nil : range.location..<range.location + range.length
                }

                func union(_ first: Range<Int>?, _ second: Range<Int>?) -> Range<Int>? {
                    guard let first, let second else {
                        return first ?? second
                    }
                    return first.lowerBound..<second.upperBound
                }

                guard let schemeRange = range(.scheme) else {
                    preconditionFailure("Schemeless URL is not supported")
                }
                let pathRange = range(.path)
                let path = union(pathRange, range(.query)).map { Array(bytes[$0]) } ?? []
                return (
                    scheme: Array(bytes[schemeRange]),
                    authority: range(.host).flatMap { union($0, range(.port)) }.map { Array(bytes[$0]) },
                    path: pathRange?.isEmpty ?? true ? [UInt8(ascii: "/")] + path : path
                )
            #else
                guard let components = URLComponents(url: self, resolvingAgainstBaseURL: true),
                    let urlString = components.string
                else {
                    preconditionFailure("Invalid URL")
                }

                guard let schemeRange = components.rangeOfScheme else {
                    preconditionFailure("Schemeless URL is not supported")
                }
                let scheme = Array(urlString[schemeRange].utf8)

                let authority: [UInt8]?
                if let hostRange = components.rangeOfHost {
                    let authorityRange =
                        if let portRange = components.rangeOfPort {
                            hostRange.lowerBound..<portRange.upperBound
                        } else {
                            hostRange
                        }
                    authority = Array(urlString[authorityRange].utf8)
                } else {
                    authority = nil
                }

                let pathRange = components.rangeOfPath
                let queryRange = components.rangeOfQuery
                let requestPathRange: Range<String.Index>?
                if let lowerBound = pathRange?.lowerBound ?? queryRange?.lowerBound,
                    let upperBound = queryRange?.upperBound ?? pathRange?.upperBound
                {
                    requestPathRange = lowerBound..<upperBound
                } else {
                    requestPathRange = nil
                }
                let path: [UInt8]
                if let pathRange, !pathRange.isEmpty, let requestPathRange {
                    path = Array(urlString[requestPathRange].utf8)
                } else {
                    if let requestPathRange, !requestPathRange.isEmpty {
                        path = [UInt8(ascii: "/")] + Array(urlString[requestPathRange].utf8)
                    } else {
                        path = [UInt8(ascii: "/")]
                    }
                }
                return (scheme, authority, path)
            #endif
        }
    }

#endif
