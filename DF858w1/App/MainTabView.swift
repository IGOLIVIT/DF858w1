//
//  MainTabView.swift
//  DF858w1
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var progress: ProgressService

    var body: some View {
        TabView {
            NavigationView {
                ChallengeView(progressService: progress)
                    .navigationBarTitleDisplayMode(.inline)
            }
            .navigationViewStyle(.stack)
            .tabItem {
                Label("Challenge", systemImage: "target")
            }

            NavigationView {
                ProgressStatsView()
            }
            .navigationViewStyle(.stack)
            .tabItem {
                Label("Progress", systemImage: "chart.bar")
            }

            NavigationView {
                SettingsView()
            }
            .navigationViewStyle(.stack)
            .tabItem {
                Label("Settings", systemImage: "gearshape")
            }
        }
        .tint(Theme.primaryAccent)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(named: "SoftSurface")
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(ProgressService())
}
