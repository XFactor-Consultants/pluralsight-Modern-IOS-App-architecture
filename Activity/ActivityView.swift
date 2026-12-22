import SwiftUI

struct ActivityView: View {
    @Environment(ActivityStore.self) private var store
    @Environment(AppRouter.self) private var router

    var body: some View {
        NavigationStack {
            List(store.items) { item in
                Button {
                    if let id = item.taskID {
                        router.show(.task(id))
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
