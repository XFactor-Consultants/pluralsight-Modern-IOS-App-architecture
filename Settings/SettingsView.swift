import SwiftUI
import TaskFlowCore

struct SettingsView: View {
    @Environment(TasksStore.self) private var tasksStore
    @Environment(\.reminders) private var reminders
    @Environment(TeamStore.self) private var team
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Workspace") {
                    LabeledContent("Open Tasks", value: "\(tasksStore.openCount)")
                    LabeledContent("Teammates", value: "\(team.teammates.count)")
                    LabeledContent("Sync runs", value: "\(tasksStore.refreshCount)")
                }

                Section("Team") {
                    ForEach(team.teammates) { teammate in
                        HStack {
                            Text(teammate.initials)
                                .font(.caption)
                                .padding(6)
                                .background(.quaternary, in: Circle())
                            Text(teammate.name)
                        }
                    }
                }

                Section("Actions") {
                    Button("New Task") {
                        showingNew = true
                    }
                    Button("Clear Reminders") {
                        reminders.cancelAll()
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingNew) {
                NewTaskView()
            }
        }
    }
}
