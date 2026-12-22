import SwiftUI
import SwiftData
import TaskFlowCore

struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(TeamStore.self) private var team
    @State private var selectedName = "Priya Raman"
    @State private var rows: [ArchivedTask] = []

    var body: some View {
        NavigationStack {
            List(rows, id: \.persistentModelID) { row in
                VStack(alignment: .leading, spacing: 2) {
                    Text(row.title)
                    Text(row.completedAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("History")
            .toolbar {
                Picker("Teammate", selection: $selectedName) {
                    ForEach(team.teammates) { teammate in
                        Text(teammate.name).tag(teammate.name)
                    }
                }
                .pickerStyle(.menu)
            }
            .onAppear { loadRows() }
            .onChange(of: selectedName) { loadRows() }
        }
    }

    private func loadRows() {
        let all = (try? context.fetch(FetchDescriptor<ArchivedTask>())) ?? []
        rows = all
            .filter { $0.assignee == selectedName }
            .sorted { $0.completedAt > $1.completedAt }
    }
}
