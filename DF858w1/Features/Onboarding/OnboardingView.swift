//
//  OnboardingView.swift
//  DF858w1
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var progress: ProgressService
    @State private var page: Int = 0
    @State private var pathOffset: CGFloat = 0
    @State private var pulseScale: CGFloat = 0.85
    @State private var markerProgress: CGFloat = 0

    private let totalPages = 3

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    onboardingPage1
                        .tag(0)
                    onboardingPage2
                        .tag(1)
                    onboardingPage3
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                pageIndicator

                VStack(spacing: Theme.Spacing.md) {
                    PrimaryButton(
                        title: page < totalPages - 1 ? "Continue" : "Start",
                        action: advanceOrFinish
                    )
                }
                .padding(Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xl)
            }
        }
        .onAppear {
            startAnimations()
        }
        .onChange(of: page) { _ in
            startAnimations()
        }
    }

    private var onboardingPage1: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            OnboardingPathAnimation(offset: pathOffset)
                .frame(height: 120)
                .padding(.horizontal, Theme.Spacing.xl)
            Spacer()
            VStack(spacing: Theme.Spacing.sm) {
                Text("Move only when it feels right")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Timing matters more than speed")
                    .font(.subheadline)
                    .foregroundColor(Theme.secondaryAccent.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            Spacer()
                .frame(height: 80)
        }
    }

    private var onboardingPage2: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            OnboardingPulseAnimation(scale: pulseScale)
                .frame(width: 140, height: 140)
            Spacer()
            VStack(spacing: Theme.Spacing.sm) {
                Text("Every step changes the rhythm")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("The further you go, the sharper your focus must be")
                    .font(.subheadline)
                    .foregroundColor(Theme.secondaryAccent.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            Spacer()
                .frame(height: 80)
        }
    }

    private var onboardingPage3: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            OnboardingMarkerAnimation(progress: markerProgress)
                .frame(height: 100)
                .padding(.horizontal, Theme.Spacing.xl)
            Spacer()
            VStack(spacing: Theme.Spacing.sm) {
                Text("Progress is earned, not rushed")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("See how far your control can take you")
                    .font(.subheadline)
                    .foregroundColor(Theme.secondaryAccent.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            Spacer()
                .frame(height: 80)
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(0..<totalPages, id: \.self) { i in
                Circle()
                    .fill(page == i ? Theme.primaryAccent : Theme.softSurface)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.bottom, Theme.Spacing.md)
    }

    private func startAnimations() {
        pathOffset = 0
        pulseScale = 0.85
        markerProgress = 0

        if page == 0 {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                pathOffset = 40
            }
        } else if page == 1 {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulseScale = 1.15
            }
        } else if page == 2 {
            withAnimation(.easeInOut(duration: 1.8)) {
                markerProgress = 1
            }
        }
    }

    private func advanceOrFinish() {
        if page < totalPages - 1 {
            withAnimation(.easeInOut(duration: 0.25)) {
                page += 1
            }
        } else {
            progress.completeOnboarding()
        }
    }
}

// MARK: - Screen 1: Abstract path moving forward
struct OnboardingPathAnimation: View {
    let offset: CGFloat

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Theme.softSurface, lineWidth: 2)
                    .frame(height: 8)
                    .frame(maxWidth: .infinity)

                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Theme.primaryAccent.opacity(0.3 + Double(i) * 0.1))
                        .frame(width: 24, height: 6)
                        .offset(x: (CGFloat(i) * 50 + offset).truncatingRemainder(dividingBy: w + 50) - 25)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Screen 2: Pulse expanding/contracting
struct OnboardingPulseAnimation: View {
    let scale: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.primaryAccent.opacity(0.4), lineWidth: 3)
                .scaleEffect(scale * 1.2)
            Circle()
                .stroke(Theme.primaryAccent.opacity(0.6), lineWidth: 2)
                .scaleEffect(scale)
            Circle()
                .fill(Theme.primaryAccent.opacity(0.2))
                .scaleEffect(scale * 0.6)
        }
    }
}

// MARK: - Screen 3: Glowing marker on line
struct OnboardingMarkerAnimation: View {
    let progress: CGFloat

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.softSurface)
                    .frame(height: 6)

                Circle()
                    .fill(Theme.secondaryAccent)
                    .frame(width: 20, height: 20)
                    .shadow(color: Theme.secondaryAccent.opacity(0.6), radius: 8)
                    .offset(x: (w - 24) * progress)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview("Onboarding") {
    OnboardingView()
        .environmentObject(ProgressService())
}
