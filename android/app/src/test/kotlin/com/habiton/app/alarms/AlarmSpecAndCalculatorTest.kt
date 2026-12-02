package com.habiton.app.alarms

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant
import java.time.ZonedDateTime
import java.time.ZoneId

class AlarmSpecAndCalculatorTest {
    @Test
    fun alarmSpec_roundTripsThroughJsonCleanly() {
        val spec = AlarmSpec(
            habitId = "habit-uuid-42",
            habitName = "Morning Meditation",
            description = "15m breath focus",
            hour = 6,
            minute = 45,
            repeatType = "custom_weekdays",
            weekdays = listOf(1, 3, 5),
            snoozeDurationMinutes = 10,
            timezoneId = "Asia/Kolkata",
            notificationEnabled = true,
        )

        val encoded = spec.toJsonString()
        val decoded = AlarmSpec.fromJsonString(encoded)
        assertNotNull(decoded)
        assertEquals(spec, decoded)
    }

    @Test
    fun idMapper_separatesPrimaryAndSnoozeCodesDeterministically() {
        val id = "habit-abc-123"
        val primaryA = AlarmIdMapper.primaryRequestCode(id)
        val primaryB = AlarmIdMapper.primaryRequestCode(id)
        val snooze = AlarmIdMapper.snoozeRequestCode(id)
        val notif = AlarmIdMapper.notificationId(id)

        assertEquals(primaryA, primaryB)
        assertNotEquals(primaryA, snooze)
        assertTrue(primaryA >= 10_000)
        assertTrue(snooze >= 1_000_000_000)
        assertTrue(notif >= 10_000)
    }

    @Test
    fun nextTriggerCalculator_schedulesSameDayWhenFuture() {
        // 2026-12-01T00:30:00Z == 06:00 Asia/Kolkata
        val nowMillis = Instant.parse("2026-12-01T00:30:00Z").toEpochMilli()
        val next = NextTriggerCalculator.computeNextTriggerUtcMillis(
            nowUtcMillis = nowMillis,
            timezoneId = "Asia/Kolkata",
            hour = 7,
            minute = 30,
            weekdays = listOf(1, 2, 3, 4, 5, 6, 7),
        )

        assertEquals(Instant.parse("2026-12-01T02:00:00Z").toEpochMilli(), next)
    }

    @Test
    fun nextTriggerCalculator_skipsUnscheduledWeekdaysAfterTimezoneShift() {
        // 2026-12-01 is Tuesday; 10:00 UTC -> next Mon/Wed/Fri 08:00 America/New_York
        val nowMillis = Instant.parse("2026-12-01T15:00:00Z").toEpochMilli()
        val next = NextTriggerCalculator.computeNextTriggerUtcMillis(
            nowUtcMillis = nowMillis,
            timezoneId = "America/New_York",
            hour = 8,
            minute = 0,
            weekdays = listOf(1, 3, 5),
        )

        assertNotNull(next)
        val zoned = ZonedDateTime.ofInstant(
            Instant.ofEpochMilli(next!!),
            ZoneId.of("America/New_York"),
        )
        assertEquals(2026, zoned.year)
        assertEquals(12, zoned.monthValue)
        assertEquals(2, zoned.dayOfMonth) // Wednesday
        assertEquals(8, zoned.hour)
        assertEquals(0, zoned.minute)
    }

    @Test
    fun nextTriggerCalculator_returnsNullForEmptyWeekdays() {
        val next = NextTriggerCalculator.computeNextTriggerUtcMillis(
            nowUtcMillis = Instant.parse("2026-12-01T00:00:00Z").toEpochMilli(),
            timezoneId = "UTC",
            hour = 7,
            minute = 0,
            weekdays = emptyList(),
        )
        assertNull(next)
    }

    @Test
    fun coDueFallbackFinder_matchesSimultaneousFallbackAlarmsWithinWindow() {
        val nowMillis = 1_767_231_000_000L
        val candidates = listOf(
            Triple("h1", "notificationFallback", nowMillis),
            Triple("h2", "notificationFallback", nowMillis + 30_000L),
            Triple("h3", "nativeAlarm", nowMillis + 10_000L),
            Triple("h4", "notificationFallback", nowMillis + 600_000L),
        )
        val coDue = NextTriggerCalculator.findCoDueFallbackHabitIds(
            nowUtcMillis = nowMillis,
            primaryHabitId = "h1",
            candidates = candidates,
        )
        assertEquals(listOf("h2"), coDue)
    }
}
