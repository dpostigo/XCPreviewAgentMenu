#import "_XCPreviewAgentMenuObjC.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#if defined(XCPREVIEW_AGENT_MENU_DEBUG) && XCPREVIEW_AGENT_MENU_DEBUG && defined(TARGET_OS_OSX) && TARGET_OS_OSX

#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <os/lock.h>
#include <stdlib.h>
#include <string.h>

static os_unfair_lock gXCPreviewAgentMenuLock = OS_UNFAIR_LOCK_INIT;
static BOOL gXCPreviewAgentMenuInstalled = NO;

static BOOL XCPreviewAgentMenuIsRunningForPreviews(void) {
  const char *value = getenv("XCODE_RUNNING_FOR_PREVIEWS");
  return value != NULL && strcmp(value, "1") == 0;
}

static BOOL XCPreviewAgentMenuInstallLocked(void) {
  if (gXCPreviewAgentMenuInstalled) {
    return YES;
  }

  if (!XCPreviewAgentMenuIsRunningForPreviews()) {
    return NO;
  }

  Class controllerClass = NSClassFromString(@"NSPreviewTargetController");
  Class glassClass = NSClassFromString(@"AppKit._NSGlassEffectWindow");
  if (controllerClass == Nil || glassClass == Nil) {
    return NO;
  }

  SEL selector = NSSelectorFromString(@"_windowMayOrder:");
  Method method = class_getClassMethod(controllerClass, selector);
  if (method == NULL) {
    return NO;
  }

  typedef BOOL (*WindowMayOrderIMP)(id, SEL, id);
  WindowMayOrderIMP original = (WindowMayOrderIMP)method_getImplementation(method);
  if (original == NULL) {
    return NO;
  }

  IMP replacement = imp_implementationWithBlock(^BOOL(id targetClass, id window) {
    if (window != nil && [window isKindOfClass:glassClass]) {
      return YES;
    }
    return original(targetClass, selector, window);
  });

  method_setImplementation(method, replacement);
  gXCPreviewAgentMenuInstalled = YES;
  return YES;
}

@interface XCPreviewAgentMenuLoader : NSObject
@end

@implementation XCPreviewAgentMenuLoader

+ (void)load {
  XCPreviewAgentMenuInstallFix();
}

@end

bool XCPreviewAgentMenuInstallFix(void) {
  os_unfair_lock_lock(&gXCPreviewAgentMenuLock);
  BOOL installed = XCPreviewAgentMenuInstallLocked();
  os_unfair_lock_unlock(&gXCPreviewAgentMenuLock);
  return installed ? true : false;
}

bool XCPreviewAgentMenuIsFixInstalled(void) {
  os_unfair_lock_lock(&gXCPreviewAgentMenuLock);
  BOOL installed = gXCPreviewAgentMenuInstalled;
  os_unfair_lock_unlock(&gXCPreviewAgentMenuLock);
  return installed ? true : false;
}

#else

bool XCPreviewAgentMenuInstallFix(void) {
  return false;
}

bool XCPreviewAgentMenuIsFixInstalled(void) {
  return false;
}

#endif
