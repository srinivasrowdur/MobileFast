//
//  HistoryView.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import SwiftUI

/// View displaying the history of completed fasting sessions
struct HistoryView: View {
    @EnvironmentObject private var fastingManager: FastingManager
    @State private var showingDeleteConfirmation = false
    @State private var sessionToDelete: FastingSession?

    var body: some View {
        NavigationStack {
            Group {
                if fastingManager.sessionHistory.isEmpty {
                    emptyStateView
                } else {
                    historyListView
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !fastingManager.sessionHistory.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button(role: .destructive, action: {
                                showingDeleteConfirmation = true
                            }) {
                                Label("Clear History", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .alert("Clear History?", isPresented: $showingDeleteConfirmation) {
                Button("Clear All", role: .destructive) {
                    fastingManager.clearHistory()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all your fasting history. This action cannot be undone.")
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 70))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .cyan],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 8) {
                Text("No History Yet")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Complete your first fast to see it here")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }

    private var historyListView: some View {
        List {
            ForEach(groupedSessions.keys.sorted(by: >), id: \.self) { date in
                Section(header: Text(formatSectionDate(date))) {
                    ForEach(groupedSessions[date] ?? []) { session in
                        HistoryRowView(session: session)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    sessionToDelete = session
                                    fastingManager.deleteSession(session)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Helper Methods

    private var groupedSessions: [Date: [FastingSession]] {
        Dictionary(grouping: fastingManager.sessionHistory) { session in
            Calendar.current.startOfDay(for: session.startTime)
        }
    }

    private func formatSectionDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        if calendar.isDate(date, inSameDayAs: today) {
            return "Today"
        } else if calendar.isDate(date, inSameDayAs: yesterday) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

// MARK: - History Row View

struct HistoryRowView: View {
    let session: FastingSession

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 50, height: 50)

                Image(systemName: session.goalAchieved ? "checkmark.circle.fill" : "clock.fill")
                    .font(.title3)
                    .foregroundColor(iconColor)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(session.goal.displayName)
                    .font(.headline)

                HStack(spacing: 4) {
                    Text(formatTime(session.startTime))
                    Text("→")
                        .foregroundColor(.secondary)
                    if let endTime = session.endTime {
                        Text(formatTime(endTime))
                    }
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }

            Spacer()

            // Duration
            VStack(alignment: .trailing, spacing: 4) {
                Text(session.formattedDuration)
                    .font(.headline)
                    .monospacedDigit()

                if session.goalAchieved {
                    Text("Goal Met")
                        .font(.caption)
                        .foregroundColor(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(session.goal.displayName), duration \(session.formattedDuration)")
        .accessibilityHint(session.goalAchieved ? "Goal achieved" : "Goal not met")
    }

    private var iconColor: Color {
        session.goalAchieved ? .green : .blue
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Statistics View

struct StatisticsView: View {
    @EnvironmentObject private var fastingManager: FastingManager

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if !fastingManager.sessionHistory.isEmpty {
                        // Overview Cards
                        overviewSection

                        // Streak Section
                        streakSection

                        // Records Section
                        recordsSection

                        // Weekly Chart (placeholder)
                        weeklyChartSection
                    } else {
                        emptyStateView
                    }
                }
                .padding()
            }
            .navigationTitle("Statistics")
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 70))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.orange, .red],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(.top, 60)

            VStack(spacing: 8) {
                Text("No Statistics Yet")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Complete fasts to see your statistics")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overview")
                .font(.title2)
                .fontWeight(.bold)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatsCardView(
                    title: "Total Fasts",
                    value: "\(fastingManager.sessionHistory.count)",
                    icon: "list.bullet",
                    color: .blue
                )

                StatsCardView(
                    title: "Total Hours",
                    value: String(format: "%.1f", fastingManager.totalFastingHours),
                    icon: "clock.fill",
                    color: .purple
                )

                StatsCardView(
                    title: "Avg Duration",
                    value: String(format: "%.1fh", fastingManager.averageFastingHours),
                    icon: "chart.line.uptrend.xyaxis",
                    color: .green
                )

                StatsCardView(
                    title: "Success Rate",
                    value: "\(successRate)%",
                    icon: "checkmark.circle.fill",
                    color: .orange
                )
            }
        }
    }

    private var streakSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current Streak")
                .font(.title2)
                .fontWeight(.bold)

            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.orange, .red],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(fastingManager.currentStreak) days")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Keep it going!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(16)
        }
    }

    private var recordsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Records")
                .font(.title2)
                .fontWeight(.bold)

            if let longestFast = fastingManager.longestFast {
                VStack(spacing: 12) {
                    RecordCard(
                        title: "Longest Fast",
                        value: longestFast.formattedDuration,
                        date: formatDate(longestFast.startTime),
                        icon: "trophy.fill",
                        color: .yellow
                    )
                }
            }
        }
    }

    private var weeklyChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.title2)
                .fontWeight(.bold)

            WeeklyChartView(sessions: fastingManager.sessionHistory)
        }
    }

    // MARK: - Computed Properties

    private var successRate: Int {
        let completed = fastingManager.sessionHistory.filter { $0.goalAchieved }.count
        guard !fastingManager.sessionHistory.isEmpty else { return 0 }
        return Int((Double(completed) / Double(fastingManager.sessionHistory.count)) * 100)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// MARK: - Stats Card View

struct StatsCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)

                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(16)
    }
}

// MARK: - Record Card

struct RecordCard: View {
    let title: String
    let value: String
    let date: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(color.opacity(0.15))
                .cornerRadius(12)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)

                Text(date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(16)
    }
}

// MARK: - Weekly Chart View

struct WeeklyChartView: View {
    let sessions: [FastingSession]

    var body: some View {
        let weekData = getWeekData()

        VStack(spacing: 12) {
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(weekData, id: \.day) { data in
                    VStack(spacing: 8) {
                        // Bar
                        ZStack(alignment: .bottom) {
                            Capsule()
                                .fill(Color.secondary.opacity(0.1))
                                .frame(height: 120)

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                )
                                .frame(height: max(data.height, 10))
                        }
                        .frame(maxWidth: .infinity)

                        // Label
                        Text(data.label)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(height: 150)
            .padding()
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(16)
        }
    }

    private func getWeekData() -> [(day: Date, hours: Double, height: CGFloat, label: String)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var data: [(day: Date, hours: Double, height: CGFloat, label: String)] = []

        for i in (0..<7).reversed() {
            if let day = calendar.date(byAdding: .day, value: -i, to: today) {
                let daySessions = sessions.filter {
                    calendar.isDate($0.startTime, inSameDayAs: day)
                }
                let hours = daySessions.reduce(0.0) { $0 + $1.durationInHours }
                let maxHeight: CGFloat = 120
                let height = min(CGFloat(hours / 24.0) * maxHeight, maxHeight)

                let formatter = DateFormatter()
                formatter.dateFormat = "EEE"
                let label = formatter.string(from: day)

                data.append((day, hours, height, label))
            }
        }

        return data
    }
}

// MARK: - Preview

#Preview("History") {
    HistoryView()
        .environmentObject(FastingManager())
}

#Preview("Statistics") {
    StatisticsView()
        .environmentObject(FastingManager())
}
