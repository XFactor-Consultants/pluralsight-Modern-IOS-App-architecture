import SwiftUI
import SwiftData
import TaskFlowCore


struct HistoryView: View {
    @Environment(HistoryStore.self) private var history
    
    @Environment(TeamStore.self) private var team
    
    @State private var selectedName = "Priya Raman"
    
    var body: some View {
        NavigationStack {
            List(history.entries) { entry in
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title)
                    Text(entry.completedAt.formatted(date: .abbreviated, time: .omitted))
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
            .onAppear { history.load(for: selectedName) }
            .onChange(of: selectedName) { history.load(for: selectedName) }
        }
    }
}
