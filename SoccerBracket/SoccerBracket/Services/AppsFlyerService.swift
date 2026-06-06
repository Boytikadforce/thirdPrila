import AppsFlyerLib
import Foundation

/// AppsFlyer attribution. In SDK v7 the key/appId are set via `initialize`,
/// and `start()` is called after the ATT decision so attribution respects
/// the user's tracking choice.
enum AppsFlyerService {
    static func configure() {
        let af = AppsFlyerLib.shared()
        af.initialize(devKey: AppConfig.appsFlyerDevKey, appId: AppConfig.appleAppID)
        #if DEBUG
        af.isDebug = true
        #endif
    }

    /// Begin a session / send attribution. Call after the ATT prompt is answered.
    static func start() {
        AppsFlyerLib.shared().start()
    }
}
