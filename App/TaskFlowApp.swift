import SwiftUI
import SwiftData
import TaskFlowCore

@main
struct TaskFlowApp: App {
    @State private var team: TeamStore
    @State private var tasksStore: TasksStore
    @State private var activityStore: ActivityStore
    @State private var analytics: Analytics
    @State private var reminders: ReminderScheduler
    @State private var router = AppRouter()
    
    private let container: ModelContainer

    init() {
        let team = TeamStore()
        let analytics = Analytics()
        let reminders = ReminderScheduler()
        let tasksStore = TasksStore(teammates: team.teammates, api: APIClient(), analytics: analytics)
        let activityStore = ActivityStore()

        tasksStore.onCompletionChange = { task in
            activityStore.record(
                author: task.assignee?.name ?? "Someone",
                text: (task.isComplete ? "Completed " : "Reopened ") + task.title,
                taskID: task.id
            )
        }

        _team = State(initialValue: team)
        _tasksStore = State(initialValue: tasksStore)
        _activityStore = State(initialValue: activityStore)
        _analytics = State(initialValue: analytics)
        _reminders = State(initialValue: reminders)

        let container = try! ModelContainer(for: ArchivedTask.self)
        ArchiveSeeder.seedIfNeeded(in: container.mainContext)
        self.container = container
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(team)
                .environment(tasksStore)
                .environment(activityStore)
                .environment(\.analytics, analytics)
                .environment(\.reminders, reminders)
                .environment(router)
        }
        .modelContainer(container)
    }
}
