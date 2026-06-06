import Foundation
import UIKit
import AudioToolbox

/// Lightweight haptics + system sounds, gated by AppSettings.
enum Feedback {
    static func tap() {
        guard AppSettings.shared.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func success() {
        if AppSettings.shared.hapticsEnabled {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        if AppSettings.shared.soundEnabled {
            AudioServicesPlaySystemSound(1025) // short positive tone
        }
    }

    static func error() {
        guard AppSettings.shared.hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    static func soft() {
        guard AppSettings.shared.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }
}
