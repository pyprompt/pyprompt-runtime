// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.5.1-alpha.1"
let runtimeChecksum = "feb91094cce6fee09542fb8bc2ede65b1645191e0fb640cee07aad4d748f9e25"
let interfacesChecksum = "8d397f2a99078d28c0f52de92b9d93043511a46513b2fc0c832d05119cccaa70"
let mlxChecksum = "b4e4a97efc292804ef79c430e6cc9939fef311043ae4bbed8b62b1309d65e410"
let pilChecksum = "d4ccf51f9dc6837038a6b269a2d5ba33cd9f7f80c26f947093ccbafb64aa8926"
let usdkitChecksum = "876282bacc82a76c72672327c70fff7b001a85db303522e7f6adaa6d301eb1ab"
let gitChecksum = "fbde2f984ec72a0dc2da21e3bcce9bbbd7a9e6ccd1ed710394c1488dde407137"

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
