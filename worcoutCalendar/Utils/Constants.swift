//
//  Constants.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//

import SwiftUI

// MARK: - App Constants
struct Constants {
    
    // MARK: - API
    struct API {
        static let baseURL = "https://api.example.com" // Замени на реальный URL
        static let testEmail = "test@gmail.com"
        
        struct Endpoints {
            static let listWorkouts = "/list_workouts"
            static let metadata = "/metadata"
            static let diagramData = "/get_diagram_data"
        }
    }
    
    // MARK: - Mock Data (для разработки)
    struct MockData {
        static let useLocalJSON = true // true = используем локальные файлы
        static let listWorkoutsFileName = "list_workouts"
        static let metadataFileName = "metadata"
        static let diagramDataFileName = "diagram_data"
    }
    
    // MARK: - UI
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
        static let smallPadding: CGFloat = 8
        static let spacing: CGFloat = 12
        
        struct Animation {
            static let defaultDuration: Double = 0.3
            static let springResponse: Double = 0.5
            static let springDampingFraction: Double = 0.7
        }
    }
    
    // MARK: - Colors
    struct Colors {
        // Workout Type Colors
        static let runningColor = Color(red: 0.2, green: 0.6, blue: 1.0) // Синий
        static let yogaColor = Color(red: 0.8, green: 0.4, blue: 0.9) // Фиолетовый
        static let waterColor = Color(red: 0.0, green: 0.7, blue: 0.9) // Голубой
        static let cyclingColor = Color(red: 1.0, green: 0.6, blue: 0.0) // Оранжевый
        static let strengthColor = Color(red: 0.9, green: 0.3, blue: 0.3) // Красный
        
        // UI Colors
        static let background = Color(.systemBackground)
        static let secondaryBackground = Color(.secondarySystemBackground)
        static let tertiaryBackground = Color(.tertiarySystemBackground)
        static let label = Color(.label)
        static let secondaryLabel = Color(.secondaryLabel)
        static let separator = Color(.separator)
        
        // Custom
        static let cardBackground = Color(.systemBackground)
        static let cardShadow = Color.black.opacity(0.1)
    }
    
    // MARK: - Calendar
    struct Calendar {
        static let weekdaySymbols = ["ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ", "ВС"]
        static let cellSize: CGFloat = 44
        static let cellSpacing: CGFloat = 8
    }
    
    // MARK: - Workout Details
    struct WorkoutDetails {
        static let imageHeight: CGFloat = 200
        static let chartHeight: CGFloat = 250
        static let mapHeight: CGFloat = 300
    }
}

// MARK: - Color Extension для asset colors
extension Color {
    static func workoutColor(for type: WorkoutActivityType) -> Color {
        switch type {
        case .walkingRunning: return Constants.Colors.runningColor
        case .yoga: return Constants.Colors.yogaColor
        case .water: return Constants.Colors.waterColor
        case .cycling: return Constants.Colors.cyclingColor
        case .strength: return Constants.Colors.strengthColor
        }
    }
}

// MARK: - SF Symbols
extension Constants {
    struct Icons {
        static let calendar = "calendar"
        static let chevronLeft = "chevron.left"
        static let chevronRight = "chevron.right"
        static let close = "xmark"
        static let photo = "photo"
        static let chart = "chart.xyaxis.line"
        static let map = "map"
        static let heart = "heart.fill"
        static let flame = "flame.fill"
        static let timer = "timer"
        static let ruler = "ruler"
        static let thermometer = "thermometer"
        static let humidity = "humidity"
    }
}
