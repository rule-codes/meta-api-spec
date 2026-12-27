// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "meta-api-spec",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Meta API Spec", targets: ["Meta API Spec"]),
        .library(name: "Meta API Spec OpenAPI", targets: ["Meta API Spec OpenAPI"]),
        .library(name: "Meta API Spec Command", targets: ["Meta API Spec Command"]),
    ],
    traits: [
        .trait(
            name: "OpenAPI",
            description: "Meta API Spec OpenAPI: the files as one OpenAPI description, from which a client is generated"
        ),
        .trait(
            name: "Command",
            description: "Meta API Spec Command: the command that writes the OpenAPI description of a folder of the files",
            enabledTraits: ["OpenAPI"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/meta-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/openapi", branch: "main"),
        .package(url: "https://github.com/rule-codes/version", branch: "main"),
        .package(url: "https://github.com/rule-codes/command", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
    ],
    targets: [
        .target(
            name: "Meta API Spec",
            dependencies: [
                .product(name: "Meta", package: "meta-publications"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Version", package: "version"),
            ]
        ),
        .target(
            name: "Meta API Spec OpenAPI",
            dependencies: [
                .target(name: "Meta API Spec"),
                .product(name: "OpenAPI", package: "openapi"),
            ]
        ),
        .target(
            name: "Meta API Spec Command",
            dependencies: [
                .target(name: "Meta API Spec OpenAPI"),
                .product(name: "Command", package: "command", condition: .when(traits: ["Command"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Command"])),
            ]
        ),
        .testTarget(
            name: "Meta API Spec Tests",
            dependencies: [
                .target(name: "Meta API Spec")
            ]
        ),
        .testTarget(
            name: "Meta API Spec OpenAPI Tests",
            dependencies: [
                .target(name: "Meta API Spec OpenAPI")
            ]
        ),
        .testTarget(
            name: "Meta API Spec Command Tests",
            dependencies: [
                .target(name: "Meta API Spec Command"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Command"])),
                .product(name: "File System Test Support", package: "file-system", condition: .when(traits: ["Command"])),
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
