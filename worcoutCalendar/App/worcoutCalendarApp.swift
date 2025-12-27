//
//  worcoutCalendarApp.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//

import SwiftUI

// MARK: - App
@main
struct WorkoutCalendarApp: App {
    @StateObject private var coordinator = Coordinator(
        networkManager: MockNetworkManager()
    )
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $coordinator.path) {
                CalendarView(
                    networkManager: coordinator.networkManager,
                    userEmail: coordinator.userEmail
                )
                .navigationDestination(for: NavigationDestination.self) { destination in
                    coordinator.view(for: destination)
                }
            }
            .environmentObject(coordinator)
        }
    }
}
