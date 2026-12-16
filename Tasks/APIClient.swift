import Foundation

/// Stands in for a real network client.
final class APIClient {
    static let shared = APIClient()

    func fetchTasks() async throws -> [RemoteTaskDTO] {
        try await Task.sleep(for: .milliseconds(600))
        return [
            RemoteTaskDTO(id: UUID(uuidString: "A0000000-0000-0000-0000-000000000001")!, title: "Archive Q2 planning notes", isComplete: true),
            RemoteTaskDTO(id: UUID(uuidString: "A0000000-0000-0000-0000-000000000002")!, title: "File expense report", isComplete: true)
        ]
    }
}
