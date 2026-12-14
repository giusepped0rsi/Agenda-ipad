import Foundation

enum Cal {
    static let italian = Locale(identifier: "it_IT")

    static let calendar: Calendar = {
        var c = Calendar(identifier: .iso8601)
        c.locale = italian
        c.firstWeekday = 2
        c.timeZone = .current
        return c
    }()

    static func startOfWeek(_ date: Date) -> Date {
        let comps = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: comps) ?? calendar.startOfDay(for: date)
    }

    static func days(ofWeekStarting start: Date) -> [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    static func add(days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }

    static func add(months: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: months, to: date) ?? date
    }

    static func dayKey(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func weekKey(_ date: Date) -> String {
        let c = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return String(format: "%04d-W%02d", c.yearForWeekOfYear ?? 0, c.weekOfYear ?? 0)
    }

    static func weekNumber(_ date: Date) -> Int {
        calendar.component(.weekOfYear, from: date)
    }

    static func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    static func format(_ date: Date, _ template: String) -> String {
        let f = DateFormatter()
        f.locale = italian
        f.calendar = calendar
        f.setLocalizedDateFormatFromTemplate(template)
        return f.string(from: date)
    }

    static func weekRangeTitle(_ start: Date) -> String {
        let end = add(days: 6, to: start)
        let sameMonth = calendar.component(.month, from: start) == calendar.component(.month, from: end)
        let d1 = calendar.component(.day, from: start)
        if sameMonth {
            return "\(d1)–\(format(end, "d MMMM yyyy"))"
        }
        return "\(format(start, "d MMM"))–\(format(end, "d MMM yyyy"))"
    }

    /// Lettere dei giorni come nell'agenda cartacea
    static let dayLetters = ["L", "MA", "ME", "G", "V", "S", "D"]
    static let gridLetters = ["L", "M", "M", "G", "V", "S", "D"]

    // MARK: Festività italiane

    static func isHoliday(_ date: Date) -> Bool {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        guard let y = c.year, let m = c.month, let d = c.day else { return false }
        let fixed: Set<String> = ["1-1", "1-6", "4-25", "5-1", "6-2", "8-15", "11-1", "12-8", "12-25", "12-26"]
        if fixed.contains("\(m)-\(d)") { return true }
        if let easter = easterSunday(year: y) {
            let monday = add(days: 1, to: easter)
            if calendar.isDate(date, inSameDayAs: easter) || calendar.isDate(date, inSameDayAs: monday) { return true }
        }
        return false
    }

    static func easterSunday(year y: Int) -> Date? {
        let a = y % 19, b = y / 100, c = y % 100
        let d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4, k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return calendar.date(from: DateComponents(year: y, month: month, day: day))
    }
}
