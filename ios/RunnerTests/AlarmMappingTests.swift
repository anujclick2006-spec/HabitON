import XCTest
@testable import Runner

final class AlarmMappingTests: XCTestCase {
    func testHabitAlarmRequest_parsesValidPayloadCleanly() {
        let request = HabitAlarmRequest(arguments: [
            "habitId": "habit-ios-1",
            "habitName": "Evening Read",
            "description": "10 pages",
            "hour": 21,
            "minute": 15,
            "repeatType": "custom_weekdays",
            "weekdays": [1, 3, 5],
            "snoozeDurationMinutes": 10,
            "timezoneId": "Asia/Kolkata",
            "notificationEnabled": true,
        ])

        XCTAssertNotNil(request)
        XCTAssertEqual(request?.habitId, "habit-ios-1")
        XCTAssertEqual(request?.hour, 21)
        XCTAssertEqual(request?.minute, 15)
        XCTAssertEqual(request?.weekdays, [1, 3, 5])
        XCTAssertEqual(request?.snoozeDurationMinutes, 10)
    }

    func testIsoWeekdayToAppleCalendar_mapsAllDaysCorrectly() {
        // ISO: 1=Mon..7=Sun -> Calendar: 1=Sun, 2=Mon..7=Sat
        XCTAssertEqual(WeekdayAndTriggerHelper.isoWeekdayToAppleCalendar(1), 2)
        XCTAssertEqual(WeekdayAndTriggerHelper.isoWeekdayToAppleCalendar(5), 6)
        XCTAssertEqual(WeekdayAndTriggerHelper.isoWeekdayToAppleCalendar(6), 7)
        XCTAssertEqual(WeekdayAndTriggerHelper.isoWeekdayToAppleCalendar(7), 1)
        XCTAssertNil(WeekdayAndTriggerHelper.isoWeekdayToAppleCalendar(0))
    }

    func testAlarmMappingStore_persistsAndRemovesStableUUIDs() {
        let suiteName = "habiton.test.alarm_mappings.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            XCTFail("Failed creating ephemeral UserDefaults suite.")
            return
        }
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = AlarmMappingStore(userDefaults: defaults)
        let firstUUID = store.getOrCreateUUID(for: "habit-a")
        let record = AlarmMappingRecord(
            habitId: "habit-a",
            platformUUID: firstUUID.uuidString,
            deliveryMode: .notificationFallback,
            hour: 7,
            minute: 30,
            weekdays: [1, 2, 3, 4, 5, 6, 7],
            snoozeDurationMinutes: 5,
            timezoneId: "Asia/Kolkata",
            notificationEnabled: true,
            nextTriggerUtcMillis: 1767231000000
        )
        store.saveRecord(record)

        XCTAssertEqual(store.getOrCreateUUID(for: "habit-a"), firstUUID)
        XCTAssertEqual(store.getRecord(for: "habit-a")?.deliveryMode, .notificationFallback)

        store.removeRecord(for: "habit-a")
        XCTAssertNil(store.getRecord(for: "habit-a"))
    }
}
