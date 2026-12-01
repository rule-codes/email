// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "email",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Email",
            targets: ["Email"]
        ),
        .library(
            name: "Email Received",
            targets: ["Email Received"]
        ),
        .library(
            name: "Email Account",
            targets: ["Email Account"]
        ),
        .library(
            name: "Email Sending",
            targets: ["Email Sending"]
        ),
        .library(
            name: "Email Outbox",
            targets: ["Email Outbox"]
        ),
        .library(
            name: "Email Test Support",
            targets: ["Email Test Support"]
        ),
    ],
    traits: [
        .trait(
            name: "Translating",
            description: "Include TranslatedString integration for internationalization support"
        ),
        .trait(
            name: "EmailReceived",
            description: "Email Received and the dependencies only it needs"
        ),
        .trait(
            name: "EmailAddress",
            description: "Email Account, over swift-emailaddress-standard"
        ),
        .trait(
            name: "FileSystem",
            description: "Email Outbox, over swift-file-system"
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/email-standard", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2045", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-2046",
            branch: "main",
            traits: [.trait(name: "Coder", condition: .when(traits: ["EmailReceived"]))]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2047", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2183", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2231", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-encoding", branch: "main"),
        .package(url: "https://github.com/rule-codes/html", branch: "main"),
        .package(url: "https://github.com/rule-codes/dependencies", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/emailaddress-standard", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6531", branch: "main"),
        // PARKED with EmailMarkdown.swift (coenttb-ectomy 2026-07-12) — sole consumer:
        // .package(url: "https://github.com/swiftlang/swift-markdown", from: "0.4.0"),
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.1.2"),
        .package(
            url: "https://github.com/rule-codes/translating",
            branch: "main",
            traits: [.trait(name: "TranslatingPlatform", condition: .when(traits: ["Translating"]))]
        ),
    ],
    targets: [
        .target(
            name: "Email",
            dependencies: [
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "HTML", package: "html"),
                // HANDED OVER (E-1 R-3, 2026-07-13): the parked pf-html-era surface
                // (EmailDocument/EmailMarkdown/BaseStyles/Email+HTML + tests) now lives in
                // swift-email-html — live AppleMail .eml surface plus a Parked/ staging of
                // the pf-era files; their restore stays gated on the OPEN HTML-email story
                // (see swift-email-html Parked/Email/README.md).
                .product(name: "Dependencies", package: "dependencies"),
                .product(name: "OrderedCollections", package: "swift-collections"),
                .product(name: "Translating", package: "translating"),
                .product(name: "Translating Dependencies", package: "translating"),
            ],
            swiftSettings: [
                .define("TRANSLATING", .when(traits: ["Translating"]))
            ]
        ),
        .testTarget(
            name: "Email Tests",
            dependencies: [.target(name: "Email")]
        ),
        .target(
            name: "Email Received",
            dependencies: [
                .product(name: "RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "RFC 2047", package: "ietf-rfc-2047"),
                .product(name: "RFC 2183", package: "ietf-rfc-2183"),
                .product(name: "RFC 2231", package: "ietf-rfc-2231"),
                .product(name: "WHATWG Encoding", package: "whatwg-encoding"),
            ]
        ),
        .testTarget(
            name: "Email Received Tests",
            dependencies: [
                .target(name: "Email Received"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "Byte", package: "byte"),
                .product(name: "RFC 2045", package: "ietf-rfc-2045"),
            ]
        ),
        .target(
            name: "Email Account",
            dependencies: [
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .testTarget(
            name: "Email Account Tests",
            dependencies: [
                .target(name: "Email Account"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
            ]
        ),
        .target(
            name: "Email Sending",
            dependencies: [
                .product(name: "Email Standard", package: "email-standard")
            ]
        ),
        .target(
            name: "Email Outbox",
            dependencies: [
                .target(name: "Email Sending"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "File System", package: "file-system"),
            ]
        ),
        .target(
            name: "Email Test Support",
            dependencies: [
                .target(name: "Email Sending")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Email Sending Tests",
            dependencies: [
                .target(name: "Email Sending"),
                .target(name: "Email Outbox"),
                .target(name: "Email Test Support"),
                .product(name: "Email Standard", package: "email-standard"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "File System", package: "file-system"),
                .product(name: "File System Test Support", package: "file-system"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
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
