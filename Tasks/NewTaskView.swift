import SwiftUI

struct NewTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(TasksStore.self) private var tasksStore
    @Environment(AppRouter.self) private var router
    @State private var title = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
            }
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let task = tasksStore.addTask(title: title)
                        
                        router.finishNewTask(task.id)
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}
