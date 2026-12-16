import Foundation

struct ActivityItem: Identifiable {
    let id = UUID()
    let author: String
    let text: String
    let taskID: UUID?
    let timestamp: Date
}
