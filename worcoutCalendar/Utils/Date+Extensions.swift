//
//  Date+Extensions.swift
//  worcoutCalendar
//
//  Created by Z1 on 17.12.2025.
//

import Foundation

extension Date {
    
    // MARK: - Calendar Components
    
    var year: Int {
        Calendar.current.component(.year, from: self)
    }
    
    var month: Int {
        Calendar.current.component(.month, from: self)
    }
    
    var day: Int {
        Calendar.current.component(.day, from: self)
    }
    
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    var endOfDay: Date {
        Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: self) ?? self
    }
    
    var startOfMonth: Date {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components) ?? self
    }
    
    var endOfMonth: Date {
        guard let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: startOfMonth) else {
            return self
        }
        return Calendar.current.date(byAdding: .day, value: -1, to: nextMonth) ?? self
    }
    
    // MARK: - Navigation
    
    func adding(months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: self) ?? self
    }
    
    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    // MARK: - Comparison
    
    func isSameDay(as date: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: date)
    }
    
    func isSameMonth(as date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.component(.year, from: self) == calendar.component(.year, from: date) &&
               calendar.component(.month, from: self) == calendar.component(.month, from: date)
    }
    
    func isToday() -> Bool {
        isSameDay(as: Date())
    }
    
    // MARK: - Formatting
    
    func toAPIRequestFormat() -> String {
        DateFormatter.apiRequestDateFormatter.string(from: self)
    }
    
    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: self).capitalized
    }
    
    var weekdayShort: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: self).uppercased()
    }
    
    // MARK: - Calendar Helpers
    
    static func daysInMonth(for date: Date) -> Int {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: date) else {
            return 30
        }
        return range.count
    }
    
    static func firstWeekdayOfMonth(for date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: date)
        guard let firstDay = calendar.date(from: components) else {
            return 1
        }
        let weekday = calendar.component(.weekday, from: firstDay)
        // Преобразуем в формат понедельник = 1, воскресенье = 7
        return weekday == 1 ? 7 : weekday - 1
    }
    
    // MARK: - All Days in Month
    
    static func allDaysInMonth(for date: Date) -> [Date] {
        let calendar = Calendar.current
        let startOfMonth = date.startOfMonth
        let daysCount = daysInMonth(for: date)
        
        return (0..<daysCount).compactMap { day in
            calendar.date(byAdding: .day, value: day, to: startOfMonth)
        }
    }
}
