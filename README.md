# PyPrompt Runtime

PyPrompt's Python for your own app: CPython 3.15 with SwiftPy and PyPrompt's core modules
(`views`, `requests`, `audio`, `drawing`, `scenes`, `icloud`), as a prebuilt framework.

> **Not usable yet.** No release has been published, so `Package.swift` points at a
> placeholder (version `0.0.0`, zero checksums) and the package doesn't resolve. The first
> release fills them in.

Requires Xcode 27.2 or newer, and iOS, macOS or visionOS 27. The framework is arm64 only,
the simulators too.

## Add it to an app

1. In Xcode, **File → Add Package Dependencies…**
2. Enter `https://github.com/pyprompt/pyprompt-runtime`, choose a version rule, and add
   the **PyPromptRuntime** product to your app target.
3. Put your Python in a folder named `src` and add it to the app target as a folder
   reference, so it's copied into the bundle as `src`. Each package is a folder in it,
   like `src/hello/__init__.py`.
4. Use it from Swift:

```swift
import SwiftPy
import PyPromptRuntime

let hello = pyprompt.hello                 // src/hello from the app bundle, or nil
let text: String = try hello!.greet!("Swift")

let module = try pyprompt.import("hello", from: .main)   // throws PythonError
```

`pyprompt` starts Python and registers the core modules on first use, on the main actor.
A Python `views` view becomes SwiftUI through `PyObject.reference.view`.

## Optional parts

mlx, PIL, usdkit and git are frameworks of their own, so an app pays only for those
it uses. Turn on the package's trait for each (`MLX`, `PIL`, `USDKit`, `Git`) in
Xcode's package settings, then start them before anything else uses `pyprompt`:

```swift
let pyprompt = try PyPromptRuntime.start(parts: [.pil, .git])
```

A part whose trait is off throws an `ImportError`. Traits apply to the whole project, so an
app and its extensions get the same parts. mlx's simulator slice has no Metal
kernels, so try mlx on a device.

| Trait | Framework | Adds to an iOS app |
|---|---|---|
| `MLX` | PyPromptMLX | 16.1 MB |
| `PIL` | PyPromptPIL | 2.3 MB |
| `USDKit` | PyPromptUSDKit | 1.1 MB |
| `Git` | PyPromptGit | 1.8 MB |

The core framework itself is 14.7 MB. Sizes are the frameworks unpacked, before App Store
thinning.

## iCloud

`icloud` is a core module, off until the app names the container in its iCloud
entitlement:

```swift
let pyprompt = try PyPromptRuntime.start(iCloudContainer: "iCloud.com.example.app")
```

Until then, `icloud`'s calls raise a `RuntimeError` instead of reaching CloudKit, which
crashes an app that lacks the entitlement. An App Clip names its parent app's container.

Releases carry PyPrompt's version numbers: the runtime and the app are released together.

## Sample

`Sample/PyPromptSample.xcodeproj` is a SwiftUI app that calls a Python function and shows a
Python view, from `Sample/src/hello`. It uses this folder's package, so it builds once a
release exists.

## Licenses

The package is MIT licensed (`LICENSE`). The framework includes CPython, SwiftPy and other
software under their own licenses, and so do the parts: `THIRD_PARTY_NOTICES.md`. An app that ships the framework
should show those notices too.
