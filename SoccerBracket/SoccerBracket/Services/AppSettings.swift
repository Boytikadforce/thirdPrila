import Foundation
import Combine

/// User-facing preferences, persisted in UserDefaults.
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: Key.sound) } }
    @Published var hapticsEnabled: Bool { didSet { defaults.set(hapticsEnabled, forKey: Key.haptics) } }
    @Published var reduceMotion: Bool { didSet { defaults.set(reduceMotion, forKey: Key.reduceMotion) } }
    @Published var dailyReminder: Bool { didSet { defaults.set(dailyReminder, forKey: Key.dailyReminder) } }
    /// Whether the first-launch how-to-play has been seen.
    @Published var hasSeenOnboarding: Bool { didSet { defaults.set(hasSeenOnboarding, forKey: Key.hasSeenOnboarding) } }
    /// The AI pundit's voice.
    @Published var punditPersona: PunditPersona { didSet { defaults.set(punditPersona.rawValue, forKey: Key.punditPersona) } }

    /// Hour of day (0–23) for the daily reminder.
    static let reminderHour = 9

    private let defaults: UserDefaults

    private enum Key {
        static let sound = "sb.settings.sound"
        static let haptics = "sb.settings.haptics"
        static let reduceMotion = "sb.settings.reduceMotion"
        static let dailyReminder = "sb.settings.dailyReminder"
        static let hasSeenOnboarding = "sb.settings.hasSeenOnboarding"
        static let punditPersona = "sb.settings.punditPersona"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // Default ON for sound & haptics unless the user has turned them off.
        self.soundEnabled = defaults.object(forKey: Key.sound) as? Bool ?? true
        self.hapticsEnabled = defaults.object(forKey: Key.haptics) as? Bool ?? true
        self.reduceMotion = defaults.bool(forKey: Key.reduceMotion)
        self.dailyReminder = defaults.bool(forKey: Key.dailyReminder)
        self.hasSeenOnboarding = defaults.bool(forKey: Key.hasSeenOnboarding)
        self.punditPersona = PunditPersona(rawValue: defaults.string(forKey: Key.punditPersona) ?? "") ?? .classic
    }
}
