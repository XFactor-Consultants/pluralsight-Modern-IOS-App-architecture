import SwiftUI

@Observable
final class ActivityStore {
    private(set) var items: [ActivityItem] = [
        ActivityItem(author: "Marcus Webb", text: "Commented on Prepare sprint demo", taskID: nil, timestamp: .now.addingTimeInterval(-3_600)),
        ActivityItem(author: "Dana Ortiz", text: "Updated Book venue for team offsite", taskID: nil, timestamp: .now.addingTimeInterval(-7_200)),
        ActivityItem(author: "Priya Raman", text: "Completed Send weekly status update", taskID: nil, timestamp: .now.addingTimeInterval(-86_400))
    ]

    func record(author: String, text: String, taskID: UUID? = nil) {
        items.insert(ActivityItem(author: author, text: text, taskID: taskID, timestamp: .now), at: 0)
    }
}
