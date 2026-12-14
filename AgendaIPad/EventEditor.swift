import SwiftUI

struct EventEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var event: AgendaEvent
    let date: Date
    let onSave: (AgendaEvent) -> Void
    let onDelete: (AgendaEvent) -> Void

    @FocusState private var titleFocused: Bool

    private var time: Binding<Date> {
        Binding(
            get: {
                Cal.calendar.date(bySettingHour: event.minutes / 60, minute: event.minutes % 60, second: 0, of: date) ?? date
            },
            set: { newValue in
                let c = Cal.calendar.dateComponents([.hour, .minute], from: newValue)
                event.minutes = (c.hour ?? 0) * 60 + (c.minute ?? 0)
            }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Titolo", text: $event.title)
                        .focused($titleFocused)
                        .submitLabel(.done)
                        .onSubmit(save)
                    DatePicker("Ora", selection: time, displayedComponents: .hourAndMinute)
                        .environment(\.locale, Cal.italian)
                }
                Section("Colore") {
                    HStack(spacing: 14) {
                        ForEach(Theme.eventColors.indices, id: \.self) { i in
                            Circle()
                                .fill(Theme.eventColors[i])
                                .frame(width: 30, height: 30)
                                .overlay {
                                    if i == event.colorIndex {
                                        Circle().stroke(.primary, lineWidth: 2).padding(-4)
                                    }
                                }
                                .onTapGesture { event.colorIndex = i }
                        }
                    }
                    .padding(.vertical, 6)
                }
                Section {
                    Button("Elimina evento", role: .destructive) {
                        onDelete(event)
                        dismiss()
                    }
                }
            }
            .navigationTitle(Cal.format(date, "EEEE d MMMM").capitalized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva", action: save)
                        .keyboardShortcut(.return, modifiers: .command)
                }
            }
            .onAppear { titleFocused = event.title.isEmpty }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        onSave(event)
        dismiss()
    }
}
