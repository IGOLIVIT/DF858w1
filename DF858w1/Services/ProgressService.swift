//
//  ProgressService.swift
//  DF858w1
//

import Foundation
import Combine

final class ProgressService: ObservableObject {
    private let onboardingKey = "edgeway_onboarding_completed"
    private let statsKey = "edgeway_statistics"

    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: onboardingKey) }
    }

    @Published var statistics: AppStatistics {
        didSet { persistStatistics() }
    }

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
        self.statistics = (try? ProgressService.loadStatistics()) ?? .empty
    }

    private static func loadStatistics() throws -> AppStatistics {
        guard let data = UserDefaults.standard.data(forKey: "edgeway_statistics"),
              let decoded = try? JSONDecoder().decode(AppStatistics.self, from: data) else {
            return .empty
        }
        return decoded
    }

    private func persistStatistics() {
        guard let data = try? JSONEncoder().encode(statistics) else { return }
        UserDefaults.standard.set(data, forKey: statsKey)
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
    }

    func recordAttempt(steps: Int, accuracyPercent: Double, streak: Int) {
        var next = statistics
        next.totalAttempts += 1
        next.lastSessionSteps = steps
        if steps > next.bestContinuousProgress {
            next.bestContinuousProgress = steps
        }
        let totalAccuracy = statistics.averageTimingAccuracyPercent * Double(statistics.totalAttempts - 1) + accuracyPercent
        next.averageTimingAccuracyPercent = totalAccuracy / Double(next.totalAttempts)
        if streak > next.longestFocusStreak {
            next.longestFocusStreak = streak
        }
        next.currentBestSteps = max(next.currentBestSteps, steps)
        next.focusStreak = streak
        statistics = next
    }

    func resetProgress() {
        statistics = .empty
    }
}
