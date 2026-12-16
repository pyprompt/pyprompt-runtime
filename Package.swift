// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "2.5.1-alpha.2"
let runtimeChecksum = "1e99b9e83154fb9742a1c66ee1bfc6cb18e53680ae66fd7d55a7bfaecc97f3cc"
let interfacesChecksum = "9725326733abab17b6453881d005e4035a7a69260eede926cf7ec58b80339a33"
let mlxChecksum = "4f1b1db7facdedc2255e47f7dd3bd361a6603b51294fe8734e15c0c4b6fba377"
let pilChecksum = "4b435eb10c5cb2f810f23dda750b948970c490b39d5801cd0b7148ab1f670539"
let usdkitChecksum = "0a534d0b4bb6ac767d2c927304c6fa56204bb09aec23e8873123fd75b02e1e9c"
let gitChecksum = "4526fe59ac59e020bea98134e97411375ac8d32bbcf114bb090fab660f81a1fa"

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
