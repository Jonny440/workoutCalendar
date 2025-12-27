//
//  APIEndpoint.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//


import Foundation

// MARK: - API Endpoint
enum APIEndpoint {
    case listWorkouts(email: String, lastDate: String)
    case metadata(workoutId: String, email: String)
    case diagramData(workoutId: String, email: String)
    
    // Для имитации реального API
    var path: String {
        switch self {
        case .listWorkouts:
            return Constants.API.Endpoints.listWorkouts
        case .metadata:
            return Constants.API.Endpoints.metadata
        case .diagramData:
            return Constants.API.Endpoints.diagramData
        }
    }
    
    var queryItems: [URLQueryItem] {
        switch self {
        case .listWorkouts(let email, let lastDate):
            return [
                URLQueryItem(name: "email", value: email),
                URLQueryItem(name: "lastDate", value: lastDate)
            ]
        case .metadata(let workoutId, let email):
            return [
                URLQueryItem(name: "workoutId", value: workoutId),
                URLQueryItem(name: "email", value: email)
            ]
        case .diagramData(let workoutId, let email):
            return [
                URLQueryItem(name: "workoutId", value: workoutId),
                URLQueryItem(name: "email", value: email)
            ]
        }
    }
    
    // Для мока - имя файла
    var mockFileName: String {
        switch self {
        case .listWorkouts:
            return Constants.MockData.listWorkoutsFileName
        case .metadata:
            return Constants.MockData.metadataFileName
        case .diagramData:
            return Constants.MockData.diagramDataFileName
        }
    }
    
    // Создание полного URL (для будущего)
    func createURL() -> URL? {
        var components = URLComponents(string: Constants.API.baseURL + path)
        components?.queryItems = queryItems
        return components?.url
    }
}