//
//  ContentView.swift
//  DF858w1
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progress = ProgressService()

    var body: some View {
        Group {
            if progress.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(progress)
        .preferredColorScheme(.dark)
    }
}

#Preview("Content") {
    ContentView()
}
