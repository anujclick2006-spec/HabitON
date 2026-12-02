import Foundation
import UserNotifications

/// Manages `UNUserNotificationCenter` notification fallback alerts for iOS
/// versions prior to iOS 26 or when `AlarmKit` permission is denied/unavailable.
final class NotificationFallbackManager {
    static let categoryIdentifier = "HABITON_FALLBACK_ALARM_CATEGORY"
    static let actionStopIdentifier = "HABITON_FALLBACK_STOP"
    static let actionSnooze5Identifier = "HABITON_FALLBACK_SNOOZE_5"
    static let actionSnooze10Identifier = "HABITON_FALLBACK_SNOOZE_10"

    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func configureCategories() {
        let stopAction = UNNotificationAction(
            identifier: Self.actionStopIdentifier,
            title: "Dismiss",
            options: []
        )
        let snooze5Action = UNNotificationAction(
            identifier: Self.actionSnooze5Identifier,
            title: "Snooze 5m",
            options: []
        )
        let snooze10Action = UNNotificationAction(
            identifier: Self.actionSnooze10Identifier,
            title: "Snooze 10m",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Self.categoryIdentifier,
            actions: [stopAction, snooze5Action, snooze10Action],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    func isAuthorized() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined, .denied:
            return false
        @unknown default:
            return false
        }
    }

    func requestAuthorization() async -> Bool {
        configureCategories()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func scheduleFallback(
        request: HabitAlarmRequest,
        store: AlarmMappingStore
    ) async -> [String: Any?] {
        let uuid = store.getOrCreateUUID(for: request.habitId)
        await cancelFallbackNotifications(habitId: request.habitId)

        guard await isAuthorized() else {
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
                "errorMessage": "Notification permission denied for fallback alerts.",
            ]
        }

        configureCategories()
        let timeZone = TimeZone(identifier: request.timezoneId) ?? TimeZone.current

        for isoDay in request.weekdays {
            guard let appleDay = WeekdayAndTriggerHelper.isoWeekdayToAppleCalendar(isoDay) else {
                continue
            }
            var dateComps = DateComponents()
            dateComps.timeZone = timeZone
            dateComps.hour = request.hour
            dateComps.minute = request.minute
            dateComps.weekday = appleDay

            let content = UNMutableNotificationContent()
            content.title = "\(request.habitName) (Reminder)"
            if let desc = request.description, !desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                content.body = "\(desc) • Notification fallback (AlarmKit unavailable)"
            } else {
                content.body = "Scheduled reminder notification fallback (AlarmKit unavailable)."
            }
            content.sound = .default
            content.categoryIdentifier = Self.categoryIdentifier
            content.userInfo = [
                "habitId": request.habitId,
                "habitName": request.habitName,
                "snoozeDurationMinutes": request.snoozeDurationMinutes,
                "isFallback": true,
            ]

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComps, repeats: true)
            let identifier = fallbackIdentifier(habitId: request.habitId, isoWeekday: isoDay)
            let notifRequest = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )
            try? await center.add(notifRequest)
        }

        let nextTrigger = WeekdayAndTriggerHelper.computeNextTriggerUtcMillis(
            timezoneId: request.timezoneId,
            hour: request.hour,
            minute: request.minute,
            weekdays: request.weekdays
        )
        let record = AlarmMappingRecord(
            habitId: request.habitId,
            platformUUID: uuid.uuidString,
            deliveryMode: .notificationFallback,
            hour: request.hour,
            minute: request.minute,
            weekdays: request.weekdays,
            snoozeDurationMinutes: request.snoozeDurationMinutes,
            timezoneId: request.timezoneId,
            notificationEnabled: request.notificationEnabled,
            nextTriggerUtcMillis: nextTrigger
        )
        store.saveRecord(record)

        return [
            "habitId": request.habitId,
            "platformAlarmId": uuid.uuidString,
            "deliveryMode": IosDeliveryMode.notificationFallback.rawValue,
            "success": true,
            "nextTriggerUtcMillis": nextTrigger,
            "timezoneId": request.timezoneId,
        ]
    }

    func scheduleSnoozeNotification(habitId: String, habitName: String, minutes: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "\(habitName) (Snoozed)"
        content.body = "Snoozed reminder notification (\(minutes)m)."
        content.sound = .default
        content.categoryIdentifier = Self.categoryIdentifier
        content.userInfo = [
            "habitId": habitId,
            "habitName": habitName,
            "snoozeDurationMinutes": minutes,
            "isFallback": true,
        ]

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(max(1, minutes) * 60),
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: "habiton.fb.\(habitId).snooze",
            content: content,
            trigger: trigger
        )
        try? await center.add(request)
    }

    func cancelFallbackNotifications(habitId: String) async {
        let prefix = "habiton.fb.\(habitId)."
        let pending = await center.pendingNotificationRequests()
        let pendingIds = pending.map { $0.identifier }.filter { $0.hasPrefix(prefix) }
        if !pendingIds.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: pendingIds)
        }

        let delivered = await center.deliveredNotifications()
        let deliveredIds = delivered.map { $0.request.identifier }.filter { $0.hasPrefix(prefix) }
        if !deliveredIds.isEmpty {
            center.removeDeliveredNotifications(withIdentifiers: deliveredIds)
        }
    }

    func cancelAllFallbackNotifications() async {
        let prefix = "habiton.fb."
        let pending = await center.pendingNotificationRequests()
        let pendingIds = pending.map { $0.identifier }.filter { $0.hasPrefix(prefix) }
        if !pendingIds.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: pendingIds)
        }
    }

    func activeFallbackHabitIds() async -> Set<String> {
        let prefix = "habiton.fb."
        let pending = await center.pendingNotificationRequests()
        var habitIds = Set<String>()
        for req in pending where req.identifier.hasPrefix(prefix) {
            if let habitId = req.content.userInfo["habitId"] as? String {
                habitIds.insert(habitId)
            }
        }
        return habitIds
    }

    private func fallbackIdentifier(habitId: String, isoWeekday: Int) -> String {
        return "habiton.fb.\(habitId).w\(isoWeekday)"
    }
}
