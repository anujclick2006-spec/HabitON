import SwiftUI
import WidgetKit

#if canImport(AlarmKit)
import AlarmKit

/// Live Activity & Dynamic Island Widget Extension providing `AlarmPresentation`
/// countdown displays when snoozing HabitON alarms on iOS 26+.
@available(iOS 26.0, *)
struct HabitOnAlarmLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<HabitAlarmMetadata>.self) { context in
            let habitName = context.attributes.metadata?.habitName ?? "HabitON Alarm"
            VStack(alignment: .leading, spacing: 8) {
                switch context.state.mode {
                case .countdown(let countdown):
                    HStack {
                        Label(habitName, systemImage: "alarm.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Spacer()
                        Text(countdown.fireDate, style: .timer)
                            .font(.title3.monospacedDigit().weight(.semibold))
                            .foregroundStyle(Color(red: 0.486, green: 0.227, blue: 0.929))
                    }
                    Text("Snooze countdown active")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                case .paused:
                    HStack {
                        Label(habitName, systemImage: "pause.circle.fill")
                            .font(.headline)
                        Spacer()
                        Text("Paused")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                case .alert:
                    HStack {
                        Label(habitName, systemImage: "bell.and.waves.left.and.right.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Spacer()
                        Text("Alarm")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.orange)
                    }

                @unknown default:
                    Text(habitName)
                }
            }
            .padding()
            .activityBackgroundTint(Color(red: 0.08, green: 0.09, blue: 0.14).opacity(0.9))
        } dynamicIsland: { context in
            let habitName = context.attributes.metadata?.habitName ?? "HabitON"
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(habitName)
                        .font(.headline)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if case .countdown(let countdown) = context.state.mode {
                        Text(countdown.fireDate, style: .timer)
                            .font(.headline.monospacedDigit())
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("HabitON Alarm Reminder")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } compactLeading: {
                Image(systemName: "alarm.fill")
            } compactTrailing: {
                if case .countdown(let countdown) = context.state.mode {
                    Text(countdown.fireDate, style: .timer)
                        .font(.caption2.monospacedDigit())
                } else {
                    Text("Alarm")
                        .font(.caption2)
                }
            } minimal: {
                Image(systemName: "alarm.fill")
            }
        }
    }
}
#endif

/// Main extension entry point kept compatible back to iOS 14.0 while conditionally
/// registering AlarmKit Live Activities on iOS 26+.
@main
struct HabitOnAlarmWidgetBundle: WidgetBundle {
    var body: some Widget {
        buildWidgets()
    }

    @WidgetBundleBuilder
    private func buildWidgets() -> some Widget {
        HabitOnAlarmStatusWidget()
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            HabitOnAlarmLiveActivity()
        }
        #endif
    }
}

struct HabitOnAlarmStatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "com.habiton.habitOn.alarmStatus",
            provider: StatusTimelineProvider()
        ) { _ in
            HabitOnStatusWidgetView()
        }
        .configurationDisplayName("HabitON")
        .description("HabitON alarm and daily ritual companion widget.")
        .supportedFamilies([.systemSmall])
    }
}

private struct HabitOnStatusWidgetView: View {
    var body: some View {
        if #available(iOS 17.0, *) {
            baseContent.containerBackground(
                Color(red: 0.067, green: 0.094, blue: 0.153),
                for: .widget
            )
        } else {
            baseContent.background(Color(red: 0.067, green: 0.094, blue: 0.153))
        }
    }

    private var baseContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "alarm.fill")
                    .foregroundColor(Color(red: 0.78, green: 0.953, blue: 0.42))
                Text("HabitON")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            Text("Keep daily rituals locked in.")
                .font(.caption2)
                .foregroundColor(Color(white: 0.75))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(12)
    }
}

private struct StatusEntry: TimelineEntry {
    let date = Date()
}

private struct StatusTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> StatusEntry { StatusEntry() }
    func getSnapshot(in context: Context, completion: @escaping (StatusEntry) -> Void) {
        completion(StatusEntry())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        completion(Timeline(entries: [StatusEntry()], policy: .never))
    }
}
