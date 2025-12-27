import SwiftUI

// MARK: - Calendar View
struct CalendarView: View {
    @EnvironmentObject var coordinator: Coordinator
    @StateObject private var viewModel = CalendarViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header с названием месяца
            headerView
            
            // Дни недели
            weekdayHeaderView
            
            // Календарная сетка
            ScrollView {
                LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                    ForEach(viewModel.months, id: \.self) { month in
                        Section {
                            monthGridView(for: month)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Календарь")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            Text(viewModel.currentVisibleMonth)
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Color(uiColor: .systemBackground))
    }
    
    // MARK: - Weekday Header
    private var weekdayHeaderView: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.weekdaySymbols, id: \.self) { weekday in
                Text(weekday)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color(uiColor: .systemBackground))
    }
    
    // MARK: - Month Grid
    private func monthGridView(for month: Date) -> some View {
        let days = viewModel.daysInMonth(month)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
        
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(days, id: \.self) { day in
                if let day = day {
                    dayCell(for: day)
                        .onAppear {
                            viewModel.updateVisibleMonth(for: day)
                        }
                } else {
                    Color.clear
                        .frame(height: 44)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
    
    // MARK: - Day Cell
    private func dayCell(for date: Date) -> some View {
        let isToday = viewModel.isToday(date)
        let hasWorkout = viewModel.hasWorkout(on: date)
        
        return Button {
            coordinator.showWorkoutList(for: date)
        } label: {
            VStack(spacing: 4) {
                Text(viewModel.dayNumber(from: date))
                    .font(.system(size: 20, weight: isToday ? .semibold : .regular))
                    .foregroundColor(isToday ? .white : .primary)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(isToday ? Color.blue : Color.clear)
                    )
                
                // Индикатор тренировки
                if hasWorkout {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 4, height: 4)
                } else {
                    Color.clear
                        .frame(width: 4, height: 4)
                }
            }
            .frame(height: 44)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Calendar ViewModel
final class CalendarViewModel: ObservableObject {
    @Published var currentVisibleMonth: String = ""
    @Published var months: [Date] = []
    
    let weekdaySymbols = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    
    private let calendar = Calendar.current
    private var workoutDates: Set<Date> = [] // TODO: загружать из сети
    
    init() {
        generateMonths()
        updateCurrentMonth()
        loadMockWorkoutDates()
    }
    
    // MARK: - Data Loading
    
    private func loadMockWorkoutDates() {
        // TODO: Заменить на реальную загрузку из NetworkManager
        let today = Date()
        workoutDates = [
            today,
            calendar.date(byAdding: .day, value: -2, to: today)!,
            calendar.date(byAdding: .day, value: 3, to: today)!,
            calendar.date(byAdding: .day, value: -7, to: today)!
        ].map { calendar.startOfDay(for: $0) }.reduce(into: Set<Date>()) { $0.insert($1) }
    }
    
    // MARK: - Month Generation
    
    private func generateMonths() {
        let today = Date()
        var monthsList: [Date] = []
        
        // Генерируем 12 месяцев: 6 назад + текущий + 5 вперёд
        for offset in -6...5 {
            if let month = calendar.date(byAdding: .month, value: offset, to: today) {
                monthsList.append(calendar.startOfMonth(for: month))
            }
        }
        
        months = monthsList
    }
    
    private func updateCurrentMonth() {
        let today = Date()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        currentVisibleMonth = formatter.string(from: today).capitalized
    }
    
    // MARK: - Days in Month
    
    func daysInMonth(_ month: Date) -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: month),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        
        let monthStart = monthInterval.start
        let monthEnd = monthInterval.end
        
        var days: [Date?] = []
        var currentDate = monthFirstWeek.start
        
        // Смещаем начало недели на понедельник
        let weekday = calendar.component(.weekday, from: currentDate)
        let daysToMonday = (weekday == 1) ? 6 : weekday - 2
        currentDate = calendar.date(byAdding: .day, value: -daysToMonday, to: currentDate)!
        
        while currentDate < monthEnd {
            if currentDate >= monthStart && currentDate < monthEnd {
                days.append(currentDate)
            } else {
                days.append(nil)
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        // Дополняем до полных недель
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    // MARK: - Helper Methods
    
    func updateVisibleMonth(for date: Date) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        let monthString = formatter.string(from: date).capitalized
        
        if monthString != currentVisibleMonth {
            currentVisibleMonth = monthString
        }
    }
    
    func dayNumber(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }
    
    func hasWorkout(on date: Date) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        return workoutDates.contains(dayStart)
    }
}

// MARK: - Calendar Extension
private extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components)!
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        CalendarView()
            .environmentObject(Coordinator(networkManager: MockNetworkManager()))
    }
}