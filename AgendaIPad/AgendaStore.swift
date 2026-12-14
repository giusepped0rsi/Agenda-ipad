import Foundation
import Observation

@Observable
final class AgendaStore {
    private(set) var data = AgendaData()
    var weekStart: Date = Cal.startOfWeek(Date())
    var inputMode: InputMode = .pen
    /// Cambia quando i dati vengono sostituiti in blocco: forza il ricaricamento dei disegni.
    private(set) var revision = 0

    @ObservationIgnored private var saveTask: Task<Void, Never>?

    static var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("agenda.json")
    }

    init() {
        load()
    }

    // MARK: Navigazione

    var weekDays: [Date] { Cal.days(ofWeekStarting: weekStart) }

    func goToWeek(offset: Int) {
        weekStart = Cal.add(days: 7 * offset, to: weekStart)
    }

    func goToToday() {
        weekStart = Cal.startOfWeek(Date())
    }

    func goToWeek(containing date: Date) {
        weekStart = Cal.startOfWeek(date)
    }

    // MARK: Giorni

    func day(_ date: Date) -> DayEntry {
        data.days[Cal.dayKey(date)] ?? DayEntry()
    }

    func setText(_ text: String, for date: Date) {
        update(date) { $0.text = text }
    }

    func setDrawing(_ drawing: Data, for date: Date) {
        update(date) { $0.drawing = drawing }
    }

    func saveEvent(_ event: AgendaEvent, for date: Date) {
        update(date) { entry in
            if let i = entry.events.firstIndex(where: { $0.id == event.id }) {
                entry.events[i] = event
            } else {
                entry.events.append(event)
            }
            entry.events.sort { $0.minutes < $1.minutes }
        }
    }

    func deleteEvent(_ event: AgendaEvent, for date: Date) {
        update(date) { $0.events.removeAll { $0.id == event.id } }
    }

    func hasEvents(_ date: Date) -> Bool {
        !(data.days[Cal.dayKey(date)]?.events.isEmpty ?? true)
    }

    private func update(_ date: Date, _ change: (inout DayEntry) -> Void) {
        let key = Cal.dayKey(date)
        var entry = data.days[key] ?? DayEntry()
        change(&entry)
        data.days[key] = entry
        scheduleSave()
    }

    // MARK: Punti della settimana

    var points: WeekPoints {
        data.weeks[Cal.weekKey(weekStart)] ?? WeekPoints()
    }

    func setPoint(_ text: String, at index: Int) {
        updatePoints { p in
            while p.items.count < WeekPoints.count { p.items.append("") }
            p.items[index] = text
        }
    }

    func setPointsDrawing(_ drawing: Data) {
        updatePoints { $0.drawing = drawing }
    }

    /// Copia i punti (testo e disegno) dalla settimana precedente
    func copyPreviousPoints() {
        let prevKey = Cal.weekKey(Cal.add(days: -7, to: weekStart))
        guard let prev = data.weeks[prevKey] else { return }
        data.weeks[Cal.weekKey(weekStart)] = prev
        revision += 1
        scheduleSave()
    }

    private func updatePoints(_ change: (inout WeekPoints) -> Void) {
        let key = Cal.weekKey(weekStart)
        var p = data.weeks[key] ?? WeekPoints()
        change(&p)
        data.weeks[key] = p
        scheduleSave()
    }

    // MARK: Salvataggio

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 600_000_000)
            guard !Task.isCancelled else { return }
            self?.saveNow()
        }
    }

    func saveNow() {
        do {
            let encoded = try JSONEncoder().encode(data)
            try encoded.write(to: Self.fileURL, options: .atomic)
        } catch {
            print("Salvataggio fallito: \(error)")
        }
    }

    private func load() {
        guard let raw = try? Data(contentsOf: Self.fileURL),
              let decoded = try? JSONDecoder().decode(AgendaData.self, from: raw) else { return }
        data = decoded
    }

    // MARK: Backup

    func backupData() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(data)
    }

    func restore(from raw: Data) throws {
        data = try JSONDecoder().decode(AgendaData.self, from: raw)
        revision += 1
        saveNow()
    }
}
