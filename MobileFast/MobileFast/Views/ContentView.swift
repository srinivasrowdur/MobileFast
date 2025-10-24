//
//  ContentView.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import SwiftUI

/// Main view of the MobileFast app with tab navigation
struct ContentView: View {
    @StateObject private var fastingManager = FastingManager()
    @StateObject private var healthKitManager = HealthKitManager()

    var body: some View {
        TabView {
            FastingView()
                .tabItem {
                    Label("Fast", systemImage: "timer")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }

            StatisticsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .environmentObject(fastingManager)
        .environmentObject(healthKitManager)
    }
}

// MARK: - Fasting View

struct FastingView: View {
    @EnvironmentObject private var fastingManager: FastingManager
    @State private var showingGoalPicker = false
    @State private var showingCancelAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    headerSection

                    // Progress Ring
                    if let session = fastingManager.currentSession {
                        progressSection(session: session)
                    } else {
                        emptyStateSection
                    }

                    // Action Buttons
                    actionButtonsSection

                    // Quick Stats
                    if fastingManager.currentSession == nil {
                        quickStatsSection
                    }
                }
                .padding()
            }
            .navigationTitle("MobileFast")
            .sheet(isPresented: $showingGoalPicker) {
                GoalPickerView()
            }
            .alert("Cancel Fasting?", isPresented: $showingCancelAlert) {
                Button("Cancel Fast", role: .destructive) {
                    fastingManager.cancelFasting()
                }
                Button("Keep Fasting", role: .cancel) {}
            } message: {
                Text("Your current fasting session will be discarded and not saved to history.")
            }
        }
    }

    // MARK: - View Sections

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.circle.fill")
                .font(.system(size: 50))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.pink, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolEffect(.pulse, options: .repeating)

            Text("Intermittent Fasting")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
        }
        .padding(.top, 20)
    }

    private func progressSection(session: FastingSession) -> some View {
        VStack(spacing: 24) {
            ProgressRingView(progress: session.progress)

            VStack(spacing: 16) {
                // Elapsed Time
                VStack(spacing: 4) {
                    Text("Elapsed Time")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(session.formattedDuration)
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }

                // Remaining Time
                if !session.goalAchieved {
                    VStack(spacing: 4) {
                        Text("Time Remaining")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(session.formattedRemainingTime)
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(.blue)
                    }
                } else {
                    VStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.green)
                        Text("Goal Achieved!")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                    .padding(.vertical, 8)
                }

                // Goal Info
                Text(session.goal.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(20)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Fasting progress: \(session.formattedDuration) elapsed")
        .accessibilityHint(session.goalAchieved ? "Goal achieved" : "\(session.formattedRemainingTime) remaining")
    }

    private var emptyStateSection: some View {
        VStack(spacing: 20) {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(.top, 40)

            VStack(spacing: 8) {
                Text("Ready to Start?")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Begin your fasting journey")
                    .font(.body)
                    .foregroundColor(.secondary)
            }

            // Goal Selection
            Button(action: { showingGoalPicker = true }) {
                HStack {
                    Text("Goal: \(fastingManager.selectedGoal.displayName)")
                        .fontWeight(.medium)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                }
                .foregroundColor(.blue)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
            .accessibilityLabel("Change fasting goal")
            .accessibilityValue(fastingManager.selectedGoal.displayName)
        }
        .padding(.vertical, 40)
    }

    private var actionButtonsSection: some View {
        VStack(spacing: 16) {
            if let session = fastingManager.currentSession {
                // End Fasting Button
                Button(action: {
                    fastingManager.endFasting()
                }) {
                    HStack {
                        Image(systemName: "stop.circle.fill")
                            .font(.title3)
                        Text("End Fasting")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        session.goalAchieved ?
                        LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .leading, endPoint: .trailing) :
                        LinearGradient(colors: [.red, .red.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .shadow(color: session.goalAchieved ? .green.opacity(0.3) : .red.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .accessibilityLabel("End fasting session")

                // Cancel Button
                Button(action: {
                    showingCancelAlert = true
                }) {
                    Text("Cancel Fast")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .accessibilityLabel("Cancel current fast without saving")
            } else {
                // Start Fasting Button
                Button(action: {
                    fastingManager.startFasting()
                }) {
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .font(.title3)
                        Text("Start Fasting")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .accessibilityLabel("Start fasting session")
                .accessibilityHint("Begins a new \(fastingManager.selectedGoal.displayName) fasting session")
            }
        }
        .padding(.horizontal)
    }

    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Stats")
                .font(.headline)
                .foregroundColor(.secondary)

            HStack(spacing: 16) {
                StatCard(
                    title: "Total Fasts",
                    value: "\(fastingManager.sessionHistory.count)",
                    icon: "list.bullet.circle.fill",
                    color: .blue
                )

                StatCard(
                    title: "Current Streak",
                    value: "\(fastingManager.currentStreak) days",
                    icon: "flame.fill",
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

// MARK: - Goal Picker View

struct GoalPickerView: View {
    @EnvironmentObject private var fastingManager: FastingManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(FastingGoal.allCases) { goal in
                    Button(action: {
                        fastingManager.selectedGoal = goal
                        fastingManager.saveSelectedGoal()
                        dismiss()
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(goal.displayName)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text(goal.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if fastingManager.selectedGoal.id == goal.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(12)
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @EnvironmentObject private var healthKitManager: HealthKitManager
    @State private var showingHealthKitError = false
    @State private var healthKitErrorMessage = ""

    var body: some View {
        NavigationStack {
            List {
                Section("HealthKit Integration") {
                    if HealthKitManager.isHealthKitAvailable {
                        HStack {
                            Text("Status")
                            Spacer()
                            Text(healthKitManager.isAuthorized ? "Connected" : "Not Connected")
                                .foregroundColor(healthKitManager.isAuthorized ? .green : .secondary)
                        }

                        if !healthKitManager.isAuthorized {
                            Button("Connect HealthKit") {
                                Task {
                                    do {
                                        try await healthKitManager.requestAuthorization()
                                    } catch {
                                        healthKitErrorMessage = error.localizedDescription
                                        showingHealthKitError = true
                                    }
                                }
                            }
                        }
                    } else {
                        Text("HealthKit is not available on this device")
                            .foregroundColor(.secondary)
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Link(destination: URL(string: "https://developer.apple.com")!) {
                        HStack {
                            Text("Support")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("HealthKit Error", isPresented: $showingHealthKitError) {
                Button("OK") {}
            } message: {
                Text(healthKitErrorMessage)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
