//
//  ChallengeView.swift
//  DF858w1
//

import SwiftUI

struct ChallengeView: View {
    @EnvironmentObject var progress: ProgressService
    @StateObject private var viewModel: ChallengeViewModel
    @State private var lastStepForDifficulty: Int = 0

    init(progressService: ProgressService) {
        _viewModel = StateObject(wrappedValue: ChallengeViewModel(progressService: progressService))
    }

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                header

                if viewModel.phase == .idle {
                    startSection
                } else {
                    if viewModel.phase == .paused {
                        pausedBanner
                    }
                    challengeArea
                    gameControls
                }
            }
            .padding(Theme.Spacing.lg)
        }
        .onChange(of: viewModel.currentStep) { newStep in
            if newStep > lastStepForDifficulty {
                viewModel.increaseDifficulty()
                lastStepForDifficulty = newStep
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Step \(viewModel.currentStep)")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                Text(viewModel.currentTier.rawValue)
                    .font(.caption)
                    .foregroundColor(Theme.secondaryAccent)
            }
            Spacer()
            if viewModel.phase == .running || viewModel.phase == .paused {
                Text("Streak: \(viewModel.focusStreak)")
                    .font(.subheadline)
                    .foregroundColor(Theme.primaryAccent)
            }
        }
        .padding(.top, Theme.Spacing.sm)
    }

    private var startSection: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Text("Tap when the marker hits the zone.")
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            PrimaryButton(title: "Start", action: {
                lastStepForDifficulty = 0
                viewModel.startChallenge()
            })
            Spacer()
        }
    }

    private var pausedBanner: some View {
        Text("Paused")
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(Theme.secondaryAccent)
            .padding(Theme.Spacing.sm)
    }

    private var challengeArea: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Button(action: { viewModel.tap() }) {
                ChallengePathView(
                    indicatorPosition: viewModel.indicatorPosition,
                    zoneCenter: viewModel.zoneCenter,
                    zoneWidth: viewModel.zoneWidth,
                    step: viewModel.currentStep
                )
            }
            .buttonStyle(.plain)
            .frame(height: 100)
            .padding(.horizontal)
            .disabled(viewModel.phase == .paused)

            if let result = viewModel.lastTapResult {
                resultFeedback(result)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(.easeOut(duration: 0.2), value: viewModel.lastTapResult?.hashValue)
    }

    private func resultFeedback(_ result: TapResult) -> some View {
        Group {
            switch result {
            case .perfect:
                Text("Step +1")
                    .font(.headline)
                    .foregroundColor(Theme.secondaryAccent)
            case .early:
                Text("Too early")
                    .font(.subheadline)
                    .foregroundColor(Theme.primaryAccent.opacity(0.9))
            case .late:
                Text("Too late")
                    .font(.subheadline)
                    .foregroundColor(Theme.primaryAccent.opacity(0.9))
            case .missed:
                Text("Missed")
                    .font(.subheadline)
                    .foregroundColor(Theme.primaryAccent.opacity(0.8))
            }
        }
        .padding(Theme.Spacing.sm)
    }

    private var gameControls: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("Tap when the marker is in the zone")
                .font(.caption)
                .foregroundColor(Theme.softSurface)

            HStack(spacing: Theme.Spacing.md) {
                if viewModel.phase == .running {
                    Button(action: { viewModel.pause() }) {
                        Label("Pause", systemImage: "pause.fill")
                            .font(.subheadline)
                            .foregroundColor(Theme.primaryAccent)
                            .frame(height: 44)
                            .frame(maxWidth: .infinity)
                            .background(Theme.softSurface)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.sm))
                    }
                    .buttonStyle(.plain)
                } else if viewModel.phase == .paused {
                    Button(action: { viewModel.resume() }) {
                        Label("Resume", systemImage: "play.fill")
                            .font(.subheadline)
                            .foregroundColor(Theme.secondaryAccent)
                            .frame(height: 44)
                            .frame(maxWidth: .infinity)
                            .background(Theme.softSurface)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.sm))
                    }
                    .buttonStyle(.plain)
                }

                Button(action: { viewModel.endChallenge() }) {
                    Label("End round", systemImage: "stop.fill")
                        .font(.subheadline)
                        .foregroundColor(Theme.primaryAccent)
                        .frame(height: 44)
                        .frame(maxWidth: .infinity)
                        .background(Theme.softSurface)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.sm))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Path with zone and moving indicator
struct ChallengePathView: View {
    let indicatorPosition: CGFloat
    let zoneCenter: CGFloat
    let zoneWidth: CGFloat
    let step: Int

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let trackY = h * 0.5

            ZStack(alignment: .leading) {
                // Track background
                RoundedRectangle(cornerRadius: 6)
                    .fill(Theme.softSurface)
                    .frame(height: 12)
                    .frame(maxWidth: .infinity)

                // Success zone
                RoundedRectangle(cornerRadius: 4)
                    .fill(Theme.secondaryAccent.opacity(0.35))
                    .frame(width: max(24, w * zoneWidth), height: 10)
                    .offset(x: (w - max(24, w * zoneWidth)) * zoneCenter)

                // Moving indicator
                Circle()
                    .fill(Theme.primaryAccent)
                    .frame(width: 18, height: 18)
                    .shadow(color: Theme.primaryAccent.opacity(0.5), radius: 4)
                    .offset(x: (w - 20) * indicatorPosition)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .contentShape(Rectangle())
    }
}

#Preview("Challenge") {
    ChallengeView(progressService: ProgressService())
        .environmentObject(ProgressService())
}
