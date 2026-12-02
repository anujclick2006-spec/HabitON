package com.habiton.app.alarms

import android.content.Context
import android.content.SharedPreferences

/**
 * Lightweight native metadata store backed by [SharedPreferences] so
 * `BootAndTimeReceiver` can restore and trigger exact/fallback alarms after
 * device reboot or timezone updates without booting the Flutter engine.
 */
class AlarmStore(context: Context) {
    private val prefs: SharedPreferences = context.applicationContext
        .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun saveSpec(
        spec: AlarmSpec,
        deliveryMode: String,
        nextTriggerUtcMillis: Long?,
    ) {
        val ids = getKnownHabitIds().toMutableSet()
        ids.add(spec.habitId)
        val editor = prefs.edit()
            .putStringSet(KEY_KNOWN_IDS, ids)
            .putString(specKey(spec.habitId), spec.toJsonString())
            .putString(modeKey(spec.habitId), deliveryMode)
        if (nextTriggerUtcMillis != null) {
            editor.putLong(triggerKey(spec.habitId), nextTriggerUtcMillis)
        } else {
            editor.remove(triggerKey(spec.habitId))
        }
        editor.apply()
    }

    fun getSpec(habitId: String): AlarmSpec? {
        val raw = prefs.getString(specKey(habitId), null) ?: return null
        return AlarmSpec.fromJsonString(raw)
    }

    fun getAllSpecs(): List<AlarmSpec> {
        return getKnownHabitIds()
            .sorted()
            .mapNotNull { getSpec(it) }
    }

    fun getDeliveryMode(habitId: String): String {
        return prefs.getString(modeKey(habitId), "disabled") ?: "disabled"
    }

    fun getNextTriggerUtcMillis(habitId: String): Long? {
        val key = triggerKey(habitId)
        return if (prefs.contains(key)) prefs.getLong(key, 0L) else null
    }

    fun setSnoozeUntil(habitId: String, triggerUtcMillis: Long?) {
        val editor = prefs.edit()
        if (triggerUtcMillis == null) {
            editor.remove(snoozeKey(habitId))
        } else {
            editor.putLong(snoozeKey(habitId), triggerUtcMillis)
        }
        editor.apply()
    }

    fun removeHabit(habitId: String) {
        val ids = getKnownHabitIds().toMutableSet()
        ids.remove(habitId)
        prefs.edit()
            .putStringSet(KEY_KNOWN_IDS, ids)
            .remove(specKey(habitId))
            .remove(modeKey(habitId))
            .remove(triggerKey(habitId))
            .remove(snoozeKey(habitId))
            .apply()
    }

    fun clearAll() {
        prefs.edit().clear().apply()
    }

    fun getKnownHabitIds(): Set<String> {
        return prefs.getStringSet(KEY_KNOWN_IDS, emptySet())?.toSet() ?: emptySet()
    }

    private fun specKey(habitId: String) = "spec_$habitId"
    private fun modeKey(habitId: String) = "mode_$habitId"
    private fun triggerKey(habitId: String) = "trigger_$habitId"
    private fun snoozeKey(habitId: String) = "snooze_$habitId"

    companion object {
        private const val PREFS_NAME = "habiton_alarm_store"
        private const val KEY_KNOWN_IDS = "known_habit_ids"
    }
}
