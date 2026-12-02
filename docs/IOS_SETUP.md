# HabitON iOS Setup Guide (Cloud macOS + Local Xcode 26+)

HabitON's iOS Xcode workspace (`ios/Runner.xcworkspace`), CocoaPods `Podfile`, `HabitOnAlarmWidget` extension target, weak `AlarmKit.framework` linkage, `Info.plist` keys, and GitHub Actions cloud build workflow are fully configured in the repository.

> **Platform Boundary**: Because development ran on Windows 11 without macOS hardware, Swift compilation (`Runner`, `HabitOnAlarmWidget`, `RunnerTests`) and physical iPhone AlarmKit verification have **not** executed locally and require a cloud `macos-26` runner or a Mac with Xcode 26+.

---

## 1. Configured Xcode Project Architecture (`ios/`)

- **Main App Target (`Runner`, `com.habiton.habitOn`, `IPHONEOS_DEPLOYMENT_TARGET = 14.0`)**:
  - `ios/Runner/AppDelegate.swift`: Registers `IosAlarmChannelHandler` on `MethodChannel('com.habiton/alarms')` using Flutter's `FlutterImplicitEngineDelegate` and forwards `UNUserNotificationCenterDelegate` actions.
  - `ios/Runner/Alarms/AlarmTypes.swift`: MethodChannel argument parsing (`HabitAlarmRequest`), `AlarmMappingStore` (`UserDefaults`), ISO weekday to Apple Calendar weekday mapping, and next-trigger helpers.
  - `ios/Runner/Alarms/HabitAlarmMetadata.swift`: `nonisolated public struct HabitAlarmMetadata: AlarmMetadata, Codable, Hashable, Sendable` shared across **both** `Runner` and `HabitOnAlarmWidget` targets (`#if canImport(AlarmKit)`, `@available(iOS 26.0, *)`).
  - `ios/Runner/Alarms/AlarmKitManager.swift`: Schedules recurring relative alarms via `AlarmManager.shared` and configures native `.countdown` snooze behavior (`Alarm.CountdownDuration(preAlert: nil, postAlert: ...)`).
  - `ios/Runner/Alarms/NotificationFallbackManager.swift`: `UNUserNotificationCenter` recurring weekday reminders (`HABITON_FALLBACK_ALARM_CATEGORY`) with `Dismiss`, `Snooze 5m`, and `Snooze 10m` actions returning `deliveryMode = "notificationFallback"`.
  - `ios/Runner/Alarms/IosAlarmChannelHandler.swift`: Coordinates permissions, scheduling, updates, cancellations, and reconciliation honestly across AlarmKit and notification fallback.
  - **Frameworks**: `System/Library/Frameworks/AlarmKit.framework` is linked as **Optional / Weak** (`ATTRIBUTES = (Weak, );`) so iOS `< 26` launches safely without dyld symbol crashes.
  - **`ios/Runner/Info.plist`**: Declares `NSAlarmKitUsageDescription` and `NSSupportsLiveActivities = true`.

- **Widget Extension Target (`HabitOnAlarmWidget`, `com.habiton.habitOn.HabitOnAlarmWidget`, `IPHONEOS_DEPLOYMENT_TARGET = 14.0`)**:
  - Registered in `ios/Runner.xcodeproj/project.pbxproj` (`PBXNativeTarget`, `com.apple.product-type.app-extension`) and `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`.
  - Embedded into `Runner.app/PlugIns/HabitOnAlarmWidget.appex` via `Embed Foundation Extensions` (`dstSubfolderSpec = 13`) placed **above `Thin Binary`** to prevent Xcode build cycles.
  - `ios/HabitOnAlarmWidget/HabitOnAlarmWidget.swift`: Compiles `@main struct HabitOnAlarmWidgetBundle: WidgetBundle` back to iOS 14.0 with `HabitOnAlarmStatusWidget`, while gating `HabitOnAlarmLiveActivity` (`ActivityConfiguration(for: AlarmAttributes<HabitAlarmMetadata>.self)`) under `#if canImport(AlarmKit)` + `if #available(iOS 26.0, *)`.
  - `ios/HabitOnAlarmWidget/Widget.xcconfig`: Imports `../Flutter/Generated.xcconfig` so `$(FLUTTER_BUILD_NAME)` and `$(FLUTTER_BUILD_NUMBER)` resolve cleanly in `ios/HabitOnAlarmWidget/Info.plist`.
  - `ios/HabitOnAlarmWidget/HabitOnAlarmWidget.entitlements`: `<dict/>` (no paid-only App Group entitlement required).
  - **Frameworks**: Links `WidgetKit.framework`, `SwiftUI.framework`, and Weak `AlarmKit.framework`.

- **CocoaPods (`ios/Podfile`)**:
  - Locks `platform :ios, '14.0'` cleanly for Flutter plugins (`flutter_timezone`, `path_provider_foundation`) and `RunnerTests` without interfering with `HabitOnAlarmWidget`.

---

## 2. Option A — Cloud macOS Unsigned IPA Build (Recommended Without a Mac)

Use [ios-unsigned-ipa.yml](../.github/workflows/ios-unsigned-ipa.yml) on GitHub Actions (`macos-26` + Xcode 26+) and install on Windows 11 with AltStore / AltServer:

- See the complete step-by-step walkthrough in [AltStore Sideloading Guide](ALTSTORE_SIDELOADING_GUIDE.md).

---

## 3. Option B — Building Locally on macOS + Xcode 26+

If building later on a Mac:

```bash
flutter pub get
flutter build ios --config-only --release --no-codesign
cd ios && pod install --repo-update && cd ..
open ios/Runner.xcworkspace
```

To run XCTests cleanly (`ios/RunnerTests/AlarmMappingTests.swift`):

```bash
flutter build ios --debug --simulator --no-codesign
xcodebuild test \
  -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO
```
