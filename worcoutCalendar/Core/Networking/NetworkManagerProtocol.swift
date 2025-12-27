import Foundation

// MARK: - Network Manager Protocol
protocol NetworkManagerProtocol {
    func fetchWorkouts(email: String, from date: Date) async throws -> [Workout]
    func fetchMetadata(for workoutId: String, email: String) async throws -> WorkoutDetails
    func fetchAllMetadata(email: String) async throws -> [String: WorkoutDetails]
    func fetchDiagramData(for workoutId: String, email: String) async throws -> DiagramDataResponse
}

// MARK: - Network Manager
final class NetworkManager: NetworkManagerProtocol {
    
    static let shared = NetworkManager()
    
    private init() {}
    
    // MARK: - Fetch Workouts List
    func fetchWorkouts(email: String, from date: Date) async throws -> [Workout] {
        if Constants.MockData.useLocalJSON {
            // Загружаем из локального файла
            return try await loadMockWorkouts()
        } else {
            // Реальный API запрос (для будущего)
            let endpoint = APIEndpoint.listWorkouts(
                email: email,
                lastDate: date.toAPIRequestFormat()
            )
            return try await performRequest(endpoint: endpoint)
        }
    }
    
    // MARK: - Fetch Single Metadata
    func fetchMetadata(for workoutId: String, email: String) async throws -> WorkoutDetails {
        if Constants.MockData.useLocalJSON {
            // Загружаем из локального файла
            let allMetadata = try await loadMockMetadata()
            guard let metadata = allMetadata[workoutId] else {
                throw NetworkError.noData
            }
            return metadata
        } else {
            // Реальный API запрос (для будущего)
            let endpoint = APIEndpoint.metadata(workoutId: workoutId, email: email)
            return try await performRequest(endpoint: endpoint)
        }
    }
    
    // MARK: - Fetch All Metadata
    func fetchAllMetadata(email: String) async throws -> [String: WorkoutDetails] {
        if Constants.MockData.useLocalJSON {
            return try await loadMockMetadata()
        } else {
            // Для реального API нужно будет делать запросы для каждой тренировки
            throw NetworkError.unknown
        }
    }
    
    // MARK: - Fetch Diagram Data
    func fetchDiagramData(for workoutId: String, email: String) async throws -> DiagramDataResponse {
        if Constants.MockData.useLocalJSON {
            let allData = try await loadMockDiagramData()
            guard let data = allData[workoutId] else {
                throw NetworkError.noData
            }
            return data
        } else {
            let endpoint = APIEndpoint.diagramData(workoutId: workoutId, email: email)
            return try await performRequest(endpoint: endpoint)
        }
    }
    
    // MARK: - Generic Request (для будущего API)
    private func performRequest<T: Decodable>(endpoint: APIEndpoint) async throws -> T {
        guard let url = endpoint.createURL() else {
            throw NetworkError.invalidURL
        }
        
        // Имитация задержки сети
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 секунды
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
        
        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            return decoded
        } catch {
            throw NetworkError.decodingError(error)
        }
    }
    
    // MARK: - Mock Data Loading
    
    private func loadMockWorkouts() async throws -> [Workout] {
        // Имитация задержки сети
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 секунды
        
        let response: WorkoutListResponse = try loadJSONFromBundle(
            fileName: Constants.MockData.listWorkoutsFileName
        )
        return response.data
    }
    
    private func loadMockMetadata() async throws -> [String: WorkoutDetails] {
        try await Task.sleep(nanoseconds: 300_000_000)
        
        let response: WorkoutDetailsResponse = try loadJSONFromBundle(
            fileName: Constants.MockData.metadataFileName
        )
        return response.workouts
    }
    
    private func loadMockDiagramData() async throws -> [String: DiagramDataResponse] {
        try await Task.sleep(nanoseconds: 300_000_000)
        
        let response: FullDiagramResponse = try loadJSONFromBundle(
            fileName: Constants.MockData.diagramDataFileName
        )
        return response.workouts
    }
    
    // MARK: - Load JSON from Bundle
    private func loadJSONFromBundle<T: Decodable>(fileName: String) throws -> T {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw NetworkError.fileNotFound(fileName)
        }
        
        let data = try Data(contentsOf: url)
        
        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            return decoded
        } catch {
            print("❌ Decoding error for \(fileName): \(error)")
            throw NetworkError.decodingError(error)
        }
    }
}

// MARK: - WorkoutDetailsResponse для парсинга metadata.json
struct WorkoutDetailsResponse: Codable {
    let description: String
    let workouts: [String: WorkoutDetails]
    
    func getMetadata(for workoutKey: String) -> WorkoutDetails? {
        workouts[workoutKey]
    }
}