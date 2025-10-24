//
//  Colors.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import SwiftUI

/// Custom color palette for the MobileFast app
extension Color {
    // MARK: - Brand Colors

    static let fastingBlue = Color("FastingBlue", bundle: nil) ?? Color.blue
    static let fastingPurple = Color("FastingPurple", bundle: nil) ?? Color.purple
    static let fastingGreen = Color("FastingGreen", bundle: nil) ?? Color.green

    // MARK: - Gradient Colors

    static let progressGradientStart = Color.blue
    static let progressGradientEnd = Color.purple

    static let successGradientStart = Color.green
    static let successGradientEnd = Color.mint

    static let warningGradientStart = Color.orange
    static let warningGradientEnd = Color.red

    // MARK: - Semantic Colors

    /// Primary action color
    static let primaryAction = Color.blue

    /// Secondary action color
    static let secondaryAction = Color.purple

    /// Success state color
    static let success = Color.green

    /// Warning state color
    static let warning = Color.orange

    /// Error state color
    static let error = Color.red

    // MARK: - Background Colors

    /// Primary background color (adapts to light/dark mode)
    static let primaryBackground = Color(uiColor: .systemBackground)

    /// Secondary background color (adapts to light/dark mode)
    static let secondaryBackground = Color(uiColor: .secondarySystemBackground)

    /// Tertiary background color (adapts to light/dark mode)
    static let tertiaryBackground = Color(uiColor: .tertiarySystemBackground)

    // MARK: - Text Colors

    /// Primary text color (adapts to light/dark mode)
    static let primaryText = Color(uiColor: .label)

    /// Secondary text color (adapts to light/dark mode)
    static let secondaryText = Color(uiColor: .secondaryLabel)

    /// Tertiary text color (adapts to light/dark mode)
    static let tertiaryText = Color(uiColor: .tertiaryLabel)
}

/// Custom gradient styles
extension LinearGradient {
    /// Progress gradient (blue to purple)
    static let progressGradient = LinearGradient(
        colors: [.blue, .purple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Success gradient (green to mint)
    static let successGradient = LinearGradient(
        colors: [.green, .mint],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Warning gradient (orange to red)
    static let warningGradient = LinearGradient(
        colors: [.orange, .red],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Card background gradient
    static let cardGradient = LinearGradient(
        colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// Shadow styles for consistent elevation
extension View {
    /// Apply a soft shadow for cards and elevated components
    func softShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }

    /// Apply a medium shadow for prominent components
    func mediumShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 8)
    }

    /// Apply a heavy shadow for modals and popups
    func heavyShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
    }
}
