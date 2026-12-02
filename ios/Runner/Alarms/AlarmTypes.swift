import Foundation

/// Platform-neutral representation of a habit alarm configuration decoded from
/// the `com.habiton/alarms` MethodChannel payload.
struct HabitAlarmRequest {
    let habitId: String
    let habitName: String
    let description: String?
    let hour: Int
    let minute: Int
    let repeatType: String
    let weekdays: [Int] // ISO-8601: 1 = Monday ... 7 = Sunday
    let snoozeDurationMinutes: Int
    let timezoneId: String
    let notificationEnabled: Bool

    init?(arguments: [String: Any]) {
        guard let rawId = arguments["habitId"] as? String else { return nil }
        let trimmedId = rawId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else { return nil }

        let rawName = (arguments["habitName"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = (rawName?.isEmpty == false) ? rawName! : "HabitON Alarm"

        let rawWeekdays = (arguments["weekdays"] as? [NSNumber])?.map { $0.intValue }
            ?? (arguments["weekdays"] as? [Int])
            ?? [1, 2, 3, 4, 5, 6, 7]
        let filteredWeekdays = Array(Set(rawWeekdays.filter { (1...7).contains($0) })).sorted()
        let finalWeekdays = filteredWeekdays.isEmpty ? [1, 2, 3, 4, 5, 6, 7] : filteredWeekdays

        let rawHour = (arguments["hour"] as? NSNumber)?.intValue ?? 0
        let rawMinute = (arguments["minute"] as? NSNumber)?.intValue ?? 0
        let rawSnooze = (arguments["snoozeDurationMinutes"] as? NSNumber)?.intValue ?? 5
        let rawTz = (arguments["timezoneId"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        self.habitId = trimmedId
        self.habitName = resolvedName
        self.description = arguments["description"] as? String
        self.hour = min(max(rawHour, 0), 23)
        self.minute = min(max(rawMinute, 0), 59)
        self.repeatType = (arguments["repeatType"] as? String) ?? "daily"
        self.weekdays = finalWeekdays
        self.snoozeDurationMinutes = (rawSnooze == 10) ? 10 : 5
        self.timezoneId = (rawTz?.isEmpty == false) ? rawTz! : TimeZone.current.identifier
        self.notificationEnabled = (arguments["notificationEnabled"] as? Bool) ?? true
    }
}

enum IosDeliveryMode: String, Codable {
    case nativeAlarm
    case notificationFallback
    case permissionDenied
    case disabled
    case schedulingError
}

struct AlarmMappingRecord: Codable, Equatable {
    let habitId: String
    let platformUUID: String
    let deliveryMode: IosDeliveryMode
    let hour: Int
    let minute: Int
    let weekdays: [Int]
    let snoozeDurationMinutes: Int
    let timezoneId: String
    let notificationEnabled: Bool
    let nextTriggerUtcMillis: Int64?
}

/// Converts ISO-8601 weekdays (1=Monday .. 7=Sunday) to Foundation Calendar
/// weekdays and computes upcoming trigger timestamps in the active timezone.
enum WeekdayAndTriggerHelper {
    /// Apple `Calendar` (`gregorian`) uses 1 = Sunday, 2 = Monday ... 7 = Saturday.
    static func isoWeekdayToAppleCalendar(_ isoWeekday: Int) -> Int? {
        guard (1...7).contains(isoWeekday) else { return nil }
        return isoWeekday == 7 ? 1 : isoWeekday + 1
    }

    static func computeNextTriggerUtcMillis(
        now: Date = Date(),
        timezoneId: String,
        hour: Int,
        minute: Int,
        weekdays: [Int]
    ) -> Int64? {
        guard !weekdays.isEmpty, (0...23).contains(hour), (0...59).contains(minute) else {
            return nil
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timezoneId) ?? TimeZone.current

        let appleDays = Set(weekdays.compactMap(isoWeekdayToAppleCalendar))
        guard !appleDays.isEmpty else { return nil }

        let nowStartOfDay = calendar.startOfDay(for: now)
        for dayOffset in 0...14 {
            guard let candidateDay = calendar.date(byAdding: .day, value: dayOffset, to: nowStartOfDay) else {
                continue
            }
            let weekdayComponent = calendar.component(.weekday, from: candidateDay)
            guard appleDays.contains(weekdayComponent) else { continue }

            var comps = calendar.dateComponents([.year, .month, .day], from: candidateDay)
            comps.hour = hour
            comps.minute = minute
            comps.second = 0

            if let candidateDate = calendar.date(from: comps), candidateDate > now {
                return Int64((candidateDate.timeIntervalSince1970 * 1000.0).rounded())
            }
        }
        return nil
    }
}

/// Persistent mapping store linking HabitON string habit IDs to stable UUIDs
/// and delivery states across app restarts and reconciliations.
final class AlarmMappingStore {
    private let defaults: UserDefaults
    private let storageKey = "habiton.ios.alarm_mappings.v1"

    init(userDefaults: UserDefaults = .standard) {
        self.defaults = userDefaults
    }

    func getAllRecords() -> [String: AlarmMappingRecord] {
        guard let data = defaults.data(forKey: storageKey) else {
            return [:]
        }
        do {
            return try JSONDecoder().decode([String: AlarmMappingRecord].self, from: data)
        } catch {
            return [:]
        }
    }

    func getRecord(for habitId: String) -> AlarmMappingRecord? {
        return getAllRecords()[habitId]
    }

    func getOrCreateUUID(for habitId: String) -> UUID {
        if let existing = getRecord(for: habitId),
           let uuid = UUID(uuidString: existing.platformUUID) {
            return uuid
        }
        return UUID()
    }

    func saveRecord(_ record: AlarmMappingRecord) {
        var all = getAllRecords()
        all[record.habitId] = record
        persist(all)
    }

    func removeRecord(for habitId: String) {
        var all = getAllRecords()
        all.removeValue(forKey: habitId)
        persist(all)
    }

    func clearAll() {
        defaults.removeObject(forKey: storageKey)
    }

    private func persist(_ records: [String: AlarmMappingRecord]) {
        if let data = try? JSONEncoder().encode(records) {
            defaults.set(data, forKey: storageKey)
        }
    }
}
