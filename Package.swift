// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.6.0-alpha.2"
let runtimeChecksum = "918b918b42a37b7642336004f6523cc53e5aefa871a09f94b8836376ad841782"
let interfacesChecksum = "93a98d882683b7fb27f29eea178a95909f44390d26c512fa4038e361ffa1a5eb"
let mlxChecksum = "95f6a5bcf43d548c3d4c170c7cdabcfcc3f61ac2d5c78db84250b5dff5af09c2"
let pilChecksum = "236b12d5a98b4019c3f1e1e939b353c22a325596f7e924cb461f85d9299c4153"
let usdkitChecksum = "38a283ab0aa591287e695ce85d9928a1209d8f9b7ec7705e9d758e1ccff666d4"
let gitChecksum = "aacae3024c3069db8041be03d9ece5154ccc056b051fbd47427d5e95b072c57e"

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
