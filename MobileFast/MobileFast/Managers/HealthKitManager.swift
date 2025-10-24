//
//  HealthKitManager.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import Foundation
import HealthKit

/// Manages optional HealthKit integration for logging fasting sessions
class HealthKitManager: ObservableObject {
    private let healthStore = HKHealthStore()
    @Published private(set) var isAuthorized = false

    /// Check if HealthKit is available on this device
    static var isHealthKitAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    init() {
        checkAuthorization()
    }

    // MARK: - Authorization

    /// Request HealthKit authorization
    func requestAuthorization() async throws {
        guard Self.isHealthKitAvailable else {
            throw HealthKitError.notAvailable
        }

        // Define the data types we want to write
        let typesToWrite: Set<HKSampleType> = [
            HKObjectType.categoryType(forIdentifier: .appleStandHour)!,
            HKObjectType.quantityType(forIdentifier: .dietaryEnergyConsumed)!
        ]

        // Define the data types we want to read (if any)
        let typesToRead: Set<HKObjectType> = []

        try await healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead)

        await MainActor.run {
            self.isAuthorized = true
        }
    }

    private func checkAuthorization() {
        guard Self.isHealthKitAvailable else { return }

        // Check if we have authorization
        let categoryType = HKObjectType.categoryType(forIdentifier: .appleStandHour)!
        let status = healthStore.authorizationStatus(for: categoryType)
        isAuthorized = status == .sharingAuthorized
    }

    // MARK: - Logging Fasting Sessions

    /// Log the start of a fasting session to HealthKit
    func logFastingStart(session: FastingSession) {
        guard isAuthorized else { return }
        // Note: In a production app, you might want to create a custom HKCategoryType
        // or use dietary samples to represent fasting periods
    }

    /// Log the end of a fasting session to HealthKit
    func logFastingEnd(session: FastingSession) {
        guard isAuthorized, let endTime = session.endTime else { return }

        // Create a metadata dictionary with fasting information
        let metadata: [String: Any] = [
            HKMetadataKeyAppleDeviceName: "MobileFast",
            "FastingDuration": session.duration,
            "FastingGoal": session.goal.hours
        ]

        // In a production app, you would save this to HealthKit
        // For demonstration, we're just preparing the data

        // Example: Save a dietary energy consumed sample of 0 calories during fasting
        saveFastingPeriod(start: session.startTime, end: endTime, metadata: metadata)
    }

    private func saveFastingPeriod(start: Date, end: Date, metadata: [String: Any]) {
        guard isAuthorized else { return }

        let energyType = HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed)!
        let energyQuantity = HKQuantity(unit: .kilocalorie(), doubleValue: 0)

        let sample = HKQuantitySample(
            type: energyType,
            quantity: energyQuantity,
            start: start,
            end: end,
            metadata: metadata
        )

        healthStore.save(sample) { success, error in
            if let error = error {
                print("Error saving to HealthKit: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Errors

enum HealthKitError: Error, LocalizedError {
    case notAvailable
    case authorizationDenied
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        case .authorizationDenied:
            return "HealthKit authorization was denied"
        case .saveFailed:
            return "Failed to save data to HealthKit"
        }
    }
}
