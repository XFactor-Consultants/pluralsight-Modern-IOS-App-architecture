import SwiftUI

enum AppTab: Hashable {
    case tasks, activity, history, settings
}

enum Route: Hashable {
    case task(UUID)
}

enum AppSheet: String, Identifiable {
    case newTask
    var id: String { rawValue }
}

@Observable
final class AppRouter {
    var selectedTab: AppTab = .tasks
    var tasksPath: [Route] = []
    var sheet: AppSheet?

    func show(_ route: Route) {
        switch route {
        case .task:
            selectedTab = .tasks
            tasksPath = [route]
        }
    }

    func present(_ sheet: AppSheet) {
        self.sheet = sheet
    }

    func finishNewTask(_ id: UUID) {
        sheet = nil
        show(.task(id))
    }
}
