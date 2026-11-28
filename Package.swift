// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "0.0.0"
let runtimeChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let interfacesChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let mlxChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let pilChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let usdkitChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let gitChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let icloudChecksum = "0000000000000000000000000000000000000000000000000000000000000000"

let releases = "https://github.com/pyprompt/pyprompt-runtime/releases/download/\(version)"

// The optional parts: a trait each, which adds its framework.
let parts = [
    ("MLX", mlxChecksum),
    ("PIL", pilChecksum),
    ("USDKit", usdkitChecksum),
    ("Git", gitChecksum),
    ("iCloud", icloudChecksum),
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
