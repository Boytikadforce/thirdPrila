import Foundation
import UserNotifications

/// Schedules a local daily reminder that a fresh Daily Challenge is ready.
/// No server, no push entitlement — purely local notifications.
enum NotificationManager {
    private static let id = "sb.dailyReminder"

    /// Request authorization, then (re)schedule the daily reminder.
    static func enableReminder() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            schedule()
        }
    }

    static func disableReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    private static func schedule() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])

        let content = UNMutableNotificationContent()
        content.title = String(localized: "Soccer Predictor")
        content.body = String(localized: "Today's tournament is ready. Fill your bracket and keep the streak!")
        content.sound = .default

        var date = DateComponents()
        date.hour = AppSettings.reminderHour
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)

        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)
    }
}
