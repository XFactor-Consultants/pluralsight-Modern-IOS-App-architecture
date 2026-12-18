import Foundation

final class ReminderScheduler {
    func schedule(for task: TaskItem) async -> Int {
        await withCheckedContinuation { continuation in
            LegacyReminderCenter.shared.scheduleReminder(
                withTitle: task.title,
                fireDate: task.dueDate ?? .now.addingTimeInterval(3_600)
            ) { code in
                continuation.resume(returning: code)
            }
        }
    }

    func cancelAll() {
        LegacyReminderCenter.shared.cancelAllReminders()
    }
}
