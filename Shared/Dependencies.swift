//
//  Dependencies.swift
//  TaskFlow-modern-ios-app-architecture
//
import SwiftUI
extension EnvironmentValues {
    @Entry var analytics = Analytics()
    @Entry var reminders = ReminderScheduler()
}

