//
//  AppStatistics.swift
//  DF858w1
//

import Foundation

struct AppStatistics: Codable, Equatable {
    var totalAttempts: Int
    var bestContinuousProgress: Int
    var averageTimingAccuracyPercent: Double
    var longestFocusStreak: Int
    var currentBestSteps: Int
    var lastSessionSteps: Int
    var focusStreak: Int

    static let empty = AppStatistics(
        totalAttempts: 0,
        bestContinuousProgress: 0,
        averageTimingAccuracyPercent: 0,
        longestFocusStreak: 0,
        currentBestSteps: 0,
        lastSessionSteps: 0,
        focusStreak: 0
    )
}
