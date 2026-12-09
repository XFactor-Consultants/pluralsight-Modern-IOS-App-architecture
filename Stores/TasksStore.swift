import SwiftUI

@Observable
final class TasksStore {
    private(set) var tasks: [TaskItem]
    let teammates: [Teammate]

    // A stored copy of a number we could count.
    private(set) var openCount: Int

    private(set) var lastRefresh: Date?
    private(set) var refreshCount = 0

    init() {
        let priya = Teammate(name: "Priya Raman")
        let marcus = Teammate(name: "Marcus Webb")
        let dana = Teammate(name: "Dana Ortiz")
        teammates = [priya, marcus, dana]

        let day: TimeInterval = 60 * 60 * 24
        let seeded: [TaskItem] = [
            TaskItem(
                title: "Update emergency contact info",
                notes: "HR needs current emergency contacts on file before the offsite. Includes home address and phone numbers.",
                assignee: priya,
                dueDate: .now.addingTimeInterval(2 * day),
                priority: .high,
                isSensitive: true
            ),
            TaskItem(
                title: "Prepare sprint demo",
                notes: "Walk through the new filtering flow. Keep it under ten minutes.",
                assignee: marcus,
                dueDate: .now.addingTimeInterval(1 * day),
                priority: .high
            ),
            TaskItem(
                title: "Rotate shared server credentials",
                notes: "Quarterly rotation. Update the shared vault entry and notify the on-call channel.",
                assignee: dana,
                dueDate: .now.addingTimeInterval(5 * day),
                priority: .medium,
                isSensitive: true
            ),
            TaskItem(
                title: "Review Q3 roadmap draft",
                notes: "Leave comments directly in the doc before Thursday's planning meeting.",
                assignee: priya,
                dueDate: .now.addingTimeInterval(-1 * day),
                priority: .medium
            ),
            TaskItem(
                title: "Book venue for team offsite",
                notes: "Need space for twelve, projector, and decent coffee nearby.",
                assignee: dana,
                dueDate: .now.addingTimeInterval(9 * day),
                priority: .low
            ),
            TaskItem(
                title: "Fix onboarding flow copy",
                notes: "Second screen still says \"beta\" — swap in the approved wording.",
                assignee: marcus,
                dueDate: .now.addingTimeInterval(3 * day),
                priority: .low
            ),
            TaskItem(
                title: "Send weekly status update",
                notes: "Same format as last week. Include the demo recording link.",
                assignee: priya,
                dueDate: .now.addingTimeInterval(-2 * day),
                priority: .medium,
                isComplete: true
            )
        ]

        let cached = Self.loadCachedTasks()
        tasks = seeded + cached
        openCount = seeded.filter { !$0.isComplete }.count

        // Starts its own polling loop. Nothing owns it and nothing can stop it.
        Task { await self.pollForever() }
    }

    // MARK: - Queries

    /// Used by every task row. Walks all tasks each time it is called.
    func openTaskCount(for teammate: Teammate) -> Int {
        tasks.filter { $0.assignee == teammate && !$0.isComplete }.count
    }

    func task(id: UUID) -> TaskItem? {
        tasks.first { $0.id == id }
    }

    // MARK: - Changes

    func toggleComplete(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isComplete.toggle()
        openCount += tasks[index].isComplete ? -1 : 1
        Analytics.shared.track("task_toggled")
    }

    /// Added later for the detail screen.
    func setComplete(_ id: UUID, to value: Bool) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isComplete = value
    }

    @discardableResult
    func addTask(title: String) -> TaskItem {
        let task = TaskItem(title: title)
        tasks.append(task)
        return task
    }

    // MARK: - Remote data

    func refresh() async {
        refreshCount += 1
        let remote = (try? await APIClient.shared.fetchTasks()) ?? []
        for dto in remote where task(id: dto.id) == nil {
            tasks.append(TaskItem(id: dto.id, title: dto.title, isComplete: dto.isComplete))
        }
        Self.saveCache(remote)
        Analytics.shared.track("tasks_refreshed")
        lastRefresh = .now
    }

    private func pollForever() async {
        while true {
            try? await Task.sleep(for: .seconds(15))
            await refresh()
        }
    }

    // MARK: - Local cache

    private static let cacheKey = "cachedRemoteTasks"

    private static func loadCachedTasks() -> [TaskItem] {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let dtos = try? JSONDecoder().decode([RemoteTaskDTO].self, from: data) else { return [] }
        return dtos.map { TaskItem(id: $0.id, title: $0.title, isComplete: $0.isComplete) }
    }

    private static func saveCache(_ dtos: [RemoteTaskDTO]) {
        UserDefaults.standard.set(try? JSONEncoder().encode(dtos), forKey: cacheKey)
    }
}
