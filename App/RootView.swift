import SwiftUI

struct RootView: View {
    @Environment(TasksStore.self) private var tasksStore
    
    @Environment(AppRouter.self) private var router
    
    var body: some View {
        @Bindable var router = router
        
        TabView(selection: $router.selectedTab) {
            Tab("Tasks", systemImage: "checklist", value: AppTab.tasks) {
                TaskListView()
            }
            Tab("Activity", systemImage: "bolt", value: AppTab.activity) {
                ActivityView()
            }
            Tab("History", systemImage: "clock", value: AppTab.history) {
                HistoryView()
            }
            Tab("Settings", systemImage: "gear", value: AppTab.settings) {
                SettingsView()
            }
        }
        .sheet(item: $router.sheet) { sheet in
            
            switch sheet {
            case .newTask:
                NewTaskView()
            }
        }
        .task {
            await tasksStore.poll()
        }
    }
}
