import SwiftUI
import TaskFlowCore

struct TaskRowView: View {
    let openCount: Int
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
                        Text("\(openCount) open")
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

