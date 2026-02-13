//
//  ChallengeViewModel.swift
//  DF858w1
//

import Foundation
import Combine

enum TapResult {
    case perfect
    case early
    case late
    case missed
}

final class ChallengeViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var phase: ChallengePhase = .idle
    @Published var indicatorPosition: CGFloat = 0
    @Published var zoneCenter: CGFloat = 0.5
    @Published var zoneWidth: CGFloat = 0.2
    @Published var lastTapResult: TapResult?
    @Published var focusStreak: Int = 0
    @Published var recentAccuracySamples: [Double] = []

    private var cycleStart: Date?
    private var timer: Timer?
    private var cycleDuration: TimeInterval = 2.0
    private let progressService: ProgressService
    private var pausedElapsed: TimeInterval = 0

    var currentTier: ProgressTier { ProgressTier.tier(forSteps: currentStep) }
    var accuracyPercent: Double {
        guard !recentAccuracySamples.isEmpty else { return 100 }
        return min(100, recentAccuracySamples.reduce(0, +) / Double(recentAccuracySamples.count))
    }

    init(progressService: ProgressService) {
        self.progressService = progressService
    }

    func startChallenge() {
        currentStep = 0
        focusStreak = 0
        recentAccuracySamples = []
        lastTapResult = nil
        phase = .running
        cycleDuration = 2.0
        zoneWidth = 0.22
        startCycle()
    }

    func tap() {
        guard phase == .running else { return }
        let now = Date()
        guard let start = cycleStart else { return }
        let elapsed = now.timeIntervalSince(start)
        let positionInCycle = (elapsed / cycleDuration).truncatingRemainder(dividingBy: 1.0)
        let center = zoneCenter
        let half = zoneWidth / 2
        let dist = abs(positionInCycle - center)

        var result: TapResult
        var accuracy: Double = 0
        if dist <= half * 0.5 {
            result = .perfect
            accuracy = 100
            currentStep += 1
            focusStreak += 1
        } else if dist <= half {
            result = .perfect
            accuracy = 100 - (dist / half) * 20
            currentStep += 1
            focusStreak += 1
        } else if positionInCycle < center {
            result = .early
            accuracy = max(0, 50 - dist * 100)
            applyPenalty()
        } else {
            result = .late
            accuracy = max(0, 50 - (1 - dist) * 100)
            applyPenalty()
        }

        recentAccuracySamples.append(accuracy)
        if recentAccuracySamples.count > 20 { recentAccuracySamples.removeFirst() }
        lastTapResult = result
        startCycle()
    }

    private func applyPenalty() {
        focusStreak = 0
        currentStep = max(0, currentStep - 1)
    }

    private func startCycle() {
        cycleStart = Date()
        zoneCenter = 0.35 + CGFloat.random(in: 0...0.3)
        indicatorPosition = 0

        timer?.invalidate()
        let duration = cycleDuration
        let start = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1/60.0, repeats: true) { [weak self] _ in
            guard let self = self, self.phase == .running, let start = self.cycleStart else { return }
            let elapsed = Date().timeIntervalSince(start)
            let pos = min(1.0, elapsed / duration)
            DispatchQueue.main.async {
                self.indicatorPosition = CGFloat(pos)
            }
            if elapsed >= duration {
                DispatchQueue.main.async {
                    self.timer?.invalidate()
                    self.timer = nil
                    self.lastTapResult = .missed
                    self.focusStreak = 0
                    self.currentStep = max(0, self.currentStep - 1)
                    self.startCycle()
                }
                return
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    /// Restarts timer without resetting cycle (used after resume)
    private func startTimerOnly() {
        guard let start = cycleStart else { return }
        timer?.invalidate()
        let duration = cycleDuration
        timer = Timer.scheduledTimer(withTimeInterval: 1/60.0, repeats: true) { [weak self] _ in
            guard let self = self, self.phase == .running, let start = self.cycleStart else { return }
            let elapsed = Date().timeIntervalSince(start)
            let pos = min(1.0, elapsed / duration)
            DispatchQueue.main.async {
                self.indicatorPosition = CGFloat(pos)
            }
            if elapsed >= duration {
                DispatchQueue.main.async {
                    self.timer?.invalidate()
                    self.timer = nil
                    self.lastTapResult = .missed
                    self.focusStreak = 0
                    self.currentStep = max(0, self.currentStep - 1)
                    self.startCycle()
                }
                return
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    func pause() {
        guard phase == .running, let start = cycleStart else { return }
        phase = .paused
        pausedElapsed = Date().timeIntervalSince(start)
        timer?.invalidate()
        timer = nil
    }

    func resume() {
        guard phase == .paused else { return }
        phase = .running
        cycleStart = Date().addingTimeInterval(-pausedElapsed)
        startTimerOnly()
    }

    func endChallenge() {
        phase = .idle
        timer?.invalidate()
        timer = nil
        progressService.recordAttempt(
            steps: currentStep,
            accuracyPercent: accuracyPercent,
            streak: focusStreak
        )
    }

    func increaseDifficulty() {
        cycleDuration = max(0.9, cycleDuration - 0.05)
        zoneWidth = max(0.12, zoneWidth - 0.008)
    }

    deinit {
        timer?.invalidate()
    }
}

enum ChallengePhase {
    case idle
    case running
    case paused
    case finished
}
