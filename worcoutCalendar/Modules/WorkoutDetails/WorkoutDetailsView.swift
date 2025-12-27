//
//  WorkoutDetailsView.swift
//  worcoutCalendar
//
//  Created by Z1 on 20.12.2025.
//


import SwiftUI

// MARK: - Workout Details View
struct WorkoutDetailsView: View {
    @EnvironmentObject var coordinator: Coordinator
    @StateObject private var viewModel: WorkoutDetailsViewModel
    
    let workoutId: String
    
    init(workoutId: String, networkManager: NetworkManagerProtocol, userEmail: String) {
        self.workoutId = workoutId
        _viewModel = StateObject(wrappedValue: WorkoutDetailsViewModel(
            workoutId: workoutId,
            networkManager: networkManager,
            userEmail: userEmail
        ))
    }
    
    var body: some View {
        Group {
            switch viewModel.state {
            case .idle:
                Color.clear
                    .onAppear {
                        viewModel.loadWorkoutDetails()
                    }
                
            case .loading:
                loadingView
                
            case .loaded(let details):
                detailsContent(details: details)
                
            case .error(let message):
                errorView(message: message)
            }
        }
        .navigationTitle("Детали тренировки")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView()
                .scaleEffect(1.2)
            Spacer()
        }
    }
    
    // MARK: - Error View
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 64))
                .foregroundColor(.orange)
            
            Text("Ошибка")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Попробовать снова") {
                viewModel.loadWorkoutDetails()
            }
            .buttonStyle(.bordered)
            .padding(.top)
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Details Content
    private func detailsContent(details: WorkoutDetails) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                // Заголовок с типом тренировки
                headerSection(details: details)
                
                // Основные метрики
                metricsSection(details: details)
                
                // Комментарий
                if let comment = details.comment, !comment.isEmpty {
                    commentSection(comment: comment)
                }
                
                // Кнопка диаграммы
                diagramButton
                
                // Дополнительная информация
                additionalInfoSection(details: details)
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }
    
    // MARK: - Header Section
    private func headerSection(details: WorkoutDetails) -> some View {
        VStack(spacing: 12) {
            // Иконка типа тренировки
            Image(systemName: iconName(for: details.workoutActivityType))
                .font(.system(size: 48))
                .foregroundColor(.white)
                .frame(width: 80, height: 80)
                .background(
                    Circle()
                        .fill(iconColor(for: details.workoutActivityType))
                )
            
            // Название типа тренировки
            Text(workoutTypeName(for: details.workoutActivityType))
                .font(.title)
                .fontWeight(.bold)
            
            // Дата и время
            Text(formattedDateTime(details.workoutStartDate))
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Metrics Section
    private func metricsSection(details: WorkoutDetails) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Дистанция
                if let distance = details.distance, let distanceValue = Double(distance), distanceValue > 0 {
                    MetricCard(
                        icon: "figure.run",
                        title: "Дистанция",
                        value: formatDistance(distanceValue),
                        color: .blue
                    )
                }
                
                // Длительность
                if let duration = details.duration, let durationValue = Double(duration) {
                    MetricCard(
                        icon: "timer",
                        title: "Длительность",
                        value: formatDuration(durationValue),
                        color: .green
                    )
                }
            }
            
            HStack(spacing: 16) {
                // Температура
                if let temp = details.avg_temp, let tempValue = Double(temp) {
                    MetricCard(
                        icon: "thermometer",
                        title: "Температура",
                        value: String(format: "%.1f°C", tempValue),
                        color: .orange
                    )
                }
                
                // Влажность
                if let humidity = details.avg_humidity, let humidityValue = Double(humidity) {
                    MetricCard(
                        icon: "humidity",
                        title: "Влажность",
                        value: String(format: "%.0f%%", humidityValue),
                        color: .cyan
                    )
                }
            }
        }
    }
    
    // MARK: - Comment Section
    private func commentSection(comment: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "text.bubble")
                    .foregroundColor(.secondary)
                Text("Комментарий")
                    .font(.headline)
                Spacer()
            }
            
            Text(comment)
                .font(.body)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Diagram Button
    private var diagramButton: some View {
        Button {
            coordinator.showDiagram(workoutId: workoutId)
        } label: {
            HStack {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 20))
                Text("Посмотреть диаграммы")
                    .font(.headline)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding()
            .background(Color.blue)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Additional Info Section
    private func additionalInfoSection(details: WorkoutDetails) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Дополнительная информация")
                .font(.headline)
                .padding(.horizontal)
            
            VStack(spacing: 0) {
                InfoRow(label: "Максимальный слой", value: "\(details.maxLayer)")
                Divider().padding(.leading)
                InfoRow(label: "Максимальный подслой", value: "\(details.maxSubLayer)")
            }
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    
    private func iconName(for type: WorkoutActivityType) -> String {
        switch type {
        case .walkingRunning: return "figure.run"
        case .yoga: return "figure.yoga"
        case .cycling: return "figure.outdoor.cycle"
        case .swimming: return "figure.pool.swim"
        case .skiing: return "figure.skiing.downhill"
        case .basketball: return "basketball.fill"
        case .football: return "sportscourt.fill"
        case .strength: return "dumbbell.fill"
        case .hiking: return "figure.hiking"
        case .other: return "figure.mixed.cardio"
        }
    }
    
    private func iconColor(for type: WorkoutActivityType) -> Color {
        switch type {
        case .walkingRunning: return .green
        case .yoga: return .purple
        case .cycling: return .orange
        case .swimming: return .blue
        case .skiing: return .cyan
        case .basketball: return .orange
        case .football: return .green
        case .strength: return .red
        case .hiking: return .brown
        case .other: return .gray
        }
    }
    
    private func workoutTypeName(for type: WorkoutActivityType) -> String {
        switch type {
        case .walkingRunning: return "Бег"
        case .yoga: return "Йога"
        case .cycling: return "Велосипед"
        case .swimming: return "Плавание"
        case .skiing: return "Лыжи"
        case .basketball: return "Баскетбол"
        case .football: return "Футбол"
        case .strength: return "Силовая"
        case .hiking: return "Поход"
        case .other: return "Другое"
        }
    }
    
    private func formattedDateTime(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        guard let date = formatter.date(from: dateString) else {
            return dateString
        }
        
        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "ru_RU")
        outputFormatter.dateFormat = "d MMMM yyyy, HH:mm"
        return outputFormatter.string(from: date)
    }
    
    private func formatDistance(_ meters: Double) -> String {
        if meters >= 1000 {
            return String(format: "%.2f км", meters / 1000)
        } else {
            return String(format: "%.0f м", meters)
        }
    }
    
    private func formatDuration(_ seconds: Double) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%d:%02d", minutes, secs)
        }
    }
}

// MARK: - Metric Card
struct MetricCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

// MARK: - Workout Details ViewModel
final class WorkoutDetailsViewModel: ObservableObject {
    @Published var state: LoadingState<WorkoutDetails> = .idle
    
    let workoutId: String
    let networkManager: NetworkManagerProtocol
    let userEmail: String
    
    init(workoutId: String, networkManager: NetworkManagerProtocol, userEmail: String) {
        self.workoutId = workoutId
        self.networkManager = networkManager
        self.userEmail = userEmail
    }
    
    func loadWorkoutDetails() {
        state = .loading
        
        Task {
            do {
                let details = try await networkManager.fetchMetadata(for: workoutId, email: userEmail)
                
                await MainActor.run {
                    state = .loaded(details)
                }
            } catch {
                await MainActor.run {
                    state = .error(error.localizedDescription)
                }
            }
        }
    }
}

// MARK: - Preview
#Preview("Loaded") {
    NavigationStack {
        WorkoutDetailsView(
            workoutId: "7823456789012345",
            networkManager: MockNetworkManager(),
            userEmail: "test@gmail.com"
        )
        .environmentObject(Coordinator(networkManager: MockNetworkManager()))
    }
}

#Preview("Error") {
    NavigationStack {
        WorkoutDetailsView(
            workoutId: "7823456789012345",
            networkManager: {
                let mock = MockNetworkManager()
                mock.shouldFail = true
                return mock
            }(),
            userEmail: "test@gmail.com"
        )
        .environmentObject(Coordinator(networkManager: MockNetworkManager()))
    }