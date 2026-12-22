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
        .library(name: "Email", targets: ["Email"]),
        .library(name: "Email Foundation Integration", targets: ["Email Foundation Integration"]),
        .library(name: "Email Received", targets: ["Email Received"]),
        .library(name: "Email Account", targets: ["Email Account"]),
        .library(name: "Email Sending", targets: ["Email Sending"]),
        .library(name: "Email Outbox", targets: ["Email Outbox"]),
        .library(name: "Email Test Support", targets: ["Email Test Support"]),
        .library(name: "Email JSON", targets: ["Email JSON"]),
        .library(name: "Email Form", targets: ["Email Form"]),
    ],
    traits: [
        .trait(
            name: "EmailReceived",
            description: "Email Received and the dependencies only it needs"
        ),
        .trait(
            name: "FileSystem",
            description: "Email Outbox, over file-system"
        ),
        .trait(
            name: "JSON",
            description: "Email JSON: Email.Address as a JSON string, over json"
        ),
        .trait(
            name: "Form",
            description: "Email Form: Email.Address as a form value, over form"
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/domain", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Coder", "Parser", "Serializer"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2045", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2046", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2047", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2183", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2231", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2822", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5321", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6531", branch: "main", traits: ["RFC_2822"]),
        .package(url: "https://github.com/rule-codes/whatwg-encoding", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/form", branch: "main"),
    ],
    targets: [
        .target(
            name: "Email",
            dependencies: [
                .product(name: "Domain", package: "domain"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 2822", package: "ietf-rfc-2822"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 5321", package: "ietf-rfc-5321"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
                .product(name: "IETF RFC 6531 RFC 2822", package: "ietf-rfc-6531"),
            ]
        ),
        .target(
            name: "Email Foundation Integration",
            dependencies: [
                .target(name: "Email"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2045 Foundation Integration", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 2046 Foundation Integration", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 5322 Foundation Integration", package: "ietf-rfc-5322"),
            ]
        ),
        .target(
            name: "Email Received",
            dependencies: [
                .target(name: "Email"),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["EmailReceived"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["EmailReceived"])),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045", condition: .when(traits: ["EmailReceived"])),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046", condition: .when(traits: ["EmailReceived"])),
                .product(name: "IETF RFC 2047", package: "ietf-rfc-2047", condition: .when(traits: ["EmailReceived"])),
                .product(name: "IETF RFC 2183", package: "ietf-rfc-2183", condition: .when(traits: ["EmailReceived"])),
                .product(name: "IETF RFC 2231", package: "ietf-rfc-2231", condition: .when(traits: ["EmailReceived"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["EmailReceived"])),
                .product(name: "WHATWG Encoding", package: "whatwg-encoding", condition: .when(traits: ["EmailReceived"])),
            ]
        ),
        .target(
            name: "Email Account",
            dependencies: [
                .target(name: "Email"),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .target(
            name: "Email Sending",
            dependencies: [
                .target(name: "Email")
            ]
        ),
        .target(
            name: "Email Outbox",
            dependencies: [
                .target(name: "Email Sending"),
                .target(name: "Email"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["FileSystem"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["FileSystem"])),
            ]
        ),
        .target(
            name: "Email JSON",
            dependencies: [
                .target(name: "Email"),
                .product(name: "Either", package: "either", condition: .when(traits: ["JSON"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531", condition: .when(traits: ["JSON"])),
            ]
        ),
        .target(
            name: "Email Form",
            dependencies: [
                .target(name: "Email"),
                .product(name: "Form", package: "form", condition: .when(traits: ["Form"])),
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
            name: "Email Tests",
            dependencies: [
                .target(name: "Email"),
                .product(name: "Domain", package: "domain"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 2822", package: "ietf-rfc-2822"),
                .product(name: "IETF RFC 5321", package: "ietf-rfc-5321"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .testTarget(
            name: "Email Foundation Integration Tests",
            dependencies: [
                .target(name: "Email"),
                .target(name: "Email Foundation Integration"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .testTarget(
            name: "Email Received Tests",
            dependencies: [
                .target(name: "Email Received"),
                .target(name: "Email"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
            ]
        ),
        .testTarget(
            name: "Email Account Tests",
            dependencies: [
                .target(name: "Email Account"),
                .target(name: "Email"),
            ]
        ),
        .testTarget(
            name: "Email Sending Tests",
            dependencies: [
                .target(name: "Email Sending"),
                .target(name: "Email Outbox"),
                .target(name: "Email Test Support"),
                .target(name: "Email"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["FileSystem"])),
                .product(name: "File System Test Support", package: "file-system", condition: .when(traits: ["FileSystem"])),
            ]
        ),
        .testTarget(
            name: "Email JSON Tests",
            dependencies: [
                .target(name: "Email"),
                .target(name: "Email JSON"),
                .product(name: "Either", package: "either", condition: .when(traits: ["JSON"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
                .product(name: "IETF RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .testTarget(
            name: "Email Form Tests",
            dependencies: [
                .target(name: "Email"),
                .target(name: "Email Form"),
                .product(name: "Form", package: "form", condition: .when(traits: ["Form"])),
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
