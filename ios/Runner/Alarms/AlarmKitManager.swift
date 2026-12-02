import Foundation
import SwiftUI

#if canImport(AlarmKit)
import AlarmKit
#endif

/// Encapsulates Apple `AlarmKit` (iOS 26+) scheduling, authorization checks,
/// native snooze countdown configuration, cancellation, and inspection.
final class AlarmKitManager {
    func isSupportedOnDevice() -> Bool {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            return true
        }
        #endif
        return false
    }

    func authorizationStatusString() -> String {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            switch AlarmManager.shared.authorizationState {
            case .authorized:
                return "authorized"
            case .denied:
                return "denied"
            case .notDetermined:
                return "notDetermined"
            @unknown default:
                return "unavailable"
            }
        }
        #endif
        return "unavailable"
    }

    func requestAuthorization() async -> String {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            do {
                let state = try await AlarmManager.shared.requestAuthorization()
                switch state {
                case .authorized:
                    return "authorized"
                case .denied:
                    return "denied"
                case .notDetermined:
                    return "notDetermined"
                @unknown default:
                    return "unavailable"
                }
            } catch {
                return "denied"
            }
        }
        #endif
        return "unavailable"
    }

    func scheduleNativeAlarm(
        request: HabitAlarmRequest,
        store: AlarmMappingStore
    ) async -> [String: Any?]? {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            guard AlarmManager.shared.authorizationState == .authorized else {
                return nil
            }

            let uuid = store.getOrCreateUUID(for: request.habitId)
            // Cancel prior instance for this UUID cleanly before rescheduling.
            try? AlarmManager.shared.cancel(id: uuid)

            let localeWeekdays = mapIsoWeekdaysToLocale(request.weekdays)
            let relativeTime = Alarm.Schedule.Relative.Time(
                hour: request.hour,
                minute: request.minute
            )
            let recurrence: Alarm.Schedule.Relative.Recurrence =
                localeWeekdays.isEmpty ? .never : .weekly(localeWeekdays)
            let schedule = Alarm.Schedule.relative(
                Alarm.Schedule.Relative(time: relativeTime, repeats: recurrence)
            )

            let stopButton = AlarmButton(
                text: "Stop",
                textColor: .white,
                systemImageName: "stop.circle.fill"
            )
            let snoozeButton = AlarmButton(
                text: "Snooze \(request.snoozeDurationMinutes)m",
                textColor: .white,
                systemImageName: "zzz"
            )
            let alertPresentation = AlarmPresentation.Alert(
                title: LocalizedStringResource(stringLiteral: request.habitName),
                stopButton: stopButton,
                secondaryButton: snoozeButton,
                secondaryButtonBehavior: .countdown
            )
            let countdownPresentation = AlarmPresentation.Countdown(
                title: LocalizedStringResource(
                    stringLiteral: "\(request.habitName) • Snoozed"
                )
            )
            let presentation = AlarmPresentation(
                alert: alertPresentation,
                countdown: countdownPresentation
            )

            let metadata = HabitAlarmMetadata(
                habitId: request.habitId,
                habitName: request.habitName,
                habitDescription: request.description,
                snoozeMinutes: request.snoozeDurationMinutes
            )
            let attributes = AlarmAttributes(
                presentation: presentation,
                metadata: metadata,
                tintColor: Color(red: 0.486, green: 0.227, blue: 0.929)
            )

            let countdownDuration = Alarm.CountdownDuration(
                preAlert: nil,
                postAlert: TimeInterval(request.snoozeDurationMinutes * 60)
            )
            let configuration = AlarmManager.AlarmConfiguration(
                countdownDuration: countdownDuration,
                schedule: schedule,
                attributes: attributes,
                sound: .default
            )

            do {
                let scheduled = try await AlarmManager.shared.schedule(
                    id: uuid,
                    configuration: configuration
                )
                let nextTrigger = WeekdayAndTriggerHelper.computeNextTriggerUtcMillis(
                    timezoneId: request.timezoneId,
                    hour: request.hour,
                    minute: request.minute,
                    weekdays: request.weekdays
                )
                let record = AlarmMappingRecord(
                    habitId: request.habitId,
                    platformUUID: scheduled.id.uuidString,
                    deliveryMode: .nativeAlarm,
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
                    "platformAlarmId": scheduled.id.uuidString,
                    "deliveryMode": IosDeliveryMode.nativeAlarm.rawValue,
                    "success": true,
                    "nextTriggerUtcMillis": nextTrigger,
                    "timezoneId": request.timezoneId,
                ]
            } catch {
                return [
                    "habitId": request.habitId,
                    "platformAlarmId": uuid.uuidString,
                    "deliveryMode": IosDeliveryMode.schedulingError.rawValue,
                    "success": false,
                    "timezoneId": request.timezoneId,
                    "errorCode": "alarmkit_schedule_failed",
                    "errorMessage": error.localizedDescription,
                ]
            }
        }
        #endif
        return nil
    }

    func cancelNativeAlarm(uuid: UUID) {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            try? AlarmManager.shared.stop(id: uuid)
            try? AlarmManager.shared.cancel(id: uuid)
        }
        #endif
    }

    func cancelAllNativeAlarms(store: AlarmMappingStore) {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            if let existing = try? AlarmManager.shared.alarms {
                for alarm in existing {
                    try? AlarmManager.shared.stop(id: alarm.id)
                    try? AlarmManager.shared.cancel(id: alarm.id)
                }
            }
            for record in store.getAllRecords().values {
                if let uuid = UUID(uuidString: record.platformUUID) {
                    try? AlarmManager.shared.stop(id: uuid)
                    try? AlarmManager.shared.cancel(id: uuid)
                }
            }
        }
        #endif
    }

    func activeNativeAlarmIds() -> Set<String> {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            if let alarms = try? AlarmManager.shared.alarms {
                return Set(alarms.map { $0.id.uuidString })
            }
        }
        #endif
        return []
    }

    #if canImport(AlarmKit)
    @available(iOS 26.0, *)
    private func mapIsoWeekdaysToLocale(_ isoDays: [Int]) -> [Locale.Weekday] {
        return isoDays.compactMap { day in
            switch day {
            case 1: return .monday
            case 2: return .tuesday
            case 3: return .wednesday
            case 4: return .thursday
            case 5: return .friday
            case 6: return .saturday
            case 7: return .sunday
            default: return nil
            }
        }
    }
    #endif
}
