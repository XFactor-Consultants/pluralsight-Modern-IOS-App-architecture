import SwiftUI
import TaskFlowCore
import TaskFlowCore

@Observable
final class TasksStore {
    private(set) var tasks: [TaskItem]

    private(set) var lastRefresh: Date?
    private(set) var refreshCount = 0
    private var isRefreshing = false
    var onCompletionChange: ((TaskItem) -> Void)?
    private let api: any TaskFetching
    private let analytics: Analytics

    init(teammates: [Teammate], api: any TaskFetching, analytics: Analytics) {
        self.api = api
        self.analytics = analytics
        let priya = teammates[0]
        let marcus = teammates[1]
        let dana = teammates[2]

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
    }

    // MARK: - Queries

    var openCount: Int {
        tasks.filter { !$0.isComplete }.count
    }

    var openCountByAssignee: [UUID: Int] {
        var counts: [UUID: Int] = [:]
        for task in tasks where !task.isComplete {
            if let assignee = task.assignee {
                counts[assignee.id, default: 0] += 1
            }
        }
        return counts
    }

    func task(id: UUID) -> TaskItem? {
        tasks.first { $0.id == id }
    }

    // MARK: - Changes

    func toggleComplete(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isComplete.toggle()
        onCompletionChange?(tasks[index])
        analytics.track("task_toggled")
    }

    @discardableResult
    func addTask(title: String) -> TaskItem {
        let task = TaskItem(title: title)
        tasks.append(task)
        return task
    }

    // MARK: - Remote data

    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        refreshCount += 1
        let remote: [RemoteTaskDTO]
        do {
            remote = try await api.fetchTasks()
        } catch {
            return
            
        }
        for dto in remote where task(id: dto.id) == nil {
            tasks.append(TaskItem(id: dto.id, title: dto.title, isComplete: dto.isComplete))
        }
        Self.saveCache(remote)
        analytics.track("tasks_refreshed")
        lastRefresh = .now
    }

    func poll() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(15))
            guard !Task.isCancelled else { break }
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
