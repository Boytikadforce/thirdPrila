import UIKit
import AppTrackingTransparency

/// Bootstraps the SDKs and runs the first-launch consent flow:
/// 1. ATT (App Tracking Transparency) prompt at start,
/// 2. AppsFlyer `start()` once the ATT choice is made,
/// 3. the OneSignal push-permission prompt 5 seconds after the ATT response.
final class AppDelegate: NSObject, UIApplicationDelegate {
    private var didRunStartupFlow = false

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        AdaptyService.activate()
        AppsFlyerService.configure()
        OneSignalService.configure(launchOptions: launchOptions)
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        if didRunStartupFlow {
            // Subsequent foregrounds: keep AppsFlyer session counting accurate.
            AppsFlyerService.start()
        } else {
            didRunStartupFlow = true
            runStartupConsentFlow()
        }
    }

    /// ATT now → AppsFlyer start → +5s → push permission.
    private func runStartupConsentFlow() {
        Task { @MainActor in
            // Small delay so the prompt lands cleanly after the app is on screen.
            try? await Task.sleep(nanoseconds: 500_000_000)

            ATTrackingManager.requestTrackingAuthorization { _ in
                Task { @MainActor in
                    AppsFlyerService.start()

                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    OneSignalService.requestPushPermission()
                }
            }
        }
    }
}
