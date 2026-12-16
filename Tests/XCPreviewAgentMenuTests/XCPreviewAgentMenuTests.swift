import SwiftUI
import Testing
import XCPreviewAgentMenu

struct XCPreviewAgentMenuTests {
  @Test func previewMenuFixIsInactiveOutsideXcodePreviews() {
    #expect(!PreviewMenuFix.isInstalled)
  }

  @MainActor @Test func previewMenuFixInstallIsANoOpOutsideXcodePreviews() {
    PreviewMenuFix.install()
    #expect(!PreviewMenuFix.isInstalled)
  }

  @MainActor @Test func previewMenuFixInstallIsIdempotentAcrossRepeatedCalls() {
    for _ in 0..<5 {
      PreviewMenuFix.install()
    }
    #expect(!PreviewMenuFix.isInstalled)
  }

  @MainActor @Test func previewMenuFixViewModifierCompilesAndStaysInactiveOutsidePreviews() {
    let view = Text("Exhibition Filters")
      .previewMenuFix()
    _ = view
    #expect(!PreviewMenuFix.isInstalled)
  }
}
