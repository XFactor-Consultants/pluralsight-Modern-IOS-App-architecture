//
//  HistoryStore.swift
//  TaskFlow-modern-ios-app-architecture
//
//

import Foundation
import Observation
import SwiftData

struct ArchiveEntry: Identifiable {
    let id = UUID()
    let title: String
    let completedAt: Date
}

@Observable final class HistoryStore {
    private let context: ModelContext
    private(set) var entries: [ArchiveEntry] = []
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func load(for name: String) {
        let all = (try? context.fetch(FetchDescriptor<ArchivedTask>())) ?? []
        entries = all
            .filter { $0.assignee == name }
            .sorted { $0.completedAt > $1.completedAt }
            .map { ArchiveEntry(title: $0.title, completedAt: $0.completedAt) }
    }
}

