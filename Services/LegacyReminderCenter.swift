import Foundation

/// Stands in for an older reminder SDK: a singleton, completion handlers, and numeric status codes.
final class LegacyReminderCenter: NSObject {
    @objc static let shared = LegacyReminderCenter()

    private var scheduled: [String: Date] = [:]

    @objc func scheduleReminder(withTitle title: String, fireDate: Date, completion: @escaping (Int) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.scheduled[title] = fireDate
            completion(0)
        }
    }

    @objc func cancelAllReminders() {
        scheduled.removeAll()
    }
}
