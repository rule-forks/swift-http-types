import Foundation
import HTTPTypes
import HTTPTypesFoundation
import Testing

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

@Suite
struct `HTTPTypes Tests` {
    static func bytes(_ field: HTTPField) -> [UInt8] {
        unsafe field.withUnsafeBytesOfValue { unsafe Array($0) }
    }

    static func parsed(_ pairs: KeyValuePairs<String, String>) throws -> [HTTPField] {
        try pairs.map { HTTPField(name: try #require(HTTPField.Name(parsed: $0.key)), lenientValue: $0.value.utf8) }
    }
}

extension `HTTPTypes Tests` {
    @Test(arguments: UInt8.min...UInt8.max)
    func `each octet alone, in the middle and at the ends is legalized as upstream does`(_ octet: UInt8) {
        let isBlank = octet == 0x09 || octet == 0x20
        let isLegal = isBlank || octet > 0x20 && octet != 0x7F
        let kept = isLegal ? octet : 0x20
        let edge = isLegal && !isBlank ? [octet] : []
        #expect(HTTPField.isValidValue([octet]) == (isLegal && !isBlank))
        #expect(HTTPField.isValidValue([0x61, octet, 0x62]) == isLegal)
        #expect(Self.bytes(HTTPField(name: .accept, value: [octet])) == edge)
        #expect(Self.bytes(HTTPField(name: .accept, value: [0x61, octet, 0x62])) == [0x61, kept, 0x62])
        #expect(Self.bytes(HTTPField(name: .accept, value: [octet, 0x61, octet])) == edge + [0x61] + edge)
        let lenient: UInt8 = [0x00, 0x0A, 0x0D].contains(octet) ? 0x20 : octet
        #expect(Self.bytes(HTTPField(name: .accept, lenientValue: [octet, 0x61, octet])) == [lenient, 0x61, lenient])
    }

    @Test
    func `octets that are not UTF-8 come back as they were given, also between blanks and from a lazy collection`() {
        let edged: [UInt8] = [0x20, 0xFF, 0x09]
        #expect(Self.bytes(HTTPField(name: .accept, lenientValue: edged)) == edged)
        #expect(Self.bytes(HTTPField(name: .accept, lenientValue: edged.lazy.map { $0 })) == edged)
        #expect(Self.bytes(HTTPField(name: .accept, value: edged.lazy.map { $0 })) == [0xFF])
        #expect(!HTTPField.isValidValue(edged.lazy.map { $0 }))
    }

    @Test
    func `text values are equal as strings, other values by their octets`() {
        #expect(HTTPField(name: .accept, value: "\u{E9}") == HTTPField(name: .accept, value: "e\u{301}"))
        #expect(HTTPField(name: .accept, value: [0xFF]) != HTTPField(name: .accept, value: [0xFE]))
        #expect(HTTPField(name: .accept, value: [0xFF]) != HTTPField(name: .accept, value: "\u{FFFD}"))
        let left: HTTPFields = [.accept: "a", .cookie: "b"]
        #expect(left == [.cookie: "b", .accept: "a"])
    }

    @Test
    func `a value is coded as ISO Latin 1 text`() throws {
        let field = HTTPField(name: .accept, value: [0x61, 0xE9, 0xFF])
        let data = try JSONEncoder().encode(field)
        #expect(String(decoding: data, as: UTF8.self).contains("a\u{E9}\u{FF}"))
        #expect(try JSONDecoder().decode(HTTPField.self, from: data) == field)
        for value in [" a", "a\\u0000", "\u{100}"] {
            let json = Data(#"{"name":"Accept","value":"\#(value)"}"#.utf8)
            #expect(throws: DecodingError.self) { try JSONDecoder().decode(HTTPField.self, from: json) }
        }
    }

    @Test
    func `names in coded form follow the rules of their kind`() throws {
        func decode(_ name: String) throws -> HTTPField.Name {
            try JSONDecoder().decode(HTTPField.Name.self, from: Data("\"\(name)\"".utf8))
        }
        #expect(try decode("X-Name").canonicalName == "x-name")
        #expect(try decode(":method").rawName == ":method")
        for name in ["", ":", ":Method", "a b", "a:b"] {
            #expect(throws: DecodingError.self) { try decode(name) }
        }
    }

    @Test
    func `setting values by name keeps places and removes what is left over`() {
        var fields: HTTPFields = [.accept: "1", .cookie: "x", .accept: "2", .server: "y", .accept: "3"]
        fields[values: .accept] = ["a"]
        #expect(fields.map(\.value) == ["a", "x", "y"])
        fields[values: .accept] = ["b", "c"]
        #expect(fields.map(\.value) == ["b", "x", "y", "c"])
        fields[.accept] = nil
        #expect(fields.map(\.value) == ["x", "y"])
        fields[.cookie] = "a=1; b=2"
        #expect(fields[values: .cookie] == ["a=1", "b=2"])
        #expect(fields[.cookie] == "a=1; b=2")
    }
}

extension `HTTPTypes Tests` {
    @Test
    func `a request is read as leniently as upstream reads it`() throws {
        let request = try HTTPRequest(parsed: Self.parsed([":method": "GET", "connection": "close"]))
        #expect(request.scheme == nil)
        #expect(request.headerFields.count == 1)
        let extended = try HTTPRequest(parsed: Self.parsed([":protocol": "websocket", ":method": "CONNECT"]))
        #expect(extended.extendedConnectProtocol == "websocket")
        #expect(extended.debugDescription == "(CONNECT) ")
    }

    @Test(
        arguments: [
            [":method": "GET", ":method": "GET"],
            [":method": "G T"],
            [":path": "/"],
            [":method": "GET", ":status": "200"],
            [":other": "1", ":method": "GET"],
            ["accept": "a", ":method": "GET"],
            [":method": "GET", "content-length": "1", "content-length": "2"],
            [":method": "GET", "location": "1", "location": "2"],
        ] as [KeyValuePairs<String, String>]
    )
    func `a malformed request is refused`(_ pairs: KeyValuePairs<String, String>) throws {
        let fields = try Self.parsed(pairs)
        #expect(throws: (any Swift.Error).self) { try HTTPRequest(parsed: fields) }
    }

    @Test
    func `a malformed response or trailer section is refused`() throws {
        for pairs in [[":status": "20"], [":status": "2x0"], [:], [":status": "200", ":path": "/"]] as [KeyValuePairs<String, String>] {
            let fields = try Self.parsed(pairs)
            #expect(throws: (any Swift.Error).self) { try HTTPResponse(parsed: fields) }
        }
        let status = try Self.parsed([":status": "200"])
        #expect(throws: (any Swift.Error).self) { try HTTPFields(parsedTrailerFields: status) }
        #expect(try HTTPResponse(parsed: Self.parsed([":status": "007"])).status.code == 7)
    }

    @Test
    func `a status keeps its three digits, its kind and its phrase`() throws {
        #expect(HTTPResponse(status: 7).pseudoHeaderFields.status.value == "007")
        #expect(HTTPResponse(status: 0).status.code == 0)
        #expect(
            [99, 100, 200, 300, 400, 599, 600].map { HTTPResponse.Status(code: $0).kind }
                == [.invalid, .informational, .successful, .redirection, .clientError, .serverError, .invalid]
        )
        #expect(HTTPResponse.Status(code: 200, reasonPhrase: "a\n\u{100}\tb\u{E9}").reasonPhrase == "a  \tb\u{E9}")
        #expect(HTTPResponse.Status(code: 200, reasonPhrase: "\u{100}").reasonPhrase == "\u{100}")
        #expect(HTTPResponse.Status.ok == HTTPResponse.Status(code: 200, reasonPhrase: "Fine"))
        #expect("\(HTTPResponse.Status.earlyHints)" == "103 Early Hints")
        #expect("\(HTTPResponse(status: 299))" == "299 ")
        var response = HTTPResponse(status: .ok)
        let copy = response
        response.status = .notFound
        #expect(copy.status == .ok)
        #expect(response.status.reasonPhrase == "Not Found")
    }

    @Test
    func `error codes print as upstream prints them`() {
        #expect("\(HTTP2ErrorCode.noError)" == "NO_ERROR (0x0)")
        #expect("\(HTTP3ErrorCode.noError)" == "H3_NO_ERROR (0x100)")
        #expect("\(HTTP3ErrorCode.qpackDecoderStreamError)" == "QPACK_DECODER_STREAM_ERROR (0x202)")
        #expect("\(HTTP3ErrorCode.datagramError)" == "0x33")
    }

    @Test
    func `a header value that is not UTF-8 crosses Foundation as ISO Latin 1`() throws {
        let url = try #require(URL(string: "https://a.example/p?q"))
        var request = HTTPRequest(url: url)
        request.headerFields.append(HTTPField(name: .accept, value: [0x61, 0xE9]))
        let converted = try #require(URLRequest(httpRequest: request))
        #expect(converted.value(forHTTPHeaderField: "Accept") == "a\u{E9}")
        #expect(converted.httpRequest == request)
        request.path = "\u{0}"
        #expect(request.path?.isEmpty == true)
    }
}
