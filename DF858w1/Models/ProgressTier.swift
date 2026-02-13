//
//  ProgressTier.swift
//  DF858w1
//

import Foundation

enum ProgressTier: String, Codable, CaseIterable {
    case stable = "Stable"
    case focused = "Focused"
    case precise = "Precise"
    case mastery = "Mastery"

    var requiredSteps: Int {
        switch self {
        case .stable: return 0
        case .focused: return 15
        case .precise: return 35
        case .mastery: return 60
        }
    }

    static func tier(forSteps steps: Int) -> ProgressTier {
        if steps >= ProgressTier.mastery.requiredSteps { return .mastery }
        if steps >= ProgressTier.precise.requiredSteps { return .precise }
        if steps >= ProgressTier.focused.requiredSteps { return .focused }
        return .stable
    }
}
