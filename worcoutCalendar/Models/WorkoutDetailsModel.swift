//
//  WorkoutDetailsModel.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//

import Foundation

// MARK: - Workout Details
struct WorkoutDetails: Codable, Identifiable, Hashable {
    let workoutKey: String
    let workoutActivityType: WorkoutActivityType
    let workoutStartDate: String
    let distance: String
    let duration: String
    let maxLayer: Int
    let maxSubLayer: Int
    let avg_humidity: String
    let avg_temp: String
    let comment: String?
    let photoBefore: String?
    let photoAfter: String?
    let heartRateGraph: String?
    let activityGraph: String?
    let map: String?
    
    var id: String { workoutKey }
    
    // MARK: - Computed Properties
    
    var startDate: Date? {
        DateFormatter.apiDateFormatter.date(from: workoutStartDate)
    }
    
    var formattedTime: String {
        guard let date = startDate else { return workoutStartDate }
        return DateFormatter.timeFormatter.string(from: date)
    }
    
    var formattedDate: String {
        guard let date = startDate else { return workoutStartDate }
        return DateFormatter.fullDateFormatter.string(from: date)
    }
    
    var distanceInKm: Double {
        guard let dist = Double(distance) else { return 0 }
        return dist / 1000.0
    }
    
    var formattedDistance: String {
        let km = distanceInKm
        if km == 0 { return "—" }
        return String(format: "%.2f км", km)
    }
    
    var durationInSeconds: Double {
        Double(duration) ?? 0
    }
    
    var formattedDuration: String {
        let seconds = durationInSeconds
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%d:%02d", minutes, secs)
        }
    }
    
    var avgTemperature: Double {
        Double(avg_temp) ?? 0
    }
    
    var formattedTemperature: String {
        String(format: "%.1f°C", avgTemperature)
    }
    
    var avgHumidity: Double {
        Double(avg_humidity) ?? 0
    }
    
    var formattedHumidity: String {
        String(format: "%.0f%%", avgHumidity)
    }
    
    var averageSpeed: Double {
        guard durationInSeconds > 0, distanceInKm > 0 else { return 0 }
        return (distanceInKm / durationInSeconds) * 3600 // км/ч
    }
    
    var formattedAverageSpeed: String {
        guard averageSpeed > 0 else { return "—" }
        return String(format: "%.2f км/ч", averageSpeed)
    }
    
    var hasPhotos: Bool {
        photoBefore != nil || photoAfter != nil
    }
    
    var hasMap: Bool {
        map != nil
    }
    
    var hasGraphs: Bool {
        heartRateGraph != nil || activityGraph != nil
    }
}

// MARK: - Metadata Response
struct WorkoutDetailsResponse: Codable {
    let description: String
    let workouts: [String: WorkoutDetails]
    
    func getMetadata(for workoutKey: String) -> WorkoutDetails? {
        workouts[workoutKey]
    }
}
