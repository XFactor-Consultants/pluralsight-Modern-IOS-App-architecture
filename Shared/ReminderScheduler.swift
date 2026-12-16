import Foundation

final class ReminderScheduler {
    func schedule(for task: TaskItem, completion: @escaping (Int) -> Void) {
        LegacyReminderCenter.shared.scheduleReminder(
            withTitle: task.title,
            fireDate: task.dueDate ?? .now.addingTimeInterval(3_600),
            completion: completion
        )
    }

    func cancelAll() {
        LegacyReminderCenter.shared.cancelAllReminders()
    }
}
