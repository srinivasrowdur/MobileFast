//
//  FastingProgressWidget.swift
//  MobileFastWidget
//
//  Created by MobileFast on 2025-10-24.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Provider

struct FastingProgressProvider: TimelineProvider {
    func placeholder(in context: Context) -> FastingProgressEntry {
        FastingProgressEntry(date: Date(), session: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (FastingProgressEntry) -> Void) {
        let entry = FastingProgressEntry(date: Date(), session: loadCurrentSession())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FastingProgressEntry>) -> Void) {
        let currentDate = Date()
        let session = loadCurrentSession()

        // Create entry for now
        let entry = FastingProgressEntry(date: currentDate, session: session)

        // Update timeline every 5 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 5, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }

    private func loadCurrentSession() -> FastingSession? {
        guard let data = UserDefaults.standard.data(forKey: "currentFastingSession"),
              let session = try? JSONDecoder().decode(FastingSession.self, from: data) else {
            return nil
        }
        return session
    }
}

// MARK: - Widget Entry

struct FastingProgressEntry: TimelineEntry {
    let date: Date
    let session: FastingSession?
}

// MARK: - Widget Entry View

struct FastingProgressWidgetEntryView: View {
    @Environment(\.widgetFamily) var widgetFamily
    var entry: FastingProgressProvider.Entry

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        case .accessoryCircular:
            CircularWidgetView(entry: entry)
        case .accessoryRectangular:
            RectangularWidgetView(entry: entry)
        case .accessoryInline:
            InlineWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget View

struct SmallWidgetView: View {
    let entry: FastingProgressEntry

    var body: some View {
        if let session = entry.session {
            ZStack {
                ContainerRelativeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 8) {
                    // Progress Ring
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.2), lineWidth: 6)
                            .frame(width: 70, height: 70)

                        Circle()
                            .trim(from: 0, to: session.progress)
                            .stroke(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 6, lineCap: .round)
                            )
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(-90))

                        Text("\(Int(session.progress * 100))%")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                    }

                    VStack(spacing: 2) {
                        Text(session.formattedDuration)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .monospacedDigit()

                        Text(session.goal.displayName)
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
        } else {
            ZStack {
                ContainerRelativeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 8) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)

                    Text("No Active Fast")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
    }
}

// MARK: - Medium Widget View

struct MediumWidgetView: View {
    let entry: FastingProgressEntry

    var body: some View {
        if let session = entry.session {
            ZStack {
                ContainerRelativeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                HStack(spacing: 20) {
                    // Progress Ring
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.2), lineWidth: 8)
                            .frame(width: 100, height: 100)

                        Circle()
                            .trim(from: 0, to: session.progress)
                            .stroke(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 8, lineCap: .round)
                            )
                            .frame(width: 100, height: 100)
                            .rotationEffect(.degrees(-90))

                        Text("\(Int(session.progress * 100))%")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                    }

                    // Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text(session.goal.displayName)
                            .font(.headline)

                        VStack(alignment: .leading, spacing: 4) {
                            Label(session.formattedDuration, systemImage: "clock.fill")
                                .font(.subheadline)
                                .monospacedDigit()

                            if !session.goalAchieved {
                                Label(session.formattedRemainingTime + " left", systemImage: "hourglass")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } else {
                                Label("Goal Achieved!", systemImage: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }

                    Spacer()
                }
                .padding()
            }
        } else {
            ZStack {
                ContainerRelativeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                HStack(spacing: 16) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("No Active Fast")
                            .font(.headline)
                            .foregroundColor(.primary)

                        Text("Start a fast in the app")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }
                .padding()
            }
        }
    }
}

// MARK: - Large Widget View

struct LargeWidgetView: View {
    let entry: FastingProgressEntry

    var body: some View {
        if let session = entry.session {
            ZStack {
                ContainerRelativeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 24) {
                    // Header
                    Text(session.goal.displayName)
                        .font(.title2)
                        .fontWeight(.bold)

                    // Progress Ring
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.2), lineWidth: 12)
                            .frame(width: 150, height: 150)

                        Circle()
                            .trim(from: 0, to: session.progress)
                            .stroke(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 12, lineCap: .round)
                            )
                            .frame(width: 150, height: 150)
                            .rotationEffect(.degrees(-90))

                        VStack(spacing: 4) {
                            Text("\(Int(session.progress * 100))%")
                                .font(.system(size: 32, weight: .bold, design: .rounded))

                            Text("Complete")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    // Stats
                    VStack(spacing: 12) {
                        HStack {
                            Label("Elapsed", systemImage: "clock.fill")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(session.formattedDuration)
                                .font(.headline)
                                .monospacedDigit()
                        }

                        if !session.goalAchieved {
                            HStack {
                                Label("Remaining", systemImage: "hourglass")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(session.formattedRemainingTime)
                                    .font(.headline)
                                    .monospacedDigit()
                            }
                        } else {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Goal Achieved!")
                                    .font(.headline)
                                    .foregroundColor(.green)
                                Spacer()
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding()
            }
        } else {
            ZStack {
                ContainerRelativeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 20) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.secondary)

                    VStack(spacing: 8) {
                        Text("No Active Fast")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Open MobileFast to start a new fasting session")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
            }
        }
    }
}

// MARK: - Circular Widget View (Lock Screen)

struct CircularWidgetView: View {
    let entry: FastingProgressEntry

    var body: some View {
        if let session = entry.session {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 3)

                Circle()
                    .trim(from: 0, to: session.progress)
                    .stroke(Color.cyan, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                Text("\(Int(session.progress * 100))%")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
        } else {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 20))
        }
    }
}

// MARK: - Rectangular Widget View (Lock Screen)

struct RectangularWidgetView: View {
    let entry: FastingProgressEntry

    var body: some View {
        if let session = entry.session {
            HStack(spacing: 8) {
                Image(systemName: "timer")
                    .font(.caption)

                VStack(alignment: .leading, spacing: 2) {
                    Text(session.formattedDuration)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .monospacedDigit()

                    Text("\(Int(session.progress * 100))% • \(session.goal.displayName)")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }
        } else {
            HStack(spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .font(.caption)

                Text("No active fast")
                    .font(.caption)
            }
        }
    }
}

// MARK: - Inline Widget View (Lock Screen)

struct InlineWidgetView: View {
    let entry: FastingProgressEntry

    var body: some View {
        if let session = entry.session {
            Text("\(session.formattedDuration) • \(Int(session.progress * 100))%")
                .monospacedDigit()
        } else {
            Text("No active fast")
        }
    }
}

// MARK: - Widget Configuration

struct FastingProgressWidget: Widget {
    let kind: String = "FastingProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FastingProgressProvider()) { entry in
            FastingProgressWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Fasting Progress")
        .description("Track your current fasting session progress.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

// MARK: - Widget Bundle

@main
struct MobileFastWidgetBundle: WidgetBundle {
    var body: some Widget {
        FastingProgressWidget()
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    FastingProgressWidget()
} timeline: {
    FastingProgressEntry(
        date: Date(),
        session: FastingSession(startTime: Date().addingTimeInterval(-3600 * 8), goal: .sixteenEight)
    )
    FastingProgressEntry(date: Date(), session: nil)
}

#Preview(as: .systemMedium) {
    FastingProgressWidget()
} timeline: {
    FastingProgressEntry(
        date: Date(),
        session: FastingSession(startTime: Date().addingTimeInterval(-3600 * 12), goal: .sixteenEight)
    )
}

#Preview(as: .accessoryCircular) {
    FastingProgressWidget()
} timeline: {
    FastingProgressEntry(
        date: Date(),
        session: FastingSession(startTime: Date().addingTimeInterval(-3600 * 10), goal: .sixteenEight)
    )
}
