# XCPreviewAgentMenu

Fixes a macOS 27 Xcode Previews crash (`EXC_BREAKPOINT`) whenever a SwiftUI `Menu`, `Picker(.menu)`, or `.contextMenu` opens inside `XCPreviewAgent`.
Link the package once and menus work automatically in Debug previews, while Release builds compile out every line of runtime code and every private-API string.

## Contents

- [Usage](#usage)
- [Why it crashes](#why-it-crashes)
- [How the fix works](#how-the-fix-works)
- [Release and platform safety](#release-and-platform-safety)
- [Requirements](#requirements)
- [Installation](#installation)
- [License](#license)

## Usage

Adding `XCPreviewAgentMenu` as a target dependency and importing it in a preview file installs the workaround automatically on library load:

```swift
import SwiftUI
import XCPreviewAgentMenu

#Preview("Exhibition Filters") {
  ExhibitionFilterBar()
}
```

### Static-archive fallback

When `XCPreviewAgentMenu` is linked as a static archive without `-ObjC`, the linker can dead-strip unreferenced object files before `+load` runs. Attach `.previewMenuFix()` to a preview — or call `PreviewMenuFix.install()` on `@MainActor` — to retain the loader symbol; both are thread-safe, idempotent no-ops if `+load` already ran. Read `PreviewMenuFix.isInstalled` to check activation state.

```swift
import SwiftUI
import XCPreviewAgentMenu

#Preview("Exhibition Filters") {
  ExhibitionFilterBar()
    .previewMenuFix()
}
```

## Why it crashes

On macOS 27, `ViewBridge` swizzles `-[NSWindow styleMask]` inside `XCPreviewAgent` and ORs bit 20 (`0x100000`) onto any window rejected by `+[NSPreviewTargetController _windowMayOrder:]`. That allowlist includes `NSPopupMenuWindow` but omits macOS 27's Liquid Glass child window `AppKit._NSGlassEffectWindow`, causing `Menu`, `Picker(.menu)`, and `.contextMenu` to trap with `EXC_BREAKPOINT` in `contentRectForFrameRect:styleMask:`.

## How the fix works

`XCPreviewAgentMenu` links an internal Objective-C target (`_XCPreviewAgentMenuObjC`) whose `+[XCPreviewAgentMenuLoader load]` runs on library load in Debug macOS builds when `XCODE_RUNNING_FOR_PREVIEWS == "1"`. It swizzles `+[NSPreviewTargetController _windowMayOrder:]` to return `YES` for instances of `AppKit._NSGlassEffectWindow` and delegates every other window directly to the original implementation.

## Release and platform safety

- **Release / App Store safe:** `_XCPreviewAgentMenuObjC` guards its entire implementation behind a Debug-only preprocessor macro (`XCPREVIEW_AGENT_MENU_DEBUG`, set only via `.when(configuration: .debug)`) and `TARGET_OS_OSX`. In Release builds, the Objective-C loader class, all runtime swizzling, and every private-API string (`NSPreviewTargetController`, `_windowMayOrder:`, `AppKit._NSGlassEffectWindow`) compile out completely.
- **Multi-platform safe:** On iOS, tvOS, watchOS, and visionOS, `XCPreviewAgentMenu` compiles to empty no-ops so multi-platform packages can depend on it unconditionally.
- **Forward compatible:** Every dynamic class, selector, and method lookup is nil-guarded, so future macOS releases cleanly do nothing if Apple fixes the allowlist or renames those symbols.
- **Zero dependencies:** Depends only on Apple system frameworks (`SwiftUI`, `Foundation`, and the Objective-C runtime in Debug macOS builds).

## Requirements

- Swift 6.4
- macOS 14+, iOS 17+, tvOS 17+, watchOS 10+, or visionOS 1+ (non-macOS platforms compile as no-ops)
- No external dependencies

## Installation

Add `XCPreviewAgentMenu` to your `Package.swift` (placeholder URL until published to GitHub):

```swift
dependencies: [
  .package(url: "https://github.com/dpostigo/XCPreviewAgentMenu", from: "0.1.0")
]
```

Then add the product to any target whose previews open menus:

```swift
.target(
  name: "MuseumUI",
  dependencies: [
    .product(name: "XCPreviewAgentMenu", package: "XCPreviewAgentMenu")
  ]
)
```

## License

MIT. See [LICENSE](LICENSE).
