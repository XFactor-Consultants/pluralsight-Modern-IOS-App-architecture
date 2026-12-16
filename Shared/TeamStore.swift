//
//  TeamStore.swift
//  TaskFlow-modern-ios-app-architecture
//
//

import SwiftUI
@Observable final class TeamStore {
    let teammates: [Teammate]
    
    init(teammates: [Teammate] = TeamStore.defaultTeam) {
        self.teammates = teammates
        
    }
    
    static let defaultTeam = [
        Teammate(name: "Priya Raman"),
        Teammate(name: "Marcus Webb"),
        Teammate(name: "Dana Ortiz")]
}
