import SwiftUI

// MARK: - Workout List View
struct WorkoutListView: View {
    @EnvironmentObject var coordinator: Coordinator
    @StateObject private var viewModel: WorkoutListViewModel
    
    let date: Date
    
    init(date: Date, networkManager: NetworkManagerProtocol, userEmail: String) {
        self.date = date
        _viewModel = StateObject(wrappedValue: WorkoutListViewModel(
            date: date,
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
                        viewModel.loadWorkouts()
                    }
                
            case .loading:
                loadingView
                
            case .loaded(let workouts):
                if workouts.isEmpty {
                    emptyStateView
                } else {
                    workoutListContent(workouts: workouts)
                }
                
            case .error(let message):
                errorView(message: message)
            }
        }
        .navigationTitle(viewModel.formattedDate)
        .navigationBarTitleDisplayMode(.large)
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
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "figure.run.circle")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("Нет тренировок")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("В этот день не было тренировок")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Spacer()
        }
        .padding()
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
                viewModel.loadWorkouts()
            }
            .buttonStyle(.bordered)
            .padding(.top)
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Workout List Content
    private func workoutListContent(workouts: [Workout]) -> some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(workouts, id: \.workoutKey) { workout in
                    WorkoutRowView(workout: workout)
                        .onTapGesture {
                            coordinator.showWorkoutDetails(workoutId: workout.workoutKey)
                        }
                }
            }
            .padding()
        }
    }
}

// MARK: - Workout Row View
struct WorkoutRowView: View {
    let workout: Workout
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка типа тренировки
            workoutIcon
                .frame(width: 48, height: 48)
                .background(iconBackgroundColor.opacity(0.15))
                .cornerRadius(12)
            
            // Информация о тренировке
            VStack(alignment: .leading, spacing: 4) {
                Text(workoutTypeName)
                    .font(.headline)
                
                Text(formattedTime)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Computed Properties
    
    private var workoutIcon: some View {
        Image(systemName: iconName)
            .font(.system(size: 24))
            .foregroundColor(iconBackgroundColor)
    }
    
    private var iconName: String {
        switch workout.workoutActivityType {
        case .walkingRunning:
            return "figure.run"
        case .yoga:
            return "figure.yoga"
        case .cycling:
            return "figure.outdoor.cycle"
        case .swimming:
            return "figure.pool.swim"
        case .skiing:
            return "figure.skiing.downhill"
        case .basketball:
            return "basketball.fill"
        case .football:
            return "sportscourt.fill"
        case .strength:
            return "dumbbell.fill"
        case .hiking:
            return "figure.hiking"
        case .other:
            return "figure.mixed.cardio"
        }
    }
    
    private var iconBackgroundColor: Color {
        switch workout.workoutActivityType {
        case .walkingRunning:
            return .green
        case .yoga:
            return .purple
        case .cycling:
            return .orange
        case .swimming:
            return .blue
        case .skiing:
            return .cyan
        case .basketball:
            return .orange
        case .football:
            return .green
        case .strength:
            return .red
        case .hiking:
            return .brown
        case .other:
            return .gray
        }
    }
    
    private var workoutTypeName: String {
        switch workout.workoutActivityType {
        case .walkingRunning:
            return "Бег"
        case .yoga:
            return "Йога"
        case .cycling:
            return "Велосипед"
        case .swimming:
            return "Плавание"
        case .skiing:
            return "Лыжи"
        case .basketball:
            return "Баскетбол"
        case .football:
            return "Футбол"
        case .strength:
            return "Силовая"
        case .hiking:
            return "Поход"
        case .other:
            return "Другое"
        }
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        guard let date = formatter.date(from: workout.workoutStartDate) else {
            return workout.workoutStartDate
        }
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        return timeFormatter.string(from: date)
    }
}

// MARK: - Workout List ViewModel
final class WorkoutListViewModel: ObservableObject {
    @Published var state: LoadingState<[Workout]> = .idle
    
    let date: Date
    let networkManager: NetworkManagerProtocol
    let userEmail: String
    
    private let calendar = Calendar.current
    
    init(date: Date, networkManager: NetworkManagerProtocol, userEmail: String) {
        self.date = date
        self.networkManager = networkManager
        self.userEmail = userEmail
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date).capitalized
    }
    
    func loadWorkouts() {
        state = .loading
        
        Task {
            do {
                let workouts = try await networkManager.fetchWorkouts(email: userEmail, from: date)
                
                // Фильтруем тренировки только для выбранной даты
                let filteredWorkouts = workouts.filter { workout in
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                    
                    guard let workoutDate = formatter.date(from: workout.workoutStartDate) else {
                        return false
                    }
                    
                    return calendar.isDate(workoutDate, inSameDayAs: date)
                }
                
                await MainActor.run {
                    state = .loaded(filteredWorkouts)
                }
            } catch {
                await MainActor.run {
                    state = .error(error.localizedDescription)
                }
            }
        }
    }
}

// MARK: - Loading State
enum LoadingState<T> {
    case idle
    case loading
    case loaded(T)
    case error(String)
}

// MARK: - Preview
#Preview("With Workouts") {
    NavigationStack {
        WorkoutListView(
            date: Date(),
            networkManager: MockNetworkManager(),
            userEmail: "test@gmail.com"
        )
        .environmentObject(Coordinator(networkManager: MockNetworkManager()))
    }
}

#Preview("Empty State") {
    NavigationStack {
        WorkoutListView(
            date: Date(),
            networkManager: {
                let mock = MockNetworkManager()
                mock.shouldFail = false
                return mock
            }(),
            userEmail: "test@gmail.com"
        )
        .environmentObject(Coordinator(networkManager: MockNetworkManager()))
    }
}

#Preview("Error State") {
    NavigationStack {
        WorkoutListView(
            date: Date(),
            networkManager: {
                let mock = MockNetworkManager()
                mock.shouldFail = true
                return mock
            }(),
            userEmail: "test@gmail.com"
        )
        .environmentObject(Coordinator(networkManager: MockNetworkManager()))
    }
}