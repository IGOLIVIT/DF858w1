//
//  ProgressStatsView.swift
//  DF858w1
//

import SwiftUI

struct ProgressStatsView: View {
    @EnvironmentObject var progress: ProgressService

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                tierCard
                statsCards
            }
            .padding(Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.primaryBackground)
        .navigationTitle("Progress")
    }

    private var tierCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Current tier")
                .font(.caption)
                .foregroundColor(Theme.secondaryAccent)
            Text(ProgressTier.tier(forSteps: progress.statistics.bestContinuousProgress).rawValue)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(Theme.softSurface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.md))
    }

    private var statsCards: some View {
        VStack(spacing: Theme.Spacing.md) {
            StatRow(
                title: "Total attempts",
                value: "\(progress.statistics.totalAttempts)"
            )
            StatRow(
                title: "Best continuous progress",
                value: "\(progress.statistics.bestContinuousProgress) steps"
            )
            StatRow(
                title: "Average timing accuracy",
                value: String(format: "%.0f%%", progress.statistics.averageTimingAccuracyPercent)
            )
            StatRow(
                title: "Longest focus streak",
                value: "\(progress.statistics.longestFocusStreak)"
            )
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Theme.primaryAccent)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.softSurface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.md))
    }
}

#Preview("Progress") {
    NavigationView {
        ProgressStatsView()
            .environmentObject(ProgressService())
    }
    .navigationViewStyle(.stack)
}
