// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.5.1"
let runtimeChecksum = "5405b881ccbb45a66c662e327b0a28eb73334dcb0cc78a1ed55be2db13ba03fc"
let interfacesChecksum = "838c8a4b7583e9321017d532cadb67c1fc2ee4cb6bfaa0cc0b7430a32c94f6e3"
let mlxChecksum = "207570d2b94184bee9269cebc75ab47b0e93825ba5c6f6039ba6074576310842"
let pilChecksum = "63c177b032c2fd9a3e855a116565d87096114434bd32e0bcc5c5825af8b3c408"
let usdkitChecksum = "6c13f45a1efc4a636b75d734957ec5f31d1111f17129cffa9ba7a9550ec1c301"
let gitChecksum = "cb82e45550bb03785d552c2f3e918a6a52bf20174adbc51e51a1e7665be6fb54"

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
