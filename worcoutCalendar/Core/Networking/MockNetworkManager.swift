//
//  MockNetworkManager.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//


import Foundation

// MARK: - Mock Network Manager (для SwiftUI Previews и тестов)
final class MockNetworkManager: NetworkManagerProtocol {
    
    var shouldFail = false
    var delay: TimeInterval = 0.5
    
    // Моковые данные
    private let mockWorkouts: [Workout] = [
        Workout(
            workoutKey: "7823456789012345",
            workoutActivityType: .walkingRunning,
            workoutStartDate: "2025-11-25 09:30:00"
        ),
        Workout(
            workoutKey: "7823456789012346",
            workoutActivityType: .yoga,
            workoutStartDate: "2025-11-25 18:00:00"
        )
    ]
    
    private let mockMetadata: [WorkoutDetails] = [WorkoutDetails(
        workoutKey: "7823456789012345",
        workoutActivityType: .walkingRunning,
        workoutStartDate: "2025-11-25 09:30:00",
        distance: "5230.50",
        duration: "2700.00",
        maxLayer: 2,
        maxSubLayer: 4,
        avg_humidity: "65.00",
        avg_temp: "12.50",
        comment: "Утренняя пробежка в парке",
        photoBefore: nil,
        photoAfter: nil,
        heartRateGraph: "/static/test@gmail.com/7823456789012345/heartrate_plot.png",
        activityGraph: "/static/test@gmail.com/7823456789012345/activity_plot.png",
        map: "/static/test@gmail.com/7823456789012345/map_plot.html"
    ),
    WorkoutDetails(
      workoutKey: "7823456789012346",
      workoutActivityType: .yoga,
      workoutStartDate: "2025-11-25 18:00:00",
      distance: "0.00",
      duration: "3600.00",
      maxLayer: 1,
      maxSubLayer: 8,
      avg_humidity: "45.00",
      avg_temp: "22.50",
      comment: "Вечерняя йога для расслабления",
      photoBefore: nil,
      photoAfter: nil,
      heartRateGraph: "/static/test@gmail.com/7823456789012345/heartrate_plot.png",
      activityGraph: "/static/test@gmail.com/7823456789012345/activity_plot.png",
      map: "/static/test@gmail.com/7823456789012345/map_plot.html"
    )
                                                  ]
    
    private let mockDiagramData: DiagramDataResponse = DiagramDataResponse(
        workoutKey: "7823456789012345",
        data: [
            DiagramDataPoint(
                time_numeric: 0,
                heartRate: 72,
                speed_kmh: 0.0,
                distanceMeters: 0,
                steps: 0,
                elevation: 45.2,
                latitude: 55.7558,
                longitude: 37.6173,
                temperatureCelsius: 12.5,
                currentLayer: 0,
                currentSubLayer: 0,
                currentTimestamp: "2025-11-25 09:30:00"
            ),
            DiagramDataPoint(
                time_numeric: 5,
                heartRate: 95,
                speed_kmh: 8.5,
                distanceMeters: 708,
                steps: 850,
                elevation: 47.1,
                latitude: 55.7565,
                longitude: 37.6180,
                temperatureCelsius: 12.8,
                currentLayer: 1,
                currentSubLayer: 2,
                currentTimestamp: "2025-11-25 09:35:00"
            )
        ],
        states: []
    )
    
    // MARK: - Protocol Implementation
    
    func fetchWorkouts(email: String, from date: Date) async throws -> [Workout] {
        try await simulateDelay()
        if shouldFail {
            throw NetworkError.networkError(NSError(domain: "Mock", code: -1))
        }
        return mockWorkouts
    }
    
    func fetchMetadata(for workoutId: String, email: String) async throws -> WorkoutDetails {
        try await simulateDelay()
        if shouldFail {
            throw NetworkError.networkError(NSError(domain: "Mock", code: -1))
        }
        return mockMetadata.first(where: { $0.id == workoutId }) ?? WorkoutDetails(
            workoutKey: "7823456789012346",
            workoutActivityType: .walkingRunning,
            workoutStartDate: "2025-11-25 18:00:00",
            distance: "0.00",
            duration: "3600.00",
            maxLayer: 1,
            maxSubLayer: 8,
            avg_humidity: "45.00",
            avg_temp: "22.50",
            comment: "Вечерняя йога для расслабления",
            photoBefore: nil,
            photoAfter: nil,
            heartRateGraph: "/static/test@gmail.com/7823456789012345/heartrate_plot.png",
            activityGraph: "/static/test@gmail.com/7823456789012345/activity_plot.png",
            map: "/static/test@gmail.com/7823456789012345/map_plot.html"
          )
    }
    
    func fetchAllMetadata(email: String) async throws -> [String: WorkoutDetails] {
        try await simulateDelay()
        if shouldFail {
            throw NetworkError.networkError(NSError(domain: "Mock", code: -1))
        }
        return [mockMetadata.first!.workoutKey: mockMetadata.first!]
    }
    
    func fetchDiagramData(for workoutId: String, email: String) async throws -> DiagramDataResponse {
        try await simulateDelay()
        if shouldFail {
            throw NetworkError.networkError(NSError(domain: "Mock", code: -1))
        }
        return mockDiagramData
    }
    
    // MARK: - Helpers
    
    private func simulateDelay() async throws {
        try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
    }
}
