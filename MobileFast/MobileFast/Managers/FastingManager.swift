//
//  FastingManager.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import Foundation
import SwiftUI
import Combine
import WidgetKit

/// Manages fasting sessions, persistence, and business logic
@MainActor
class FastingManager: ObservableObject {
    @Published private(set) var currentSession: FastingSession?
    @Published private(set) var sessionHistory: [FastingSession] = []
    @Published var selectedGoal: FastingGoal = .sixteenEight

    private let userDefaultsKey = "fastingSessions"
    private let currentSessionKey = "currentFastingSession"
    private let selectedGoalKey = "selectedFastingGoal"

    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()

    // HealthKit manager (optional integration)
    private let healthKitManager: HealthKitManager?

    init(healthKitManager: HealthKitManager? = nil) {
        self.healthKitManager = healthKitManager
        loadSessions()
        loadCurrentSession()
        loadSelectedGoal()
        startTimer()
    }

    // MARK: - Session Management

    /// Starts a new fasting session
    func startFasting(goal: FastingGoal? = nil) {
        // End any existing session first
        if currentSession != nil {
            endFasting()
        }

        let goal = goal ?? selectedGoal
        let session = FastingSession(startTime: Date(), goal: goal)
        currentSession = session

        saveCurrentSession()
        notifyWidgets()
        provideHapticFeedback(.success)

        // Optional: Log to HealthKit
        healthKitManager?.logFastingStart(session: session)
    }

    /// Ends the current fasting session
    func endFasting() {
        guard var session = currentSession else { return }

        session.endTime = Date()
        currentSession = nil

        // Add to history
        sessionHistory.insert(session, at: 0)
        saveSessions()
        clearCurrentSession()
        notifyWidgets()
        provideHapticFeedback(.success)

        // Optional: Log to HealthKit
        healthKitManager?.logFastingEnd(session: session)
    }

    /// Cancels the current fasting session without saving to history
    func cancelFasting() {
        guard currentSession != nil else { return }

        currentSession = nil
        clearCurrentSession()
        notifyWidgets()
        provideHapticFeedback(.warning)
    }

    // MARK: - Statistics

    /// Calculate total fasting hours
    var totalFastingHours: Double {
        sessionHistory.reduce(0) { $0 + $1.durationInHours }
    }

    /// Calculate average fasting duration
    var averageFastingHours: Double {
        guard !sessionHistory.isEmpty else { return 0 }
        return totalFastingHours / Double(sessionHistory.count)
    }

    /// Calculate longest fast
    var longestFast: FastingSession? {
        sessionHistory.max { $0.duration < $1.duration }
    }

    /// Get current streak (consecutive days with at least one fast)
    var currentStreak: Int {
        guard !sessionHistory.isEmpty else { return 0 }

        var streak = 0
        var currentDate = Calendar.current.startOfDay(for: Date())

        for session in sessionHistory.sorted(by: { $0.startTime > $1.startTime }) {
            let sessionDate = Calendar.current.startOfDay(for: session.startTime)

            if sessionDate == currentDate {
                if streak == 0 { streak = 1 }
                continue
            }

            let daysBetween = Calendar.current.dateComponents([.day], from: sessionDate, to: currentDate).day ?? 0

            if daysBetween == 1 {
                streak += 1
                currentDate = sessionDate
            } else {
                break
            }
        }

        return streak
    }

    /// Get sessions for a specific date
    func sessions(for date: Date) -> [FastingSession] {
        let calendar = Calendar.current
        return sessionHistory.filter {
            calendar.isDate($0.startTime, inSameDayAs: date)
        }
    }

    // MARK: - Persistence

    private func loadSessions() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let sessions = try? JSONDecoder().decode([FastingSession].self, from: data) else {
            sessionHistory = []
            return
        }
        sessionHistory = sessions.sorted { $0.startTime > $1.startTime }
    }

    private func saveSessions() {
        guard let data = try? JSONEncoder().encode(sessionHistory) else { return }
        UserDefaults.standard.set(data, forKey: userDefaultsKey)
    }

    private func loadCurrentSession() {
        guard let data = UserDefaults.standard.data(forKey: currentSessionKey),
              let session = try? JSONDecoder().decode(FastingSession.self, from: data) else {
            currentSession = nil
            return
        }
        currentSession = session
    }

    private func saveCurrentSession() {
        guard let session = currentSession,
              let data = try? JSONEncoder().encode(session) else { return }
        UserDefaults.standard.set(data, forKey: currentSessionKey)
    }

    private func clearCurrentSession() {
        UserDefaults.standard.removeObject(forKey: currentSessionKey)
    }

    private func loadSelectedGoal() {
        if let data = UserDefaults.standard.data(forKey: selectedGoalKey),
           let goal = try? JSONDecoder().decode(FastingGoal.self, from: data) {
            selectedGoal = goal
        }
    }

    func saveSelectedGoal() {
        guard let data = try? JSONEncoder().encode(selectedGoal) else { return }
        UserDefaults.standard.set(data, forKey: selectedGoalKey)
    }

    // MARK: - Timer

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.objectWillChange.send()

                // Update widget periodically (every minute)
                if let session = self?.currentSession,
                   Int(session.duration).isMultiple(of: 60) {
                    self?.notifyWidgets()
                }
            }
        }
    }

    // MARK: - Widget Integration

    private func notifyWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Haptic Feedback

    private func provideHapticFeedback(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }

    // MARK: - Cleanup

    deinit {
        timer?.invalidate()
    }

    // MARK: - History Management

    /// Delete a specific session from history
    func deleteSession(_ session: FastingSession) {
        sessionHistory.removeAll { $0.id == session.id }
        saveSessions()
        notifyWidgets()
    }

    /// Clear all history
    func clearHistory() {
        sessionHistory.removeAll()
        saveSessions()
        notifyWidgets()
    }
}
