//
//  DiagramModel.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//

import Foundation

// MARK: - Diagram Data Point
struct DiagramDataPoint: Codable, Identifiable, Hashable {
    let time_numeric: Double
    let heartRate: Int?
    let speed_kmh: Double?
    let distanceMeters: Int?
    let steps: Int?
    let elevation: Double?
    let latitude: Double?
    let longitude: Double?
    let temperatureCelsius: Double?
    let currentLayer: Int?
    let currentSubLayer: Int?
    let currentTimestamp: String?
    
    var id: String {
        "\(time_numeric)-\(currentTimestamp ?? "")"
    }
    
    // MARK: - Computed Properties
    
    var timeInMinutes: Double {
        time_numeric
    }
    
    var formattedTime: String {
        let minutes = Int(time_numeric)
        let seconds = Int((time_numeric - Double(minutes)) * 60)
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var hasGPSData: Bool {
        latitude != nil && longitude != nil
    }
    
    var coordinate: (lat: Double, lon: Double)? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return (lat, lon)
    }
    
    var formattedSpeed: String? {
        guard let speed = speed_kmh else { return nil }
        return String(format: "%.1f км/ч", speed)
    }
    
    var formattedHeartRate: String? {
        guard let hr = heartRate else { return nil }
        return "\(hr) bpm"
    }
    
    var formattedElevation: String? {
        guard let elev = elevation else { return nil }
        return String(format: "%.1f м", elev)
    }
    
    var formattedTemperature: String? {
        guard let temp = temperatureCelsius else { return nil }
        return String(format: "%.1f°C", temp)
    }
}

// MARK: - Diagram Data Response
struct DiagramDataResponse: Codable {
    let workoutKey: String
    let data: [DiagramDataPoint]
    let states: [String] // Пока не используется, но может понадобиться
    
    // MARK: - Computed Properties
    
    var heartRateData: [DiagramDataPoint] {
        data.filter { $0.heartRate != nil }
    }
    
    var speedData: [DiagramDataPoint] {
        data.filter { $0.speed_kmh != nil }
    }
    
    var gpsData: [DiagramDataPoint] {
        data.filter { $0.hasGPSData }
    }
    
    var elevationData: [DiagramDataPoint] {
        data.filter { $0.elevation != nil }
    }
    
    var maxHeartRate: Int? {
        heartRateData.compactMap { $0.heartRate }.max()
    }
    
    var minHeartRate: Int? {
        heartRateData.compactMap { $0.heartRate }.min()
    }
    
    var avgHeartRate: Double? {
        let rates = heartRateData.compactMap { $0.heartRate }
        guard !rates.isEmpty else { return nil }
        return Double(rates.reduce(0, +)) / Double(rates.count)
    }
    
    var maxSpeed: Double? {
        speedData.compactMap { $0.speed_kmh }.max()
    }
    
    var avgSpeed: Double? {
        let speeds = speedData.compactMap { $0.speed_kmh }
        guard !speeds.isEmpty else { return nil }
        return speeds.reduce(0, +) / Double(speeds.count)
    }
}

// MARK: - Full Diagram Response (для загрузки всех данных)
struct FullDiagramResponse: Codable {
    let description: String
    let workouts: [String: DiagramDataResponse]
    
    func getDiagramData(for workoutKey: String) -> DiagramDataResponse? {
        workouts[workoutKey]
    }
}
