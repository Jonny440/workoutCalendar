//
//  WorkoutModel.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//

import Foundation

// MARK: - Workout Activity Type
enum WorkoutActivityType: String, Codable, CaseIterable {
    case walkingRunning = "Walking/Running"
    case yoga = "Yoga"
    case water = "Water"
    case cycling = "Cycling"
    case strength = "Strength"
    
    var displayName: String {
        switch self {
        case .walkingRunning: return "Бег/Ходьба"
        case .yoga: return "Йога"
        case .water: return "Плавание"
        case .cycling: return "Велоспорт"
        case .strength: return "Силовая"
        }
    }
    
    var icon: String {
        switch self {
        case .walkingRunning: return "figure.run"
        case .yoga: return "figure.mind.and.body"
        case .water: return "figure.pool.swim"
        case .cycling: return "bicycle"
        case .strength: return "dumbbell.fill"
        }
    }
    
    var color: String {
        switch self {
        case .walkingRunning: return "runningColor"
        case .yoga: return "yogaColor"
        case .water: return "waterColor"
        case .cycling: return "cyclingColor"
        case .strength: return "strengthColor"
        }
    }
}

// MARK: - Workout (для списка)
struct Workout: Codable, Identifiable, Hashable {
    let workoutKey: String
    let workoutActivityType: WorkoutActivityType
    let workoutStartDate: String
    
    var id: String { workoutKey }
    
    // Computed properties
    var startDate: Date? {
        DateFormatter.apiDateFormatter.date(from: workoutStartDate)
    }
    
    var formattedTime: String {
        guard let date = startDate else { return workoutStartDate }
        return DateFormatter.timeFormatter.string(from: date)
    }
    
    var formattedDate: String {
        guard let date = startDate else { return workoutStartDate }
        return DateFormatter.dateFormatter.string(from: date)
    }
}

// MARK: - Workout List Response
struct WorkoutListResponse: Codable {
    let description: String
    let data: [Workout]
}

// MARK: - Date Formatters Extension
extension DateFormatter {
    static let apiDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        return formatter
    }()
    
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    static let fullDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    static let apiRequestDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
}
