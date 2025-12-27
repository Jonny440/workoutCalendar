//
//  NetworkError.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//


import Foundation

// MARK: - Network Error
enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(Int)
    case networkError(Error)
    case fileNotFound(String)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL запроса"
        case .noData:
            return "Нет данных от сервера"
        case .decodingError(let error):
            return "Ошибка парсинга данных: \(error.localizedDescription)"
        case .serverError(let code):
            return "Ошибка сервера: \(code)"
        case .networkError(let error):
            return "Ошибка сети: \(error.localizedDescription)"
        case .fileNotFound(let fileName):
            return "Файл не найден: \(fileName).json"
        case .unknown:
            return "Неизвестная ошибка"
        }
    }
}