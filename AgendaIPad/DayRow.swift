import SwiftUI

struct DayRow: View {
    @Environment(AgendaStore.self) private var store
    let date: Date
    let index: Int
    var eventsWidth: CGFloat = 190

    @State private var editingEvent: AgendaEvent?

    var body: some View {
        let entry = store.day(date)
        let today = Cal.isToday(date)
        let key = "\(store.revision)-\(Cal.dayKey(date))"

        HStack(spacing: 0) {
            dayLabel(today: today)
                .frame(width: 58)

            ZStack(alignment: .topLeading) {
                DotGrid()
                NotesEditor(
                    text: Binding(
                        get: { store.day(date).text },
                        set: { store.setText($0, for: date) }
                    ),
                    isEnabled: store.inputMode == .keyboard
                )
                DrawingCanvas(
                    key: key,
                    drawingData: entry.drawing,
                    isEnabled: store.inputMode == .pen,
                    onChange: { store.setDrawing($0, for: date) }
                )
                .allowsHitTesting(store.inputMode == .pen)
            }

            Rectangle().fill(Theme.line).frame(width: 1)

            EventsColumn(
                events: entry.events,
                showHeader: index == 0,
                onAdd: { editingEvent = AgendaEvent() },
                onSelect: { editingEvent = $0 }
            )
            .frame(width: eventsWidth)
        }
        .card(highlighted: today)
        .sheet(item: $editingEvent) { event in
            EventEditor(
                event: event,
                date: date,
                onSave: { store.saveEvent($0, for: date) },
                onDelete: { store.deleteEvent($0, for: date) }
            )
        }
    }

    @ViewBuilder
    private func dayLabel(today: Bool) -> some View {
        VStack(spacing: 4) {
            Text(Cal.dayLetters[index])
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(today ? Theme.accent : .primary)
            let day = Cal.calendar.component(.day, from: date)
            if today {
                Text("\(day)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Theme.accent))
            } else {
                Text("\(day)")
                    .font(.system(size: 15))
                    .foregroundStyle(Cal.isHoliday(date) || index == 6 ? Color.red : .secondary)
                    .frame(height: 30)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
    }
}

/// Testo da tastiera (con Scribble: la Pencil sul campo converte in testo).
struct NotesEditor: View {
    @Binding var text: String
    let isEnabled: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text("Appunti…")
                    .foregroundStyle(Theme.faint)
                    .padding(.top, 12)
                    .padding(.leading, 9)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $text)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .font(.system(size: 17))
                .padding(.top, 4)
                .padding(.leading, 4)
                .disabled(!isEnabled)
        }
    }
}

struct EventsColumn: View {
    let events: [AgendaEvent]
    let showHeader: Bool
    let onAdd: () -> Void
    let onSelect: (AgendaEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if showHeader {
                    Text("EVENTI")
                        .font(.system(size: 12, weight: .semibold))
                        .kerning(1.5)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: onAdd) {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.faint)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Aggiungi evento")
            }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(events) { event in
                        Button { onSelect(event) } label: {
                            EventChip(event: event)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(8)
        .contentShape(Rectangle())
    }
}

struct EventChip: View {
    let event: AgendaEvent
    var body: some View {
        let color = Theme.eventColors[event.colorIndex % Theme.eventColors.count]
        HStack(spacing: 6) {
            Text(event.timeString)
                .font(.system(size: 14, weight: .medium).monospacedDigit())
            Text(event.title.uppercased())
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(color)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 6).fill(color.opacity(0.14))
        )
        .overlay(alignment: .leading) {
            Rectangle().fill(color).frame(width: 3)
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}
