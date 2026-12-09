import SwiftUI

struct ActivityView: View {
    @Environment(ActivityStore.self) private var store

    var body: some View {
        NavigationStack {
            List(store.items) { item in
                Button {
                    if let id = item.taskID {
                        NotificationCenter.default.post(name: .showTask, object: id)
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.text)
                        Text(item.author)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("Activity")
        }
    }
}
