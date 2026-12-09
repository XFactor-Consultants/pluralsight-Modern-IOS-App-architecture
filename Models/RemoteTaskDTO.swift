import Foundation

struct RemoteTaskDTO: Codable, Identifiable {
    let id: UUID
    let title: String
    let isComplete: Bool
}
