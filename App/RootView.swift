import SwiftUI

struct RootView: View {
    @State private var selection = "tasks"
    @Environment(TasksStore.self) private var tasksStore

    var body: some View {
        TabView(selection: $selection) {
            Tab("Tasks", systemImage: "checklist", value: "tasks") {
                TaskListView()
            }
            Tab("Activity", systemImage: "bolt", value: "activity") {
                ActivityView()
            }
            Tab("History", systemImage: "clock", value: "history") {
                HistoryView()
            }
            Tab("Settings", systemImage: "gear", value: "settings") {
                SettingsView()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .showTask)) { _ in
            selection = "tasks"
        }
        .task {
            await tasksStore.poll()
        }
    }
}
