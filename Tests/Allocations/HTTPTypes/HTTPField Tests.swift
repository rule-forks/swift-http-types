#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import HTTPTypes
    import Testing

    // Each value is long enough that a String of it is on the heap, so a count of allocations that grows with the
    // bytes is far above the original's.
    extension Allocations {
        static let octets = [UInt8](repeating: 0x61, count: 256)
        static let blankEdged = [0x20] + Self.octets + [0x20]
        static let notText = [UInt8](repeating: 0xFF, count: 256)

        @Test
        func `HTTPField.init(name:value:) takes the bytes of an array`() {
            Self.record("HTTPField.init(name: HTTPField.Name, value: some Swift.Collection<UInt8>)", expected: 1) {
                Benchmark.consume(HTTPField(name: .accept, value: Self.octets))
            }
        }

        @Test
        func `HTTPField.init(name:value:) takes the bytes of another collection`() {
            Self.record("HTTPField.init(name: HTTPField.Name, value: some Swift.Collection<UInt8>)", expected: 2) {
                Benchmark.consume(HTTPField(name: .accept, value: Self.octets.lazy.map { $0 }))
            }
        }

        @Test
        func `HTTPField.init(name:value:) replaces in bytes it refuses`() {
            Self.record("HTTPField.init(name: HTTPField.Name, value: some Swift.Collection<UInt8>)", expected: 2) {
                Benchmark.consume(HTTPField(name: .accept, value: Self.blankEdged))
            }
        }

        @Test
        func `HTTPField.init(name:value:) keeps bytes that are not UTF-8`() {
            Self.record("HTTPField.init(name: HTTPField.Name, value: some Swift.Collection<UInt8>)", expected: 7) {
                Benchmark.consume(HTTPField(name: .accept, value: Self.notText))
            }
        }

        @Test
        func `HTTPField.init(name:lenientValue:) takes the bytes of an array`() {
            Self.record("HTTPField.init(name:lenientValue:)", expected: 2) {
                Benchmark.consume(HTTPField(name: .accept, lenientValue: Self.octets))
            }
        }

        @Test
        func `HTTPField.init(name:lenientValue:) takes the bytes of another collection`() {
            Self.record("HTTPField.init(name:lenientValue:)", expected: 2) {
                Benchmark.consume(HTTPField(name: .accept, lenientValue: Self.octets.lazy.map { $0 }))
            }
        }

        @Test
        func `HTTPField.isValidValue(_:) reads the bytes of an array`() {
            Self.record("HTTPField.isValidValue(_: some Swift.Collection<UInt8>)", expected: 0) {
                Benchmark.consume(HTTPField.isValidValue(Self.octets))
            }
        }

        @Test
        func `HTTPField.isValidValue(_:) reads the bytes of another collection`() {
            Self.record("HTTPField.isValidValue(_: some Swift.Collection<UInt8>)", expected: 0) {
                Benchmark.consume(HTTPField.isValidValue(Self.octets.lazy.map { $0 }))
            }
        }
    }
#endif
