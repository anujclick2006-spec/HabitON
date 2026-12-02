# HabitON Windows -> Cloud macOS -> AltStore Personal Sideloading Guide

This guide explains how to compile HabitON on a cloud macOS runner (**without owning a Mac or paid Apple Developer membership**) and personally install it on your iPhone from **Windows 11** using **AltServer / AltStore**.

---

## 1. Prerequisites Overview

- **Cloud Build**: A GitHub repository containing this HabitON project (GitHub Actions provides free `macos-26` minutes on public repositories and free monthly allowances on personal repositories).
- **Windows 11 PC**:
  - **Apple iTunes** and **Apple iCloud** downloaded directly as classic desktop installers from Apple (AltServer requires non-Microsoft-Store versions; see [AltStore FAQ / official installer links](https://faq.altstore.io/)).
  - **AltServer for Windows** installed and running in the Windows system tray.
- **iPhone**:
  - USB Lightning / USB-C cable for initial setup and Wi-Fi sync enablement.
  - Free Apple ID (Personal Team) — **no \$99/year Apple Developer Program required**.
  - **iOS 26+** required for native `AlarmKit` alerts; earlier iOS versions (14+) run HabitON cleanly using `UNUserNotificationCenter` notification fallbacks.

---

## 2. Step 1 — Compile the Unsigned IPA on Cloud macOS

HabitON includes [.github/workflows/ios-unsigned-ipa.yml](../.github/workflows/ios-unsigned-ipa.yml), which builds an unsigned iOS release bundle containing:
- Main app: `Runner.app` (`com.habiton.habitOn`, HabitON icon & `#111827` splash screen)
- Weakly linked `AlarmKit.framework` & `NSAlarmKitUsageDescription` + `NSSupportsLiveActivities`
- Embedded extension: `Runner.app/PlugIns/HabitOnAlarmWidget.appex` (`com.habiton.habitOn.HabitOnAlarmWidget`)

### How to Trigger & Download on Windows 11

1. Push your repository to GitHub (or merge changes into `main`).
2. Open your repository on GitHub in a browser and click **Actions**.
3. Select **Build Unsigned iOS IPA (AltStore Sideloading)**.
4. Click **Run workflow** -> confirm branch (`main`) -> **Run workflow**.
   - Note: Never store Apple ID passwords or signing secrets in GitHub Secrets or repository files — this workflow compiles an **unsigned** `.ipa` (`--no-codesign`).
5. Once the workflow finishes cleanly (~8–15 minutes on `macos-26`), scroll down to **Artifacts** on the workflow summary page and download **`HabitON-iOS-Unsigned-IPA`**.
6. Extract the downloaded `.zip` archive in Windows Explorer (e.g., to `C:\Users\<YourName>\Downloads\HabitON-iOS-Unsigned-IPA\`) to reveal **`HabitON-unsigned.ipa`** (and optional checksum `HabitON-unsigned.ipa.sha256`).

---

## 3. Step 2 — Prepare Windows 11 & AltStore

1. Install **classic desktop iTunes** and **classic iCloud for Windows** (uninstall Microsoft Store editions if present, then reboot).
2. Connect your iPhone to Windows via USB and tap **Trust This Computer** on the iPhone.
3. Open **iTunes**, select your iPhone icon, and enable **"Sync with this iPhone over Wi-Fi"** -> click **Apply**.
4. Install and launch **AltServer** on Windows (allow Windows Defender Firewall access on Private networks when prompted so Wi-Fi refresh works).
5. Left-click the **AltServer** diamond icon in the Windows taskbar tray -> **Install AltStore** -> select your iPhone.
6. Enter your Apple ID and password when AltServer prompts (credentials go directly from AltServer to Apple authentication servers locally; never stored in HabitON).
7. On your iPhone:
   - Trust your Apple ID developer certificate under **Settings -> General -> VPN & Device Management -> Apple Development: \<your email\> -> Trust**.
   - Enable Developer Mode under **Settings -> Privacy & Security -> Developer Mode -> On** (requires one iPhone reboot on iOS 16+).

---

## 4. Step 3 — Sideload `HabitON-unsigned.ipa` onto Your iPhone

1. Copy **`HabitON-unsigned.ipa`** onto your iPhone:
   - Save it to **iCloud Drive / Files** from Windows browser, or copy it via iTunes File Sharing / local transfer into the **Files** app on iPhone.
2. Open **AltStore** on your iPhone.
3. Tap **My Apps** -> tap **`+`** in the top-left corner -> select **`HabitON-unsigned.ipa`**.
4. Make sure AltServer is running on your Windows PC on the same Wi-Fi network (or connected over USB).
5. **Important — "App Extensions" Prompt**:
   - AltStore detects `HabitOnAlarmWidget.appex` inside the IPA and asks whether to **Keep App Extensions** or **Remove App Extensions**.
   - **Recommended first try (`Keep App Extensions`)**: Preserves the embedded WidgetKit / AlarmKit Live Activity extension (`HabitOnAlarmWidget`), consuming **2 App IDs** out of your free Apple ID's 10-slot rolling pool (`com.habiton.habitOn` + `com.habiton.habitOn.HabitOnAlarmWidget`).
   - **Fallback (`Remove App Extensions`)**: Strips `HabitOnAlarmWidget.appex` so HabitON consumes only **1 App ID** (useful if you sideload multiple extension-heavy apps near the 10-App-ID ceiling). Note that stripping extensions disables the snooze Live Activity / widget view, while the main HabitON app continues to run.
6. AltServer/AltStore will sign `HabitON-unsigned.ipa` with your free Personal Team profile and install **HabitON** on your home screen.

---

## 5. Free Apple Personal Team Compatibility Matrix

Free Apple IDs (Personal Teams) impose strict provisioning rules enforced by Apple — **neither AltStore nor any CI workflow can bypass paid-only Apple entitlements**:

| Feature / Capability | Status with Free Apple ID (AltStore) | Details |
| --- | --- | --- |
| Offline Drift SQLite, Habit CRUD, Streaks, Statistics, History, Multi-Theme UI | **Fully Compatible** | Pure local SQLite storage (`schemaVersion = 1`), zero network/cloud entitlements required. |
| `UNUserNotificationCenter` Fallback Alerts (`Dismiss`, `Snooze 5m/10m`) | **Fully Compatible** | Uses standard local notifications (`HABITON_FALLBACK_ALARM_CATEGORY`). |
| `HabitOnAlarmWidget` (`Widget.entitlements = <dict/>`) | **Supported (2 App IDs)** / Strip optional | Intentionally uses **zero App Groups** (`com.apple.security.application-groups` is not required because `HabitAlarmMetadata` is serialized directly in `AlarmAttributes`). Requires keeping extensions in AltStore and staying under 10 rolling App IDs. Note: widgets signed by free profiles pause when the 7-day certificate expires. |
| Native `AlarmKit` (`iOS 26+`) | **Compiles Cleanly / Device Runtime Depends on Personal Team Enforcement** | HabitON includes `NSAlarmKitUsageDescription` and requires no paid-only `.entitlements` keys in source. However, **actual on-device `AlarmManager.shared` daemon behavior under AltStore Personal Team re-signing on physical iOS 26 hardware is unverified from Windows**. If iOS rejects daemon registration or signing under a free container (`schedulingError` / `permissionDenied`), HabitON refuses to fake a native alarm and surfaces explicit status (or `notificationFallback` when permitted and enabled). |
| App Groups / Critical Alerts / Paid Push Entitlements | **Not Requested / Unsupported on Free ID** | Intentionally omitted so Personal Team signing never gets blocked by restricted portal capabilities. |

---

## 6. 7-Day Expiry & Refresh Workflow

Apple limits **all** apps signed with a free Apple ID (including AltStore and HabitON) to a **7-day provisioning profile lifetime**.

### How to Avoid Expiration

1. **Automatic Wi-Fi Refresh (Recommended)**:
   - Keep **AltServer** running in the Windows tray (enable *Launch at startup* in AltServer settings).
   - Ensure your iPhone and Windows PC are on the same local Wi-Fi network at least once every 3–5 days (charging overnight usually triggers Background App Refresh automatically).
2. **Manual Refresh (Inside 7 Days)**:
   - Open **AltStore** on your iPhone -> **My Apps** -> tap **`Refresh All`** (or the **`X days` pill** next to HabitON) while your PC runs AltServer over Wi-Fi or USB.
   - This resets the timer back to **7 days** **without losing your Drift SQLite database or habits**.

### What Happens If 7 Days Expire?

- When the 7-day signature expires, tapping HabitON shows `"HabitON is No Longer Available"` and background alarm triggers stop until refreshed.
- **Do NOT delete HabitON from your iPhone** (deleting the app erases your local SQLite database!).
- Instead:
  1. Connect your iPhone to Windows via USB and ensure **AltServer** is running.
  2. Re-install **AltStore** from AltServer if AltStore itself also expired (use the same Apple ID).
  3. Open AltStore -> **Refresh All** (or sideload the same `HabitON-unsigned.ipa` over the existing app cleanly to renew the certificate **while preserving your SQLite habits and streaks**).
- Note on **3-App / 10-App-ID Limits**: AltStore uses 1 of 3 active app slots (leaving 2 for HabitON + 1 other app). Registered App IDs expire automatically 7 days after registration.
