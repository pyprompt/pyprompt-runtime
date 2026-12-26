// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.6.1"
let runtimeChecksum = "caf0bc22033c38e3b0e9d4fa5c85b4ac450b8b9005998dada674b2dab9438e67"
let interfacesChecksum = "6c8031b53945ad0944e567e30d0025c9ef4c324c3df1ed0cf84f368606b7e5dd"
let mlxChecksum = "e3070ba1dc18ea777fbcf73f1a729aa1ff6be02172759fe8addb4d1c8b6d58c2"
let pilChecksum = "ff6b3744d24205ee93128e6d4a47c698c969541c17ebc7f2745ee1cfcc4786c1"
let usdkitChecksum = "bc147f12228a819bd9f13804698344358bd637c1fdf3f9ccf45184269ab41869"
let gitChecksum = "fc1179051bc1738fc0311a54c767181d82c42af285086d6bd670f0f97baa1fd1"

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
