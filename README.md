# swift-http-types

A fork of [apple/swift-http-types](https://github.com/apple/swift-http-types) 1.9.0: its API over rule.codes' packages. Not affiliated with apple.

The original is the work of apple, under the Apache 2.0 licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-APACHE` and `NOTICE`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Apple's [swift-http-types](https://github.com/apple/swift-http-types) 1.9.0, over rule.codes' [ietf-rfc-9110](https://github.com/rule-codes/ietf-rfc-9110), [ietf-rfc-9113](https://github.com/rule-codes/ietf-rfc-9113), [ietf-rfc-9114](https://github.com/rule-codes/ietf-rfc-9114), [ietf-rfc-9204](https://github.com/rule-codes/ietf-rfc-9204), [ietf-rfc-9297](https://github.com/rule-codes/ietf-rfc-9297) and [ietf-rfc-10008](https://github.com/rule-codes/ietf-rfc-10008).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The modules are still `HTTPTypes` and `HTTPTypesFoundation`, and Apple's own tests pass against it.

| Apple's name | What gives it here |
|---|---|
| The value of an `HTTPField` | a wrapper that holds a `Field.Value` of ietf-rfc-9110, which keeps octets that are not UTF-8 as they came. The wrapper holds what is Apple's choice: every control character becomes a space, not only the three that RFC 9110 forbids; text values are equal as Swift strings are, so also when their octets differ; a value is coded as ISO Latin 1 |
| `HTTPField.Name` | Apple's two strings, checked by the token rule of ietf-rfc-9110. The names of the pseudo-header fields are those of ietf-rfc-9113 |
| `HTTPRequest.Method`, `HTTPResponse.Status` | Apple's types; their values and the kinds of status come from ietf-rfc-9110 and its additional status codes, and `QUERY` from ietf-rfc-10008 |
| `HTTP2ErrorCode`, `HTTP3ErrorCode` | wrappers over `Error.Code` of ietf-rfc-9113 and ietf-rfc-9114. The codes of QPACK come from ietf-rfc-9204, and the code of datagrams from ietf-rfc-9297; as in Apple's library, the description of the latter shows no name |
| `HTTPFields`, `HTTPRequest`, `HTTPResponse` and their pseudo-header fields, `init(parsed:)`, `HTTPVersion` | Apple's code: it keeps an indexing strategy with each field, and accepts messages that RFC 9113 calls malformed, which the types of rule.codes refuse |
| `HTTPRequest.url` and `HTTPTypesFoundation` | Apple's code, over Foundation |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-http-types", from: "1.9.0")
.product(name: "HTTPTypes", package: "swift-http-types")

// This fork
.package(url: "https://github.com/rule-forks/swift-http-types", branch: "main")
.product(name: "HTTPTypes", package: "swift-http-types")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the upstream's name here, so the `package:` names stay. Where another dependency still takes `https://github.com/apple/swift-http-types`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/apple/swift-http-types --mirror https://github.com/rule-forks/swift-http-types
swift package config set-mirror --original https://github.com/apple/swift-http-types.git --mirror https://github.com/rule-forks/swift-http-types
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 that also takes Apple's swift-openapi-runtime 1.13.4 proved these lines on 25 December 2026: with the mirror it builds and runs, and without it the build does not finish.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

The trait `FoundationURL` is on by default, as in Apple's package. Without it, `HTTPTypes` does not link Foundation.

The fork's own tests, in `Fork Tests`, cover what Apple's tests do not reach: every octet in a field value, malformed messages, coding, and status codes and phrases. They pass against Apple's 1.9.0 too.

No rule.codes package depends on this one.

## Notice

The names, tests and the code marked above as Apple's are Apple's and the Swift project authors', under the Apache 2.0 licence in `LICENSE-APACHE`, with their notice in `NOTICE` and their contributors in `CONTRIBUTORS.txt`. Each file that comes from the upstream keeps its header, and a changed one says so.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the Apache 2.0 licence (`LICENSE-APACHE` and `NOTICE`).
