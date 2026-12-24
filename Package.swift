// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-swift-http-types",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "HTTPTypes", targets: ["HTTPTypes"]),
        .library(name: "HTTPTypesFoundation", targets: ["HTTPTypesFoundation"]),
    ],
    traits: [
        .trait(name: "FoundationURL", description: "Enable HTTPRequest conveniences with Foundation URL"),
        .default(enabledTraits: ["FoundationURL"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9113", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9114", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9204", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9297", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-10008", branch: "main"),
    ],
    targets: [
        .target(
            name: "HTTPTypes",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IETF RFC 9110 Additional Status Codes", package: "ietf-rfc-9110"),
                .product(name: "IETF RFC 9113", package: "ietf-rfc-9113"),
                .product(name: "IETF RFC 9114", package: "ietf-rfc-9114"),
                .product(name: "IETF RFC 9204", package: "ietf-rfc-9204"),
                .product(name: "IETF RFC 9297", package: "ietf-rfc-9297"),
                .product(name: "IETF RFC 10008", package: "ietf-rfc-10008"),
            ]
        ),
        .target(
            name: "HTTPTypesFoundation",
            dependencies: [
                .target(name: "HTTPTypes")
            ]
        ),
        .testTarget(
            name: "HTTPTypesTests",
            dependencies: [
                .target(name: "HTTPTypes")
            ]
        ),
        .testTarget(
            name: "HTTPTypesFoundationTests",
            dependencies: [
                .target(name: "HTTPTypesFoundation")
            ]
        ),
        .testTarget(
            name: "HTTPTypes Fork Tests",
            dependencies: [
                .target(name: "HTTPTypes"),
                .target(name: "HTTPTypesFoundation"),
            ],
            path: "Fork Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}

for target in package.targets where target.type == .test {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}
