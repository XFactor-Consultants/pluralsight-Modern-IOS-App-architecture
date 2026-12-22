import SwiftUI
import TaskFlowCore

struct TaskDetailView: View {
    @Environment(TasksStore.self) private var tasksStore
    @Environment(\.analytics) private var analytics
    @Environment(\.reminders) private var reminders
    @State private var reminderMessage: String?
    let taskID: UUID

    var body: some View {
        if let task = tasksStore.task(id: taskID) {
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
                    Button(task.isComplete ? "Mark as Not Complete" : "Mark as Complete") {
                        tasksStore.toggleComplete(task)
                    }
                    Button("Remind Me at Due Date") {
                        Task {
                            let code = await reminders.schedule(for: task)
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
                analytics.track("detail_opened")
            }
            .toolbar {
                ShareLink(item: task.shareSummary) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
    }
}
