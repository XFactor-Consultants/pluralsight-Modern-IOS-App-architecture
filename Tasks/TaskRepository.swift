//
//  TaskRepository.swift
//  TaskFlow-modern-ios-app-architecture
//
//
import Foundation

final class TaskRepository {
    private let remote: any TaskFetching
    private let cacheURL = URL.cachesDirectory.appending(path: "remote-tasks.json")
    private var lastFetch: Date?
    private let maxAge: TimeInterval = 60
    
    init(remote: any TaskFetching) {
        self.remote = remote
    }
    
    func cachedTasks() -> [TaskItem] {
        guard let data = try? Data(contentsOf: cacheURL),
              let dtos = try? JSONDecoder().decode([RemoteTaskDTO].self, from: data) else { return [] }
        return dtos.map { Self.makeTask($0) }
    }
    
    func refreshedTasks(force: Bool = false) async throws -> [TaskItem]? {
        if !force, let lastFetch, Date.now.timeIntervalSince(lastFetch) < maxAge {
            return nil
        }
        let dtos = try await remote.fetchTasks()
        lastFetch = .now
        if let data = try? JSONEncoder().encode(dtos) {
            try? data.write(to: cacheURL)
        }
        return dtos.map { Self.makeTask($0) }
    }
    
    private static func makeTask(_ dto: RemoteTaskDTO) -> TaskItem {
        TaskItem(id: dto.id, title: dto.title, isComplete: dto.isComplete)
    }
}
