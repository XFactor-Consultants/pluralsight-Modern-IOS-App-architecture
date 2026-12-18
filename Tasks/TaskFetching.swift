//
//  TaskFetching.swift
//  TaskFlow-modern-ios-app-architecture
//
import Foundation

protocol TaskFetching {
    func fetchTasks() async throws -> [RemoteTaskDTO]
}

extension APIClient: TaskFetching {}

struct StubTaskFetcher: TaskFetching {
    var tasks: [RemoteTaskDTO] = []
    
    func fetchTasks() async throws -> [RemoteTaskDTO] {
        tasks
        
    }
}
