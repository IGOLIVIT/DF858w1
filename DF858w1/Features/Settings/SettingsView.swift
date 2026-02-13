//
//  SettingsView.swift
//  DF858w1
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var progress: ProgressService
    @State private var showResetConfirmation = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                statsSummary
                resetSection
            }
            .padding(Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.primaryBackground)
        .navigationTitle("Settings")
        .alert("Reset progress?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                progress.resetProgress()
            }
        } message: {
            Text("All statistics and progress will be cleared. This cannot be undone.")
        }
    }

    private var statsSummary: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Summary")
                .font(.headline)
                .foregroundColor(.white)
            HStack {
                Text("Attempts")
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
                Text("\(progress.statistics.totalAttempts)")
                    .foregroundColor(Theme.secondaryAccent)
            }
            .font(.subheadline)
            HStack {
                Text("Best progress")
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
                Text("\(progress.statistics.bestContinuousProgress) steps")
                    .foregroundColor(Theme.secondaryAccent)
            }
            .font(.subheadline)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.softSurface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.md))
    }

    private var resetSection: some View {
        Button(action: { showResetConfirmation = true }) {
            Text("Reset progress")
                .font(.headline)
                .foregroundColor(Theme.primaryAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Theme.softSurface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.md))
        }
        .buttonStyle(.plain)
    }
}

#Preview("Settings") {
    NavigationView {
        SettingsView()
            .environmentObject(ProgressService())
    }
    .navigationViewStyle(.stack)
}
