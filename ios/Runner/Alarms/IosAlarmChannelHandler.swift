import Flutter
import Foundation
import UIKit
import UserNotifications

/// Handles `MethodChannel('com.habiton/alarms')` on iOS, routing iOS 26+
/// alarms through `AlarmKitManager` and falling back honestly to
/// `NotificationFallbackManager` when AlarmKit is unavailable or denied.
final class IosAlarmChannelHandler {
    static let channelName = "com.habiton/alarms"

    private let store = AlarmMappingStore()
    private let alarmKitManager = AlarmKitManager()
    private let fallbackManager = NotificationFallbackManager()

    func register(with registrar: FlutterPluginRegistrar) {
        fallbackManager.configureCategories()
        let channel = FlutterMethodChannel(
            name: Self.channelName,
            binaryMessenger: registrar.messenger()
        )
        channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call: call, result: result)
        }
    }

    func handleNotificationResponse(_ response: UNNotificationResponse) -> Bool {
        let category = response.notification.request.content.categoryIdentifier
        guard category == NotificationFallbackManager.categoryIdentifier else {
            return false
        }

        let userInfo = response.notification.request.content.userInfo
        let habitId = (userInfo["habitId"] as? String) ?? ""
        let habitName = (userInfo["habitName"] as? String) ?? "HabitON Alarm"

        switch response.actionIdentifier {
        case NotificationFallbackManager.actionSnooze5Identifier:
            Task {
                await fallbackManager.scheduleSnoozeNotification(
                    habitId: habitId,
                    habitName: habitName,
                    minutes: 5
                )
            }
            return true
        case NotificationFallbackManager.actionSnooze10Identifier:
            Task {
                await fallbackManager.scheduleSnoozeNotification(
                    habitId: habitId,
                    habitName: habitName,
                    minutes: 10
                )
            }
            return true
        case NotificationFallbackManager.actionStopIdentifier,
             UNNotificationDismissActionIdentifier:
            return true
        default:
            return false
        }
    }

    private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "requestAlarmPermissions":
            Task { @MainActor in
                result(await requestPermissions())
            }
        case "checkAlarmPermissions":
            Task { @MainActor in
                result(await checkPermissions())
            }
        case "openAlarmPermissionSettings":
            DispatchQueue.main.async {
                guard let url = URL(string: UIApplication.openSettingsURLString) else {
                    result(false)
                    return
                }
                UIApplication.shared.open(url, options: [:]) { opened in
                    result(opened)
                }
            }
        case "scheduleAlarm", "updateAlarm":
            guard let args = call.arguments as? [String: Any],
                  let request = HabitAlarmRequest(arguments: args) else {
                result(
                    FlutterError(
                        code: "invalid_arguments",
                        message: "Expected valid habit alarm configuration map.",
                        details: nil
                    )
                )
                return
            }
            Task { @MainActor in
                result(await scheduleOrFallback(request: request))
            }
        case "cancelAlarm":
            guard let args = call.arguments as? [String: Any],
                  let habitId = args["habitId"] as? String,
                  !habitId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                result(
                    FlutterError(
                        code: "invalid_arguments",
                        message: "Missing habitId.",
                        details: nil
                    )
                )
                return
            }
            Task { @MainActor in
                result(await cancelAlarm(habitId: habitId))
            }
        case "cancelAllHabitAlarms":
            Task { @MainActor in
                result(await cancelAllAlarms())
            }
        case "getScheduledAlarms":
            Task { @MainActor in
                result(await getScheduledAlarms())
            }
        case "reconcileScheduledAlarms":
            let args = call.arguments as? [String: Any]
            let rawAlarms = args?["alarms"] as? [[String: Any]] ?? []
            let requests = rawAlarms.compactMap(HabitAlarmRequest.init(arguments:))
            Task { @MainActor in
                result(await reconcile(desiredRequests: requests))
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func checkPermissions() async -> [String: Any?] {
        let notificationsGranted = await fallbackManager.isAuthorized()
        let alarmKitStatus = alarmKitManager.authorizationStatusString()
        let exactGranted = alarmKitStatus == "authorized"
        let supportedAlarmKit = alarmKitManager.isSupportedOnDevice()
        let canNative = exactGranted
        let requiresSettings =
            (supportedAlarmKit && alarmKitStatus == "denied") || !notificationsGranted

        let message: String
        if canNative {
            message = "Apple AlarmKit and notifications are authorized for native iOS alarms."
        } else if supportedAlarmKit && alarmKitStatus == "denied" {
            message = notificationsGranted
                ? "AlarmKit access denied in Settings. Using notification fallback reminders."
                : "AlarmKit and notification permissions are denied in Settings."
        } else if !supportedAlarmKit {
            message = notificationsGranted
                ? "Device is running iOS < 26 (AlarmKit unavailable). Using UNUserNotificationCenter fallback."
                : "AlarmKit unavailable on this iOS version; allow notifications for reminders."
        } else {
            message = "Request AlarmKit and notification access to schedule iOS alarms."
        }

        return [
            "exactAlarmGranted": exactGranted,
            "notificationsGranted": notificationsGranted,
            "canScheduleNativeAlarm": canNative,
            "requiresUserSettings": requiresSettings,
            "isSupported": true,
            "platform": "ios",
            "alarmKitStatus": alarmKitStatus,
            "statusMessage": message,
        ]
    }

    private func requestPermissions() async -> [String: Any?] {
        _ = await fallbackManager.requestAuthorization()
        if alarmKitManager.isSupportedOnDevice() {
            _ = await alarmKitManager.requestAuthorization()
        }
        return await checkPermissions()
    }

    private func scheduleOrFallback(request: HabitAlarmRequest) async -> [String: Any?] {
        // Attempt genuine native iOS 26+ AlarmKit scheduling first.
        if let nativeResult = await alarmKitManager.scheduleNativeAlarm(
            request: request,
            store: store
        ) {
            await fallbackManager.cancelFallbackNotifications(habitId: request.habitId)
            return nativeResult
        }

        // Cleanly cancel any leftover AlarmKit schedule before switching modes.
        if let existing = store.getRecord(for: request.habitId),
           let uuid = UUID(uuidString: existing.platformUUID) {
            alarmKitManager.cancelNativeAlarm(uuid: uuid)
        }

        if request.notificationEnabled {
            return await fallbackManager.scheduleFallback(request: request, store: store)
        }

        let uuid = store.getOrCreateUUID(for: request.habitId)
        let deniedRecord = AlarmMappingRecord(
            habitId: request.habitId,
            platformUUID: uuid.uuidString,
            deliveryMode: .permissionDenied,
            hour: request.hour,
            minute: request.minute,
            weekdays: request.weekdays,
            snoozeDurationMinutes: request.snoozeDurationMinutes,
            timezoneId: request.timezoneId,
            notificationEnabled: request.notificationEnabled,
            nextTriggerUtcMillis: nil
        )
        store.saveRecord(deniedRecord)
        return [
            "habitId": request.habitId,
            "platformAlarmId": uuid.uuidString,
            "deliveryMode": IosDeliveryMode.permissionDenied.rawValue,
            "success": false,
            "timezoneId": request.timezoneId,
            "errorCode": "permission_denied",
            "errorMessage": "AlarmKit unavailable or denied and fallback notifications disabled.",
        ]
    }

    private func cancelAlarm(habitId: String) async -> Bool {
        let existing = store.getRecord(for: habitId)
        if let record = existing, let uuid = UUID(uuidString: record.platformUUID) {
            alarmKitManager.cancelNativeAlarm(uuid: uuid)
        }
        await fallbackManager.cancelFallbackNotifications(habitId: habitId)
        store.removeRecord(for: habitId)
        return existing != nil
    }

    private func cancelAllAlarms() async -> Int {
        let count = store.getAllRecords().count
        alarmKitManager.cancelAllNativeAlarms(store: store)
        await fallbackManager.cancelAllFallbackNotifications()
        store.clearAll()
        return count
    }

    private func getScheduledAlarms() async -> [[String: Any?]] {
        let nativeActiveIds = alarmKitManager.activeNativeAlarmIds()
        let fallbackActiveHabitIds = await fallbackManager.activeFallbackHabitIds()
        let records = store.getAllRecords().values.sorted { $0.habitId < $1.habitId }

        return records.map { record in
            let isPending: Bool
            switch record.deliveryMode {
            case .nativeAlarm:
                isPending = nativeActiveIds.isEmpty || nativeActiveIds.contains(record.platformUUID)
            case .notificationFallback:
                isPending = fallbackActiveHabitIds.contains(record.habitId)
            case .permissionDenied, .disabled, .schedulingError:
                isPending = false
            }

            return [
                "habitId": record.habitId,
                "platformAlarmId": record.platformUUID,
                "deliveryMode": record.deliveryMode.rawValue,
                "isPending": isPending,
                "nextTriggerUtcMillis": record.nextTriggerUtcMillis,
                "hour": record.hour,
                "minute": record.minute,
                "weekdays": record.weekdays,
                "timezoneId": record.timezoneId,
            ]
        }
    }

    private func reconcile(desiredRequests: [HabitAlarmRequest]) async -> [String: Any?] {
        let desiredIds = Set(desiredRequests.map { $0.habitId })
        let existingIds = Array(store.getAllRecords().keys)
        var cancelledHabitIds: [String] = []

        for existingId in existingIds where !desiredIds.contains(existingId) {
            if await cancelAlarm(habitId: existingId) {
                cancelledHabitIds.append(existingId)
            }
        }

        var results: [[String: Any?]] = []
        for request in desiredRequests {
            results.append(await scheduleOrFallback(request: request))
        }

        return [
            "results": results,
            "cancelledHabitIds": cancelledHabitIds,
            "scheduledAlarms": await getScheduledAlarms(),
            "permissionState": await checkPermissions(),
        ]
    }
}
