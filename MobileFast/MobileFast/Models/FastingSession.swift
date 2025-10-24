//
//  FastingSession.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import Foundation

/// Represents a fasting session with start time, optional end time, and calculated metrics
struct FastingSession: Identifiable, Codable, Equatable {
    let id: UUID
    let startTime: Date
    var endTime: Date?
    var goal: FastingGoal

    init(id: UUID = UUID(), startTime: Date = Date(), endTime: Date? = nil, goal: FastingGoal = .sixteenEight) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.goal = goal
    }

    /// Returns whether the fasting session is currently active
    var isActive: Bool {
        endTime == nil
    }

    /// Calculates the total duration of the fasting session
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }

    /// Returns duration in hours
    var durationInHours: Double {
        duration / 3600
    }

    /// Progress as a percentage (0.0 to 1.0) towards the goal
    var progress: Double {
        let targetSeconds = goal.hours * 3600
        let progress = duration / targetSeconds
        return min(progress, 1.0)
    }

    /// Remaining time until goal is reached
    var remainingTime: TimeInterval {
        let targetSeconds = goal.hours * 3600
        let remaining = targetSeconds - duration
        return max(remaining, 0)
    }

    /// Returns true if the goal has been achieved
    var goalAchieved: Bool {
        durationInHours >= goal.hours
    }

    /// Formatted duration string (e.g., "12h 30m")
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        return String(format: "%dh %02dm", hours, minutes)
    }

    /// Formatted remaining time string
    var formattedRemainingTime: String {
        let hours = Int(remainingTime) / 3600
        let minutes = (Int(remainingTime) % 3600) / 60

        if hours > 0 {
            return String(format: "%dh %02dm", hours, minutes)
        } else {
            return String(format: "%dm", minutes)
        }
    }
}

/// Predefined fasting goals
enum FastingGoal: Codable, CaseIterable, Identifiable {
    case twelve
    case sixteenEight
    case eighteen
    case twentyFour
    case custom(hours: Double)

    var id: String {
        switch self {
        case .twelve: return "12"
        case .sixteenEight: return "16"
        case .eighteen: return "18"
        case .twentyFour: return "24"
        case .custom(let hours): return "custom_\(hours)"
        }
    }

    var hours: Double {
        switch self {
        case .twelve: return 12
        case .sixteenEight: return 16
        case .eighteen: return 18
        case .twentyFour: return 24
        case .custom(let hours): return hours
        }
    }

    var displayName: String {
        switch self {
        case .twelve: return "12 Hour Fast"
        case .sixteenEight: return "16:8 Fast"
        case .eighteen: return "18 Hour Fast"
        case .twentyFour: return "24 Hour Fast"
        case .custom(let hours): return "\(Int(hours)) Hour Fast"
        }
    }

    var description: String {
        switch self {
        case .twelve: return "12 hours fasting"
        case .sixteenEight: return "16 hours fasting, 8 hours eating"
        case .eighteen: return "18 hours fasting"
        case .twentyFour: return "24 hours fasting"
        case .custom(let hours): return "\(Int(hours)) hours fasting"
        }
    }

    // Custom CaseIterable implementation
    static var allCases: [FastingGoal] {
        [.twelve, .sixteenEight, .eighteen, .twentyFour]
    }
}
