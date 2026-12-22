//
//  Teammate.swift
//  TaskFlowCore
//
import Foundation

public struct Teammate: Identifiable, Equatable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    
    public init(id: UUID = UUID(), name: String) {
        self.id = id
        
        self.name = name
        
    }
    
    public var initials: String {
        name.split(separator: " ")
            .compactMap { $0.first }
            .prefix(2)
            .map(String.init)
            .joined()
    }
}

