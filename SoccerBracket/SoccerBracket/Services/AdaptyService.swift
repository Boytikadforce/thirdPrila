import Adapty
import AdaptyUI

/// Thin wrapper around Adapty activation and the onboarding placement.
/// The SDK key is a *public* key — safe to ship inside the app binary.
enum AdaptyService {
    static let apiKey = "public_live_YHeI8j5B.54F4oy8LchdDg2l7h8qw"

    /// Placement that delivers the first-launch onboarding (Adapty Dashboard).
    static let onboardingPlacementId = "soccerbacket_onb"

    private static var activationTask: Task<Void, Never>?

    /// Activate Adapty + AdaptyUI once, as early as possible (app launch).
    static func activate() {
        guard activationTask == nil else { return }
        activationTask = Task {
            do {
                try await Adapty.activate(apiKey)
                try await AdaptyUI.activate()
            } catch {
                print("Adapty activation failed: \(error)")
            }
        }
    }

    /// Suspend until activation has finished (or failed) before using the SDK.
    static func waitUntilReady() async {
        await activationTask?.value
    }
}
