// swift-tools-version: 6.4

import PackageDescription

// PyPrompt's Scripts/release-runtime.sh sets these for each release.
let version = "0.0.0"
let runtimeChecksum = "0000000000000000000000000000000000000000000000000000000000000000"
let interfacesChecksum = "0000000000000000000000000000000000000000000000000000000000000000"

let releases = "https://github.com/pyprompt/pyprompt-runtime/releases/download/\(version)"

let package = Package(
    name: "pyprompt-runtime",
    platforms: [.iOS(.v27), .macOS(.v27), .visionOS(.v27)],
    products: [
        .library(
            name: "PyPromptRuntime",
            targets: ["PyPromptRuntime", "PyPromptRuntimeInterfaces"]
        ),
    ],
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
    ]
)
