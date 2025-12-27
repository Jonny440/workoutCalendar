//
//  Coordinator.swift
//  worcoutCalendar
//
//  Created by Z1 on 19.12.2025.
//
import SwiftUI
import Combine

// MARK: - Navigation Destination
enum NavigationDestination: Hashable {
    case workoutList(date: Date)
    case workoutDetails(workoutId: String)
    case diagram(workoutId: String)
}

// MARK: - Coordinator
final class Coordinator: ObservableObject {
    @Published var path = NavigationPath()
    
    let networkManager: NetworkManagerProtocol
    let userEmail: String
    
    init(networkManager: NetworkManagerProtocol,
         userEmail: String = "test@gmail.com") {
        self.networkManager = networkManager
        self.userEmail = userEmail
    }
    
    // MARK: - Navigation Methods
    
    func showWorkoutList(for date: Date) {
        path.append(NavigationDestination.workoutList(date: date))
    }
    
    func showWorkoutDetails(workoutId: String) {
        path.append(NavigationDestination.workoutDetails(workoutId: workoutId))
    }
    
    func showDiagram(workoutId: String) {
        path.append(NavigationDestination.diagram(workoutId: workoutId))
    }
    
    func pop() {
        path.removeLast()
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
    
    // MARK: - View Factory
    
    @ViewBuilder
    func view(for destination: NavigationDestination) -> some View {
        switch destination {
        case .workoutList(let date):
            WorkoutListView(
                date: date,
                networkManager: networkManager,
                userEmail: userEmail
            )
            
        case .workoutDetails(let workoutId):
            WorkoutDetailsView(workoutId: workoutId,
                               networkManager: networkManager,
                               userEmail: userEmail
            )
            
        case .diagram(let workoutId):
            Text("Diagram: \(workoutId)") // TODO: DiagramView
        }
    }
}

