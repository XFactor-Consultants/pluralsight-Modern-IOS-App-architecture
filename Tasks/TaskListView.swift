import SwiftUI

struct TaskListView: View {
    @Environment(TasksStore.self) private var tasksStore
    @State private var sortOrder: SortOrder = .dueDate
    @State private var path: [UUID] = []
    @State private var showingNew = false

    enum SortOrder: String, CaseIterable, Identifiable {
        case dueDate = "Due Date"
        case priority = "Priority"
        var id: String { rawValue }
    }

    private var sortedTasks: [TaskItem] {
        switch sortOrder {
        case .dueDate:
            tasksStore.tasks.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
        case .priority:
            tasksStore.tasks.sorted { $0.priority > $1.priority }
        }
    }

    var body: some View {
        let openCounts = tasksStore.openCountByAssignee
        NavigationStack(path: $path) {
            List(sortedTasks) { task in
                NavigationLink(value: task.id) {
                    TaskRowView(
                        openCount: task.assignee.flatMap { openCounts[$0.id] } ?? 0, task: task,
                        onToggle: { tasksStore.toggleComplete(task) }
                    )
                }
                .swipeActions(edge: .leading) {
                    Button {
                        tasksStore.toggleComplete(task)
                    } label: {
                        Label(
                            task.isComplete ? "Reopen" : "Done",
                            systemImage: task.isComplete ? "arrow.uturn.backward" : "checkmark"
                        )
                    }
                    .tint(.green)
                }
                .contextMenu {
                    ShareLink(item: task.shareSummary) {
                        Label("Share Task", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .navigationTitle("Tasks")
            .navigationDestination(for: UUID.self) { id in
                TaskDetailView(taskID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingNew = true
                    } label: {
                        Label("New Task", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Picker("Sort By", selection: $sortOrder) {
                            ForEach(SortOrder.allCases) { order in
                                Text(order.rawValue).tag(order)
                            }
                        }
                    } label: {
                        Label("Sort", systemImage: "arrow.up.arrow.down")
                    }
                }
            }
            .sheet(isPresented: $showingNew) {
                NewTaskView()
            }
            .task {
                // Refresh when the list appears, if the data is more than a minute old.
                if Date.now.timeIntervalSince(tasksStore.lastRefresh ?? .distantPast) > 60 {
                    await tasksStore.refresh()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .showTask)) { note in
                if let id = note.object as? UUID {
                    path.append(id)
                }
            }
            .refreshable {
                await tasksStore.refresh()
            }
        }
    }
}
#Preview {
    let team = TeamStore()
    TaskListView()
        .environment(TasksStore(teammates: team.teammates, api: StubTaskFetcher(), analytics: Analytics()))
        .environment(ActivityStore())
}
