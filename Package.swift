// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.6.0"
let runtimeChecksum = "ec5e95926931e4030793b005da691b37526ac4b7de55a04fa822f3577cf8a408"
let interfacesChecksum = "88091f2d1ffdbc391a6fe4a0d61f8b5d90d31610ab02791162b47c27ef659a7a"
let mlxChecksum = "4be72754bd4ef366c2580051c0c66242bb3db28fc5ae18ed8991c53048196dc1"
let pilChecksum = "e16471c5f8f89ac5d57944ce1ff52cacee33af3af6f116da2092b45dc4866e69"
let usdkitChecksum = "fa6bdcbfe0d3988fcb3b33dc1ff18ec25ba489e7c0daac3a04abd2a8ca50fdd4"
let gitChecksum = "5d0cfe680ed3d06f2e1fdd3c845486f7975cfb88a63b166c12fd23f9e7f8d4fb"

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
