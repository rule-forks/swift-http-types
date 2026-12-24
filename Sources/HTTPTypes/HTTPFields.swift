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

public struct HTTPFields: Sendable {
    @usableFromInline
    var _fields: [HTTPField] = []

    @inlinable
    public init() {}

    @inlinable
    func firstIndex(ofCanonicalName name: String, from start: [HTTPField].Index = 0) -> Int? {
        self._fields[start...].firstIndex(where: { $0.name.canonicalName == name })
    }

    @inlinable
    mutating func append(field: HTTPField) {
        precondition(!field.name.isPseudo, "Pseudo header field \"\(field.name)\" disallowed")
        self._fields.append(field)
        precondition(self._fields.count < UInt16.max, "Too many fields")
    }

    @inlinable
    public subscript(name: HTTPField.Name) -> String? {
        get {
            let fields = self.fields(for: name)
            guard fields.first(where: { _ in true }) != nil else {
                return nil
            }
            return fields.lazy.map { $0.value }.joined(separator: name == .cookie ? "; " : ", ")
        }
        set {
            if let newValue {
                #if !hasFeature(Embedded)
                    if name == .cookie {
                        self.setFields(
                            newValue.split(separator: "; ", omittingEmptySubsequences: false).lazy.map {
                                HTTPField(name: name, value: String($0))
                            },
                            for: name
                        )
                        return
                    }
                #endif
                self.setFields(CollectionOfOne(HTTPField(name: name, value: newValue)), for: name)
            } else {
                self.setFields(EmptyCollection(), for: name)
            }
        }
    }

    @inlinable
    public subscript(values name: HTTPField.Name) -> [String] {
        get {
            self.fields(for: name).map { $0.value }
        }
        set {
            self.setFields(newValue.lazy.map { HTTPField(name: name, value: $0) }, for: name)
        }
    }

    @inlinable
    public subscript(fields name: HTTPField.Name) -> [HTTPField] {
        get {
            Array(self.fields(for: name))
        }
        set {
            self.setFields(newValue, for: name)
        }
    }

    @usableFromInline
    struct HTTPFieldSequence: Swift.Sequence {
        @usableFromInline
        let fields: HTTPFields
        @usableFromInline
        let name: HTTPField.Name

        @inlinable
        init(fields: HTTPFields, name: HTTPField.Name) {
            self.fields = fields
            self.name = name
        }

        @usableFromInline
        struct Iterator: IteratorProtocol {
            @usableFromInline
            let fields: HTTPFields
            @usableFromInline
            let name: HTTPField.Name
            @usableFromInline
            var index: Int

            @inlinable
            init(fields: HTTPFields, name: HTTPField.Name) {
                self.fields = fields
                self.name = name
                self.index = fields.startIndex
            }

            @inlinable
            mutating func next() -> HTTPField? {
                if let index = self.fields.firstIndex(ofCanonicalName: self.name.canonicalName, from: self.index) {
                    defer { self.index = self.fields.index(after: index) }
                    return self.fields[index]
                }
                return nil
            }
        }

        @inlinable
        func makeIterator() -> Iterator {
            Iterator(fields: self.fields, name: self.name)
        }
    }

    @inlinable
    func fields(for name: HTTPField.Name) -> HTTPFieldSequence {
        HTTPFieldSequence(fields: self, name: name)
    }

    @inlinable
    mutating func setFields(_ fieldSequence: some Swift.Sequence<HTTPField>, for name: HTTPField.Name) {
        let canonicalName = name.canonicalName
        var existingIndex = self.firstIndex(ofCanonicalName: canonicalName)
        var newFieldIterator = fieldSequence.makeIterator()
        var toDelete = RangeSet<Int>()
        while let index = existingIndex {
            if let field = newFieldIterator.next() {
                self._fields[index] = field
            } else {
                toDelete.insert(index, within: self._fields)
            }
            existingIndex = self.firstIndex(ofCanonicalName: canonicalName, from: index + 1)
        }
        if !toDelete.isEmpty {
            self._fields.removeSubranges(toDelete)
        }
        while let field = newFieldIterator.next() {
            self.append(field: field)
        }
    }

    @inlinable
    public func contains(_ name: HTTPField.Name) -> Bool {
        self.firstIndex(ofCanonicalName: name.canonicalName) != nil
    }
}

extension HTTPFields: Equatable {
    public static func == (lhs: HTTPFields, rhs: HTTPFields) -> Bool {
        if lhs._fields.count != rhs._fields.count {
            return false
        }

        var pendingLeft = [Int]()
        var pendingRight = [Int]()
        for index in lhs._fields.indices {
            if pendingLeft.isEmpty {
                if lhs._fields[index].name == rhs._fields[index].name {
                    guard lhs._fields[index].value == rhs._fields[index].value else {
                        return false
                    }
                    continue
                } else {
                    let remaining = lhs._fields.count - index
                    pendingLeft.reserveCapacity(remaining)
                    pendingRight.reserveCapacity(remaining)
                }
            }

            let leftName = lhs._fields[index].name
            if let match = pendingRight.firstIndex(where: { rhs._fields[$0].name == leftName }) {
                if rhs._fields[pendingRight[match]] != lhs._fields[index] {
                    return false
                }
                pendingRight.remove(at: match)
            } else {
                pendingLeft.append(index)
            }
            let rightName = rhs._fields[index].name
            if let match = pendingLeft.firstIndex(where: { lhs._fields[$0].name == rightName }) {
                if lhs._fields[pendingLeft[match]] != rhs._fields[index] {
                    return false
                }
                pendingLeft.remove(at: match)
            } else {
                pendingRight.append(index)
            }

            if pendingLeft.count >= Self.maxPendingFieldsBeforeIndexing,
                lhs._fields.count - index >= Self.minFieldsToIndexByName
            {
                return Self.isEqualByNameIndex(lhs, rhs)
            }
        }
        return pendingLeft.isEmpty
    }

    private static var maxPendingFieldsBeforeIndexing: Int { 32 }

    private static var minFieldsToIndexByName: Int { 64 }

    private enum FieldEqualityGroup {
        case empty
        case single(HTTPField)
        case multiple([HTTPField])

        mutating func append(_ newElement: HTTPField) {
            switch self {
            case .empty:
                self = .single(newElement)

            case .single(let element):
                self = .multiple([element, newElement])

            case .multiple(var elements):
                elements.append(newElement)
                self = .multiple(elements)
            }
        }

        mutating func popLast() -> HTTPField? {
            switch self {
            case .empty:
                return nil

            case .single(let field):
                self = .empty
                return field

            case .multiple(var fields):
                let field = fields.removeLast()
                guard let first = fields.first else {
                    self = .empty
                    return field
                }
                if fields.count < 2 {
                    self = .single(first)
                } else {
                    self = .multiple(fields)
                }
                return field
            }
        }
    }

    @_spi(HTTPTypesBenchmarking)
    public static func isEqualByNameIndex(_ lhs: HTTPFields, _ rhs: HTTPFields) -> Bool {
        if lhs._fields.count != rhs._fields.count {
            return false
        }
        var remaining = [String: FieldEqualityGroup](minimumCapacity: lhs._fields.count)
        for field in rhs._fields.reversed() {
            remaining[field.name.canonicalName, default: .empty].append(field)
        }
        for field in lhs._fields {
            guard let group = remaining.index(forKey: field.name.canonicalName),
                let candidate = remaining.values[group].popLast()
            else {
                return false
            }
            if candidate != field {
                return false
            }
        }
        return true
    }
}

extension HTTPFields: Hashable {
    public func hash(into hasher: inout Hasher) {
        var grouped = [String: Hasher]()
        grouped.reserveCapacity(self._fields.count)
        for field in self._fields {
            let key = field.name.canonicalName
            grouped[key, default: Hasher()].combine(field)
        }
        var combined = 0
        for nameHasher in grouped.values {
            combined ^= nameHasher.finalize()
        }
        hasher.combine(combined)
        hasher.combine(self._fields.count)
    }
}

extension HTTPFields: ExpressibleByDictionaryLiteral {
    public init(dictionaryLiteral elements: (HTTPField.Name, String)...) {
        self.reserveCapacity(elements.count)
        for (name, value) in elements {
            precondition(!name.isPseudo, "Pseudo header field \"\(name)\" disallowed")
            self.append(field: HTTPField(name: name, value: value))
        }
        precondition(self.count < UInt16.max, "Too many fields")
    }
}

extension HTTPFields: RangeReplaceableCollection, RandomAccessCollection, MutableCollection {
    public typealias Element = HTTPField
    public typealias Index = Int

    @inlinable
    public var startIndex: Int {
        self._fields.startIndex
    }

    @inlinable
    public var endIndex: Int {
        self._fields.endIndex
    }

    @inlinable
    public var isEmpty: Bool {
        self._fields.isEmpty
    }

    @inlinable
    public subscript(position: Int) -> HTTPField {
        get {
            guard position >= self.startIndex, position < self.endIndex else {
                preconditionFailure("getter position: \(position) out of range in HTTPFields")
            }
            return self._fields[position]
        }
        set {
            guard position >= self.startIndex, position < self.endIndex else {
                preconditionFailure("setter position: \(position) out of range in HTTPFields")
            }
            if self._fields[position] == newValue {
                return
            }
            if newValue.name != self._fields[position].name {
                precondition(!newValue.name.isPseudo, "Pseudo header field \"\(newValue.name)\" disallowed")
            }
            self._fields[position] = newValue
        }
    }

    public mutating func replaceSubrange<C>(_ subrange: Range<Int>, with newElements: C)
    where C: Swift.Collection, Element == C.Element {
        if subrange.startIndex == self.count {
            for field in newElements {
                precondition(!field.name.isPseudo, "Pseudo header field \"\(field.name)\" disallowed")
                self.append(field: field)
            }
        } else {
            self._fields.replaceSubrange(
                subrange,
                with: newElements.lazy.map { field in
                    precondition(!field.name.isPseudo, "Pseudo header field \"\(field.name)\" disallowed")
                    return field
                }
            )
            precondition(self.count < UInt16.max, "Too many fields")
        }
    }

    public mutating func reserveCapacity(_ capacity: Int) {
        self._fields.reserveCapacity(capacity)
    }
}

#if !hasFeature(Embedded)

    extension HTTPFields: CustomDebugStringConvertible {
        public var debugDescription: String {
            self._fields.description
        }
    }

    extension HTTPFields: Codable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(contentsOf: self)
        }

        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            if let count = container.count {
                self.reserveCapacity(count)
            }
            while !container.isAtEnd {
                let field = try container.decode(HTTPField.self)
                guard !field.name.isPseudo else {
                    throw DecodingError.dataCorruptedError(
                        in: container,
                        debugDescription: "Pseudo header field \"\(field)\" disallowed"
                    )
                }
                self.append(field)
            }
        }
    }

#endif
