//
//  TeamStore.swift
//  TaskFlowCore
//
//
import Observation

@Observable public final class TeamStore {
    public let teammates: [Teammate]
    
    public init(teammates: [Teammate]) {
        self.teammates = teammates
    }
    
    public convenience init() {
        self.init(teammates: Self.defaultTeam)
    }
    
    static let defaultTeam = [
        Teammate(name: "Priya Raman"),
        Teammate(name: "Marcus Webb"),
        Teammate(name: "Dana Ortiz")
    ]
}
