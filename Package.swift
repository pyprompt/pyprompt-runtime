// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.5.0"
let runtimeChecksum = "416b3d5a348ac948009aa7868372670c21e19c3017137f3bbb6910b0d643e079"
let interfacesChecksum = "50ba30523fbb5bc5638ff9b622a2f49c828d68d4cc17b7f40460db4f7cd331b3"
let mlxChecksum = "942525f441957dcf1c6e938eae9c16f9e05352b9d01ab8e7ad27281a03e8dd83"
let pilChecksum = "1c202ffe525b21a6a65cca54492ee30217b2a118ac5fd7dd1b838280d9ddc0ff"
let usdkitChecksum = "14aeeee53b4557c6bca0c26b143b1173ec89c1081ce51d6bf183f99a94bc7cb0"
let gitChecksum = "b51a3711875e4a735235913c6795a0834e62c91d4c2e22f36235c6a47aead30a"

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
