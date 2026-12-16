import SwiftUI
import SwiftData

@main
struct TaskFlowApp: App {
    @State private var team: TeamStore
    @State private var tasksStore: TasksStore
    @State private var activityStore: ActivityStore
    private let container: ModelContainer

    init() {
        let team = TeamStore()
        let tasksStore = TasksStore(teammates: team.teammates)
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
        }
        .modelContainer(container)
    }
}
