import SwiftUI
import SwiftData
import TaskFlowCore

@main
struct TaskFlowApp: App {
    @State private var team: TeamStore
    @State private var tasksStore: TasksStore
    @State private var activityStore: ActivityStore
    // Off-camera edit (Module 4, Clip 1): the history store property
    @State private var history: HistoryStore
    @State private var analytics: Analytics
    @State private var reminders: ReminderScheduler
    @State private var router = AppRouter()

    private let container: ModelContainer

    init() {
        let team = TeamStore()
        let analytics = Analytics()
        let reminders = ReminderScheduler()
        // Off-camera edit (Module 4, Clip 1): create the repository and pass it to the store
        let repository = TaskRepository(remote: APIClient())
        let tasksStore = TasksStore(teammates: team.teammates, repository: repository, analytics: analytics)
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
        // Off-camera edit (Module 4, Clip 1): create the history store once the container exists
        _history = State(initialValue: HistoryStore(context: container.mainContext))
        self.container = container
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(team)
                .environment(tasksStore)
                .environment(activityStore)
                // Off-camera edit (Module 4, Clip 1): put the history store in the environment
                .environment(history)
                .environment(\.analytics, analytics)
                .environment(\.reminders, reminders)
                .environment(router)
        }
        .modelContainer(container)
    }
}
