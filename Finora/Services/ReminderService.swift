import Foundation
import UserNotifications

struct ReminderService {
    private let id = "finora.daily"
    func setEnabled(_ enabled: Bool, hour: Int = 20) async throws {
        let center = UNUserNotificationCenter.current()
        if !enabled { center.removePendingNotificationRequests(withIdentifiers: [id]); return }
        guard try await center.requestAuthorization(options: [.alert, .sound]) else {
            throw NSError(domain: "Finora.Reminder", code: 1, userInfo: [NSLocalizedDescriptionKey: "Enable notifications in iOS Settings."])
        }
        let content = UNMutableNotificationContent()
        content.title = "Finora"; content.body = "Take a moment to update your spending."; content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: hour, minute: 0), repeats: true)
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
