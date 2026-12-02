package com.habiton.app.alarms

import org.json.JSONArray
import org.json.JSONObject
import java.nio.charset.StandardCharsets
import java.security.MessageDigest
import java.time.Instant
import java.time.LocalTime
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.ZonedDateTime

/**
 * Native alarm configuration mirrored from Flutter over `com.habiton/alarms`.
 */
data class AlarmSpec(
    val habitId: String,
    val habitName: String,
    val description: String?,
    val hour: Int,
    val minute: Int,
    val repeatType: String,
    val weekdays: List<Int>,
    val snoozeDurationMinutes: Int,
    val timezoneId: String,
    val notificationEnabled: Boolean,
) {
    fun toJsonString(): String {
        val json = JSONObject()
        json.put("habitId", habitId)
        json.put("habitName", habitName)
        json.put("description", description ?: JSONObject.NULL)
        json.put("hour", hour)
        json.put("minute", minute)
        json.put("repeatType", repeatType)
        json.put("weekdays", JSONArray(weekdays))
        json.put("snoozeDurationMinutes", snoozeDurationMinutes)
        json.put("timezoneId", timezoneId)
        json.put("notificationEnabled", notificationEnabled)
        return json.toString()
    }

    companion object {
        fun fromMap(map: Map<*, *>): AlarmSpec? {
            val habitId = (map["habitId"] as? String)?.trim().orEmpty()
            if (habitId.isEmpty()) return null

            val rawWeekdays = map["weekdays"] as? List<*> ?: emptyList<Any>()
            val weekdays = rawWeekdays
                .mapNotNull { (it as? Number)?.toInt() }
                .filter { it in 1..7 }
                .distinct()
                .sorted()
                .ifEmpty { listOf(1, 2, 3, 4, 5, 6, 7) }

            val hour = ((map["hour"] as? Number)?.toInt() ?: 0).coerceIn(0, 23)
            val minute = ((map["minute"] as? Number)?.toInt() ?: 0).coerceIn(0, 59)
            val snooze = ((map["snoozeDurationMinutes"] as? Number)?.toInt() ?: 5).let {
                if (it == 10) 10 else 5
            }

            return AlarmSpec(
                habitId = habitId,
                habitName = (map["habitName"] as? String)?.ifBlank { "HabitON Alarm" }
                    ?: "HabitON Alarm",
                description = map["description"] as? String,
                hour = hour,
                minute = minute,
                repeatType = (map["repeatType"] as? String) ?: "daily",
                weekdays = weekdays,
                snoozeDurationMinutes = snooze,
                timezoneId = (map["timezoneId"] as? String)?.ifBlank { "UTC" } ?: "UTC",
                notificationEnabled = (map["notificationEnabled"] as? Boolean) ?: true,
            )
        }

        fun fromJsonString(raw: String): AlarmSpec? {
            return try {
                val json = JSONObject(raw)
                val habitId = json.optString("habitId", "").trim()
                if (habitId.isEmpty()) return null

                val array = json.optJSONArray("weekdays") ?: JSONArray()
                val weekdays = buildList {
                    for (i in 0 until array.length()) {
                        val day = array.optInt(i, -1)
                        if (day in 1..7) add(day)
                    }
                }.distinct().sorted().ifEmpty { listOf(1, 2, 3, 4, 5, 6, 7) }

                val rawDescription = if (json.isNull("description")) {
                    null
                } else {
                    json.optString("description")
                }

                AlarmSpec(
                    habitId = habitId,
                    habitName = json.optString("habitName", "HabitON Alarm"),
                    description = rawDescription,
                    hour = json.optInt("hour", 0).coerceIn(0, 23),
                    minute = json.optInt("minute", 0).coerceIn(0, 59),
                    repeatType = json.optString("repeatType", "daily"),
                    weekdays = weekdays,
                    snoozeDurationMinutes = if (json.optInt("snoozeDurationMinutes", 5) == 10) 10 else 5,
                    timezoneId = json.optString("timezoneId", "UTC").ifBlank { "UTC" },
                    notificationEnabled = json.optBoolean("notificationEnabled", true),
                )
            } catch (_: Exception) {
                null
            }
        }
    }
}

/**
 * Deterministic collision-free integer ID mapper for Android PendingIntents
 * and Notifications keyed by stable habit UUIDs.
 */
object AlarmIdMapper {
    private const val PRIMARY_OFFSET = 10_000
    private const val SNOOZE_OFFSET = 1_000_000_000
    private const val MASK_29_BIT = 0x1FFFFFFF

    fun primaryRequestCode(habitId: String): Int {
        return (stableHash29(habitId) and MASK_29_BIT) + PRIMARY_OFFSET
    }

    fun snoozeRequestCode(habitId: String): Int {
        return (stableHash29("snooze:$habitId") and MASK_29_BIT) + SNOOZE_OFFSET
    }

    fun notificationId(habitId: String): Int {
        return (stableHash29("notif:$habitId") and MASK_29_BIT) + PRIMARY_OFFSET
    }

    private fun stableHash29(input: String): Int {
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(input.toByteArray(StandardCharsets.UTF_8))
        return ((digest[0].toInt() and 0xFF) shl 24) or
            ((digest[1].toInt() and 0xFF) shl 16) or
            ((digest[2].toInt() and 0xFF) shl 8) or
            (digest[3].toInt() and 0xFF)
    }
}

/**
 * Pure JVM timezone-aware next-trigger calculator for repeating habit alarms.
 */
object NextTriggerCalculator {
    fun resolveZoneId(timezoneId: String?): ZoneId {
        if (!timezoneId.isNullOrBlank()) {
            try {
                return ZoneId.of(timezoneId.trim())
            } catch (_: Exception) {
                // Fall back to system default below.
            }
        }
        return try {
            ZoneId.systemDefault()
        } catch (_: Exception) {
            ZoneOffset.UTC
        }
    }

    fun computeNextTriggerUtcMillis(
        nowUtcMillis: Long,
        timezoneId: String?,
        hour: Int,
        minute: Int,
        weekdays: List<Int>,
    ): Long? {
        if (weekdays.isEmpty() || hour !in 0..23 || minute !in 0..59) {
            return null
        }
        val zone = resolveZoneId(timezoneId)
        val nowInstant = Instant.ofEpochMilli(nowUtcMillis)
        val zonedNow = ZonedDateTime.ofInstant(nowInstant, zone)
        val baseDate = zonedNow.toLocalDate()
        val targetTime = LocalTime.of(hour, minute)
        val daySet = weekdays.toSet()

        for (offset in 0L..14L) {
            val candidateDate = baseDate.plusDays(offset)
            val isoWeekday = candidateDate.dayOfWeek.value // 1=Mon .. 7=Sun
            if (!daySet.contains(isoWeekday)) continue

            val candidateZoned = ZonedDateTime.of(candidateDate, targetTime, zone)
            val candidateMillis = candidateZoned.toInstant().toEpochMilli()
            if (candidateMillis > nowUtcMillis) {
                return candidateMillis
            }
        }
        return null
    }

    /**
     * Identifies fallback habits scheduled within [windowMillis] around [nowUtcMillis]
     * so Doze throttling on `setAndAllowWhileIdle` does not drop simultaneous habits.
     */
    fun findCoDueFallbackHabitIds(
        nowUtcMillis: Long,
        primaryHabitId: String,
        candidates: List<Triple<String, String, Long?>>,
        windowMillis: Long = 90_000L,
    ): List<String> {
        return candidates
            .asSequence()
            .filter { (habitId, mode, triggerMillis) ->
                habitId != primaryHabitId &&
                    mode == "notificationFallback" &&
                    triggerMillis != null &&
                    kotlin.math.abs(triggerMillis - nowUtcMillis) <= windowMillis
            }
            .map { it.first }
            .toList()
    }
}
