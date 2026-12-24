// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.6.0-alpha.1"
let runtimeChecksum = "a5115528460f342f931d7a4f2145b3d6c56163f0bed81d8e4006e483809b8535"
let interfacesChecksum = "72788fbbe91a91f49a543b3b6a4279be0a1606e540c19fb8a3b0c84c6b640a4d"
let mlxChecksum = "e8d35f9b580ecf1ad09a3be60beb4d227c437be0902bdb6c9fdedbb7b7a023a4"
let pilChecksum = "057e7a89c8df82039d5b350a67bd05e85466f7a6ab4d72685110082c672b2354"
let usdkitChecksum = "a26fd3a5560814ca9c5cb6fc740fd0248adca6ecd16bcb5dd755a32b357b86b9"
let gitChecksum = "f22a9f6528fa478b6203cf0a82b9aeba343244a76e0cbb4a69de7f16f6e9cf1b"

let releases = "https://github.com/pyprompt/pyprompt-runtime/releases/download/\(version)"

// The optional parts: a trait each, which adds its framework.
let parts = [
    ("MLX", mlxChecksum),
    ("PIL", pilChecksum),
    ("USDKit", usdkitChecksum),
    ("Git", gitChecksum),
]

let package = Package(
    name: "pyprompt-runtime",
    platforms: [.iOS(.v27), .macOS(.v27), .visionOS(.v27)],
    products: [
        .library(
            name: "PyPromptRuntime",
            targets: ["PyPromptRuntime", "PyPromptRuntimeInterfaces", "PyPromptRuntimeParts"]
        ),
    ],
    traits: Set(parts.map { .trait(name: $0.0) }),
    targets: [
        // Python, SwiftPy and the core modules, as a dynamic framework.
        .binaryTarget(
            name: "PyPromptRuntime",
            url: "\(releases)/PyPromptRuntime.xcframework.zip",
            checksum: runtimeChecksum
        ),
        // The SwiftPy and CPython interfaces that PyPromptRuntime's API names.
        .binaryTarget(
            name: "PyPromptRuntimeInterfaces",
            url: "\(releases)/PyPromptRuntimeInterfaces.xcframework.zip",
            checksum: interfacesChecksum
        ),
        // No code: a binary target can't depend on a trait, a target can.
        .target(
            name: "PyPromptRuntimeParts",
            dependencies: parts.map { .target(name: "PyPrompt\($0.0)", condition: .when(traits: [$0.0])) }
        ),
    ] + parts.map { name, checksum in
        .binaryTarget(
            name: "PyPrompt\(name)",
            url: "\(releases)/PyPrompt\(name).xcframework.zip",
            checksum: checksum
        )
    }
)
