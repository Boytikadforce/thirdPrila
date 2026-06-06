import SwiftUI
import Adapty
import AdaptyUI

/// Root view: the tab bar with the animated splash overlaid until loading
/// finishes, and the Adapty-delivered first-launch onboarding on top of that.
struct ContentView: View {
    @ObservedObject private var settings = AppSettings.shared
    @State private var showSplash = true
    @State private var showOnboarding = false
    @State private var onboardingConfig: AdaptyUI.OnboardingConfiguration?

    private var reduceMotion: Bool { settings.reduceMotion }

    var body: some View {
        ZStack {
            RootTabView()

            if showSplash {
                SplashView(reduceMotion: reduceMotion)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            let nanos: UInt64 = reduceMotion ? 800_000_000 : 2_200_000_000
            try? await Task.sleep(nanoseconds: nanos)

            // Load the Adapty onboarding while the splash is still up, so it
            // presents over the splash with no flash of the home screen.
            if !settings.hasSeenOnboarding {
                await loadOnboarding()
            }

            withAnimation(.easeInOut(duration: 0.5)) {
                showSplash = false
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            onboardingCover
        }
    }

    // MARK: - Onboarding

    @ViewBuilder
    private var onboardingCover: some View {
        if let onboardingConfig {
            AdaptyOnboardingView(
                configuration: onboardingConfig,
                placeholder: { onboardingPlaceholder },
                onCloseAction: { _ in finishOnboarding() },
                onOpenPaywallAction: { _ in
                    // TODO: present the Adapty paywall here once a paywall
                    // placement is wired up. For now, finish the onboarding.
                    finishOnboarding()
                },
                onError: { error in
                    print("Adapty onboarding error: \(error)")
                    finishOnboarding()
                }
            )
            .ignoresSafeArea()
        }
    }

    private var onboardingPlaceholder: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()
            ProgressView().tint(Theme.accent)
        }
    }

    private func loadOnboarding() async {
        await AdaptyService.waitUntilReady()
        do {
            let onboarding = try await Adapty.getOnboarding(
                placementId: AdaptyService.onboardingPlacementId)
            onboardingConfig = try AdaptyUI.getOnboardingConfiguration(forOnboarding: onboarding)
            showOnboarding = true
        } catch {
            // Never block the app or mark onboarding as seen on failure —
            // it will simply try again on the next launch.
            print("Adapty onboarding load failed: \(error)")
        }
    }

    private func finishOnboarding() {
        settings.hasSeenOnboarding = true
        showOnboarding = false
    }
}

#Preview {
    ContentView()
}
