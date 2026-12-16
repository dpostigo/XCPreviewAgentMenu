import SwiftUI

#if DEBUG && os(macOS)
  import _XCPreviewAgentMenuObjC
#endif

/// Works around a macOS 27 `ViewBridge` bug that crashes `XCPreviewAgent` when opening menus in Xcode Previews.
public enum PreviewMenuFix {
  /// Returns `true` when the macOS Xcode Previews workaround has been installed in the current process.
  public static var isInstalled: Bool {
    #if DEBUG && os(macOS)
      return XCPreviewAgentMenuIsFixInstalled()
    #else
      return false
    #endif
  }

  /// Allowlists `AppKit._NSGlassEffectWindow` in `+[NSPreviewTargetController _windowMayOrder:]` during macOS Xcode Previews.
  @MainActor public static func install() {
    #if DEBUG && os(macOS)
      _ = XCPreviewAgentMenuInstallFix()
    #endif
  }
}

extension View {
  /// Installs `PreviewMenuFix` during view evaluation so native menus can open in macOS Xcode Previews.
  public func previewMenuFix() -> some View {
    #if DEBUG && os(macOS)
      PreviewMenuFix.install()
    #endif
    return self
  }
}
