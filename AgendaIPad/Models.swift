import Foundation

struct AgendaEvent: Codable, Identifiable, Hashable {
    var id = UUID()
    /// Minuti dalla mezzanotte (es. 10:30 = 630)
    var minutes: Int = 9 * 60
    var title: String = ""
    var colorIndex: Int = 0

    var timeString: String {
        String(format: "%02d:%02d", minutes / 60, minutes % 60)
    }
}

struct DayEntry: Codable, Hashable {
    var text: String = ""
    var drawing: Data = Data()
    var events: [AgendaEvent] = []
}

struct WeekPoints: Codable, Hashable {
    static let count = 12
    var items: [String] = Array(repeating: "", count: WeekPoints.count)
    var drawing: Data = Data()
}

struct AgendaData: Codable {
    var days: [String: DayEntry] = [:]
    var weeks: [String: WeekPoints] = [:]
}

enum InputMode: String, CaseIterable, Identifiable {
    case pen = "Penna"
    case keyboard = "Tastiera"
    var id: String { rawValue }
}
