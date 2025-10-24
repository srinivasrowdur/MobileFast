//
//  FastingManagerTests.swift
//  MobileFastTests
//
//  Created by MobileFast on 2025-10-24.
//

import XCTest
@testable import MobileFast

@MainActor
final class FastingManagerTests: XCTestCase {
    var sut: FastingManager!

    override func setUp() async throws {
        try await super.setUp()
        sut = FastingManager()
        // Clear any existing data
        sut.clearHistory()
        if sut.currentSession != nil {
            sut.cancelFasting()
        }
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Session Management Tests

    func testStartFasting_CreatesNewSession() {
        // When
        sut.startFasting()

        // Then
        XCTAssertNotNil(sut.currentSession, "Current session should not be nil after starting")
        XCTAssertTrue(sut.currentSession?.isActive ?? false, "Session should be active")
    }

    func testEndFasting_EndsCurrentSession() {
        // Given
        sut.startFasting()
        let sessionId = sut.currentSession?.id

        // When
        sut.endFasting()

        // Then
        XCTAssertNil(sut.currentSession, "Current session should be nil after ending")
        XCTAssertEqual(sut.sessionHistory.count, 1, "History should contain one session")
        XCTAssertEqual(sut.sessionHistory.first?.id, sessionId, "History should contain the ended session")
    }

    func testCancelFasting_DoesNotSaveToHistory() {
        // Given
        sut.startFasting()

        // When
        sut.cancelFasting()

        // Then
        XCTAssertNil(sut.currentSession, "Current session should be nil after canceling")
        XCTAssertEqual(sut.sessionHistory.count, 0, "History should be empty after canceling")
    }

    func testStartFasting_WithGoal_UsesSpecifiedGoal() {
        // Given
        let goal: FastingGoal = .twentyFour

        // When
        sut.startFasting(goal: goal)

        // Then
        XCTAssertEqual(sut.currentSession?.goal, goal, "Session should use specified goal")
    }

    // MARK: - Statistics Tests

    func testTotalFastingHours_CalculatesCorrectly() {
        // Given
        let session1 = FastingSession(
            startTime: Date().addingTimeInterval(-7200), // 2 hours ago
            endTime: Date(),
            goal: .sixteenEight
        )
        let session2 = FastingSession(
            startTime: Date().addingTimeInterval(-10800), // 3 hours ago
            endTime: Date(),
            goal: .sixteenEight
        )

        // When
        sut.sessionHistory = [session1, session2]

        // Then
        let expectedHours = (session1.durationInHours + session2.durationInHours)
        XCTAssertEqual(
            sut.totalFastingHours,
            expectedHours,
            accuracy: 0.1,
            "Total fasting hours should be sum of all sessions"
        )
    }

    func testAverageFastingHours_CalculatesCorrectly() {
        // Given
        let session1 = FastingSession(
            startTime: Date().addingTimeInterval(-7200), // 2 hours
            endTime: Date(),
            goal: .sixteenEight
        )
        let session2 = FastingSession(
            startTime: Date().addingTimeInterval(-14400), // 4 hours
            endTime: Date(),
            goal: .sixteenEight
        )

        // When
        sut.sessionHistory = [session1, session2]

        // Then
        let expectedAverage = (session1.durationInHours + session2.durationInHours) / 2
        XCTAssertEqual(
            sut.averageFastingHours,
            expectedAverage,
            accuracy: 0.1,
            "Average should be total hours divided by session count"
        )
    }

    func testLongestFast_ReturnsCorrectSession() {
        // Given
        let shortSession = FastingSession(
            startTime: Date().addingTimeInterval(-7200), // 2 hours
            endTime: Date(),
            goal: .sixteenEight
        )
        let longSession = FastingSession(
            startTime: Date().addingTimeInterval(-28800), // 8 hours
            endTime: Date(),
            goal: .sixteenEight
        )

        // When
        sut.sessionHistory = [shortSession, longSession]

        // Then
        XCTAssertEqual(
            sut.longestFast?.id,
            longSession.id,
            "Longest fast should return the session with maximum duration"
        )
    }

    // MARK: - Streak Tests

    func testCurrentStreak_WithConsecutiveDays() {
        // Given
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!

        let session1 = FastingSession(startTime: today, endTime: today, goal: .sixteenEight)
        let session2 = FastingSession(startTime: yesterday, endTime: yesterday, goal: .sixteenEight)
        let session3 = FastingSession(startTime: twoDaysAgo, endTime: twoDaysAgo, goal: .sixteenEight)

        // When
        sut.sessionHistory = [session1, session2, session3]

        // Then
        XCTAssertEqual(sut.currentStreak, 3, "Streak should be 3 for consecutive days")
    }

    func testCurrentStreak_WithGap_StopsAtGap() {
        // Given
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: today)!

        let session1 = FastingSession(startTime: today, endTime: today, goal: .sixteenEight)
        let session2 = FastingSession(startTime: yesterday, endTime: yesterday, goal: .sixteenEight)
        let session3 = FastingSession(startTime: threeDaysAgo, endTime: threeDaysAgo, goal: .sixteenEight)

        // When
        sut.sessionHistory = [session1, session2, session3]

        // Then
        XCTAssertEqual(sut.currentStreak, 2, "Streak should be 2, stopping at the gap")
    }

    // MARK: - History Management Tests

    func testDeleteSession_RemovesFromHistory() {
        // Given
        let session = FastingSession(startTime: Date(), endTime: Date(), goal: .sixteenEight)
        sut.sessionHistory = [session]

        // When
        sut.deleteSession(session)

        // Then
        XCTAssertEqual(sut.sessionHistory.count, 0, "Session should be removed from history")
    }

    func testClearHistory_RemovesAllSessions() {
        // Given
        let session1 = FastingSession(startTime: Date(), endTime: Date(), goal: .sixteenEight)
        let session2 = FastingSession(startTime: Date(), endTime: Date(), goal: .twelve)
        sut.sessionHistory = [session1, session2]

        // When
        sut.clearHistory()

        // Then
        XCTAssertEqual(sut.sessionHistory.count, 0, "All sessions should be removed")
    }
}

// MARK: - FastingSession Tests

final class FastingSessionTests: XCTestCase {
    func testIsActive_WithoutEndTime_ReturnsTrue() {
        // Given
        let session = FastingSession(startTime: Date(), endTime: nil, goal: .sixteenEight)

        // Then
        XCTAssertTrue(session.isActive, "Session without end time should be active")
    }

    func testIsActive_WithEndTime_ReturnsFalse() {
        // Given
        let session = FastingSession(startTime: Date(), endTime: Date(), goal: .sixteenEight)

        // Then
        XCTAssertFalse(session.isActive, "Session with end time should not be active")
    }

    func testProgress_CalculatesCorrectly() {
        // Given
        let startTime = Date().addingTimeInterval(-3600 * 8) // 8 hours ago
        let session = FastingSession(startTime: startTime, endTime: nil, goal: .sixteenEight)

        // Then
        XCTAssertEqual(session.progress, 0.5, accuracy: 0.01, "Progress should be 50% for 8/16 hours")
    }

    func testGoalAchieved_WhenDurationExceedsGoal() {
        // Given
        let startTime = Date().addingTimeInterval(-3600 * 17) // 17 hours ago
        let session = FastingSession(startTime: startTime, endTime: nil, goal: .sixteenEight)

        // Then
        XCTAssertTrue(session.goalAchieved, "Goal should be achieved when duration exceeds target")
    }

    func testGoalAchieved_WhenDurationBelowGoal() {
        // Given
        let startTime = Date().addingTimeInterval(-3600 * 8) // 8 hours ago
        let session = FastingSession(startTime: startTime, endTime: nil, goal: .sixteenEight)

        // Then
        XCTAssertFalse(session.goalAchieved, "Goal should not be achieved when duration is below target")
    }

    func testFormattedDuration_DisplaysCorrectly() {
        // Given
        let startTime = Date().addingTimeInterval(-3600 * 12.5) // 12.5 hours ago
        let session = FastingSession(startTime: startTime, endTime: Date(), goal: .sixteenEight)

        // Then
        XCTAssertTrue(session.formattedDuration.contains("12h"), "Should display hours")
        XCTAssertTrue(session.formattedDuration.contains("30m"), "Should display minutes")
    }
}

// MARK: - FastingGoal Tests

final class FastingGoalTests: XCTestCase {
    func testGoalHours_ReturnsCorrectValues() {
        XCTAssertEqual(FastingGoal.twelve.hours, 12)
        XCTAssertEqual(FastingGoal.sixteenEight.hours, 16)
        XCTAssertEqual(FastingGoal.eighteen.hours, 18)
        XCTAssertEqual(FastingGoal.twentyFour.hours, 24)
    }

    func testCustomGoal_ReturnsCustomHours() {
        // Given
        let customHours: Double = 20
        let goal = FastingGoal.custom(hours: customHours)

        // Then
        XCTAssertEqual(goal.hours, customHours)
    }

    func testDisplayName_ReturnsCorrectFormat() {
        XCTAssertEqual(FastingGoal.twelve.displayName, "12 Hour Fast")
        XCTAssertEqual(FastingGoal.sixteenEight.displayName, "16:8 Fast")
        XCTAssertEqual(FastingGoal.eighteen.displayName, "18 Hour Fast")
        XCTAssertEqual(FastingGoal.twentyFour.displayName, "24 Hour Fast")
    }
}
