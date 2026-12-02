import Foundation

#if canImport(AlarmKit)
import AlarmKit

/// Shared metadata payload attached to AlarmKit Live Activities and Lock Screen
/// countdown presentations across the main `Runner` app and `HabitOnAlarmWidget`.
@available(iOS 26.0, *)
public nonisolated struct HabitAlarmMetadata: AlarmMetadata, Codable, Hashable, Sendable {
    public let habitId: String
    public let habitName: String
    public let habitDescription: String?
    public let snoozeMinutes: Int

    public init(
        habitId: String,
        habitName: String,
        habitDescription: String?,
        snoozeMinutes: Int
    ) {
        self.habitId = habitId
        self.habitName = habitName
        self.habitDescription = habitDescription
        self.snoozeMinutes = snoozeMinutes
    }
}
#endif
