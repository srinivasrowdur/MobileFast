//
//  ProgressRingView.swift
//  MobileFast
//
//  Created by MobileFast on 2025-10-24.
//

import SwiftUI

/// A beautiful animated progress ring with gradient colors and accessibility support
struct ProgressRingView: View {
    let progress: Double
    let lineWidth: CGFloat
    let size: CGFloat
    let showsPercentage: Bool

    @State private var animatedProgress: Double = 0
    @Environment(\.colorScheme) private var colorScheme

    init(
        progress: Double,
        lineWidth: CGFloat = 20,
        size: CGFloat = 280,
        showsPercentage: Bool = true
    ) {
        self.progress = min(max(progress, 0), 1.0)
        self.lineWidth = lineWidth
        self.size = size
        self.showsPercentage = showsPercentage
    }

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(
                    backgroundGradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)

            // Progress circle
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    progressGradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 1.0, dampingFraction: 0.8), value: animatedProgress)
                .shadow(
                    color: progressColor.opacity(0.3),
                    radius: 10,
                    x: 0,
                    y: 0
                )

            // Percentage text
            if showsPercentage {
                VStack(spacing: 8) {
                    Text("\(Int(animatedProgress * 100))%")
                        .font(.system(size: size * 0.18, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [progressColor, progressColor.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .contentTransition(.numericText())
                        .animation(.spring(response: 1.0), value: animatedProgress)

                    Text(statusText)
                        .font(.system(size: size * 0.05, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
        }
        .onAppear {
            withAnimation {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { oldValue, newValue in
            withAnimation {
                animatedProgress = newValue
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Fasting progress")
        .accessibilityValue("\(Int(progress * 100)) percent complete")
    }

    // MARK: - Computed Properties

    private var statusText: String {
        if progress >= 1.0 {
            return "Goal Achieved!"
        } else if progress >= 0.75 {
            return "Almost there!"
        } else if progress >= 0.5 {
            return "Halfway there"
        } else if progress >= 0.25 {
            return "Keep going"
        } else {
            return "Just started"
        }
    }

    private var progressColor: Color {
        if progress >= 1.0 {
            return .green
        } else if progress >= 0.75 {
            return .blue
        } else if progress >= 0.5 {
            return .cyan
        } else {
            return .purple
        }
    }

    private var backgroundGradient: AngularGradient {
        AngularGradient(
            colors: [
                progressColor.opacity(0.1),
                progressColor.opacity(0.05)
            ],
            center: .center
        )
    }

    private var progressGradient: AngularGradient {
        AngularGradient(
            gradient: Gradient(colors: [
                progressColor.opacity(0.8),
                progressColor,
                progressColor.opacity(0.9)
            ]),
            center: .center,
            startAngle: .degrees(0),
            endAngle: .degrees(360 * progress)
        )
    }
}

// MARK: - Preview

#Preview("Progress Ring - 0%") {
    ProgressRingView(progress: 0)
        .padding()
}

#Preview("Progress Ring - 25%") {
    ProgressRingView(progress: 0.25)
        .padding()
}

#Preview("Progress Ring - 50%") {
    ProgressRingView(progress: 0.5)
        .padding()
}

#Preview("Progress Ring - 75%") {
    ProgressRingView(progress: 0.75)
        .padding()
}

#Preview("Progress Ring - 100%") {
    ProgressRingView(progress: 1.0)
        .padding()
}

#Preview("Progress Ring - Dark Mode") {
    ProgressRingView(progress: 0.65)
        .padding()
        .preferredColorScheme(.dark)
}
