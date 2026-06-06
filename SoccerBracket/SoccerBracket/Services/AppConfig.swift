import Foundation

/// Third-party SDK identifiers. Fill these in before shipping.
/// (Adapty's public key lives in `AdaptyService`.)
enum AppConfig {
    // MARK: AppsFlyer
    /// AppsFlyer Dev Key — AppsFlyer Dashboard → App Settings.
    static let appsFlyerDevKey = "YOUR_APPSFLYER_DEV_KEY"
    /// Apple App ID — the numeric App Store ID (digits only, no "id" prefix).
    static let appleAppID = "YOUR_APPLE_APP_ID"

    // MARK: OneSignal
    /// OneSignal App ID — OneSignal Dashboard → Settings → Keys & IDs.
    static let oneSignalAppID = "YOUR_ONESIGNAL_APP_ID"
}
