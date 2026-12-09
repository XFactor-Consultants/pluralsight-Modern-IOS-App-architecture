import SwiftUI

struct TaskDetailView: View {
    @Environment(TasksStore.self) private var tasksStore
    @State private var reminderMessage: String?
    let task: TaskItem
    @State private var isComplete: Bool

    init(task: TaskItem) {
        self.task = task
        _isComplete = State(initialValue: task.isComplete)
    }

    var body: some View {
        Form {
            Section {
                HStack {
                    Text(task.title)
                        .font(.headline)
                    if task.isSensitive {
                        Spacer()
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                if !task.notes.isEmpty {
                    Text(task.notes)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Details") {
                if let assignee = task.assignee {
                    LabeledContent("Assigned to", value: assignee.name)
                }
                if let dueDate = task.dueDate {
                    LabeledContent("Due") {
                        Text(dueDate.formatted(date: .long, time: .omitted))
                            .foregroundStyle(task.isOverdue ? .red : .secondary)
                    }
                }
                LabeledContent("Priority") {
                    Label(task.priority.label, systemImage: task.priority.systemImage)
                }
                if task.isSensitive {
                    LabeledContent("Sensitive", value: "Yes")
                }
            }

            Section {
                Button(isComplete ? "Mark as Not Complete" : "Mark as Complete") {
                    tasksStore.setComplete(task.id, to: !isComplete)
                    isComplete.toggle()
                }
                Button("Remind Me at Due Date") {
                    ReminderScheduler().schedule(for: task) { code in
                        reminderMessage = code == 0 ? "Reminder set" : "Could not set reminder"
                    }
                }
                if let reminderMessage {
                    Text(reminderMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Task")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Analytics.shared.track("detail_opened")
        }
        .toolbar {
            ShareLink(item: task.shareSummary) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
        }
    }
}
