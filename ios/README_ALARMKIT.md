# iOS AlarmKit & AltStore Sideloading Setup (Xcode 26+)

All iOS Swift code, Xcode target wiring, and cloud unsigned build configuration are in place. **Native Swift compilation and physical iPhone verification remain pending because development ran on Windows.**

## What Is Already Configured
1. **`ios/Runner/Alarms/`** (wired into `Runner` target in `Runner.xcodeproj/project.pbxproj`):
   - `AlarmTypes.swift`, `HabitAlarmMetadata.swift` (`nonisolated` + `Sendable`), `AlarmKitManager.swift`, `NotificationFallbackManager.swift`, `IosAlarmChannelHandler.swift`, and `AppDelegate.swift`.
2. **`ios/HabitOnAlarmWidget/`** (fully registered in `Runner.xcodeproj/project.pbxproj` and `Runner.xcscheme`):
   - `HabitOnAlarmWidget` target (`com.habiton.habitOn.HabitOnAlarmWidget`, `IPHONEOS_DEPLOYMENT_TARGET = 14.0` matching `Runner`) embedded into `Runner.app/PlugIns/` above `Thin Binary`.
   - `Widget.xcconfig` (`#include "../Flutter/Generated.xcconfig"`), complete `Info.plist`, and `<dict/>` `HabitOnAlarmWidget.entitlements` (no App Groups required).
   - `AlarmKit.framework` linked **Weak / Optional** on both `Runner` and `HabitOnAlarmWidget`.
3. **Cloud Unsigned Build & Personal Windows Sideloading**:
   - GitHub Actions workflow: `.github/workflows/ios-unsigned-ipa.yml` (`macos-26` runner -> produces `HabitON-unsigned.ipa`).
   - Full installation & 7-day refresh instructions: `docs/ALTSTORE_SIDELOADING_GUIDE.md`.
   - Detailed setup & entitlement notes: `docs/IOS_SETUP.md`.
