#ifndef XCPREVIEW_AGENT_MENU_OBJC_H
#define XCPREVIEW_AGENT_MENU_OBJC_H

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

// Installs the ViewBridge preview menu workaround when running inside macOS Xcode Previews.
bool XCPreviewAgentMenuInstallFix(void);

// Returns true once the ViewBridge preview menu workaround has been installed in this process.
bool XCPreviewAgentMenuIsFixInstalled(void);

#ifdef __cplusplus
}
#endif

#endif
