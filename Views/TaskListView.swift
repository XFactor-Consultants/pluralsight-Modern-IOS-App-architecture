import SwiftUI

struct TaskListView: View {
    @Environment(TasksStore.self) private var tasksStore
    @Environment(ActivityStore.self) private var activityStore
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
        NavigationStack(path: $path) {
            List(sortedTasks) { task in
                NavigationLink(value: task.id) {
                    TaskRowView(task: task, onToggle: {
                        toggle(task)
                    })
                }
                .swipeActions(edge: .leading) {
                    Button {
                        toggle(task)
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
                if let task = tasksStore.task(id: id) {
                    TaskDetailView(task: task)
                }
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
            .onAppear {
                // Refresh when the list appears, if the data is more than a minute old.
                if Date.now.timeIntervalSince(tasksStore.lastRefresh ?? .distantPast) > 60 {
                    Task { await tasksStore.refresh() }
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

    private func toggle(_ task: TaskItem) {
        tasksStore.toggleComplete(task)
        activityStore.record(
            author: task.assignee?.name ?? "Someone",
            text: (task.isComplete ? "Reopened " : "Completed ") + task.title,
            taskID: task.id
        )
    }
}

struct TaskRowView: View {
    @Environment(TasksStore.self) private var tasksStore
    let task: TaskItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isComplete ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isComplete ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .strikethrough(task.isComplete)
                    .foregroundStyle(task.isComplete ? .secondary : .primary)

                HStack(spacing: 8) {
                    if let dueDate = task.dueDate {
                        Text(dueDate.formatted(date: .abbreviated, time: .omitted))
                            .foregroundStyle(task.isOverdue ? .red : .secondary)
                    }
                    if let assignee = task.assignee {
                        Text(assignee.initials)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.quaternary, in: Capsule())
                        Text("\(tasksStore.openTaskCount(for: assignee)) open")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.caption)
            }

            Spacer()

            if task.isSensitive {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
            }

            PriorityDot(color: UIColor(priorityColor), diameter: 12)
        }
        .padding(.vertical, 2)
    }

    private var priorityColor: Color {
        switch task.priority {
        case .low: .gray
        case .medium: .orange
        case .high: .red
        }
    }
}
