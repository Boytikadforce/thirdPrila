import OneSignalFramework
import UIKit

/// OneSignal push notifications.
enum OneSignalService {
    static func configure(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        #if DEBUG
        OneSignal.Debug.setLogLevel(.LL_VERBOSE)
        #endif
        OneSignal.initialize(AppConfig.oneSignalAppID, withLaunchOptions: launchOptions)
    }

    /// Show the system push-permission prompt (no-op if already decided).
    static func requestPushPermission() {
        OneSignal.Notifications.requestPermission({ accepted in
            print("OneSignal push permission: \(accepted)")
        }, fallbackToSettings: false)
    }
}
