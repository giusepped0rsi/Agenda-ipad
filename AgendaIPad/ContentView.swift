import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(AgendaStore.self) private var store
    @Environment(\.undoManager) private var undoManager
    @Environment(\.scenePhase) private var scenePhase

    @State private var exportDoc: BackupDocument?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var alertMessage: String?

    var body: some View {
        VStack(spacing: 12) {
            topBar
            GeometryReader { geo in
                HStack(spacing: 16) {
                    weekColumn
                        .frame(width: geo.size.width * 0.49)
                    PointsPanel()
                }
            }
            bottomBar
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Theme.background.ignoresSafeArea())
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { store.saveNow() }
        }
        .fileExporter(isPresented: $showExporter, document: exportDoc, contentType: .json,
                      defaultFilename: "agenda-backup-\(Cal.dayKey(Date()))") { result in
            if case .failure(let error) = result { alertMessage = error.localizedDescription }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
            importBackup(result)
        }
        .alert("Attenzione", isPresented: Binding(get: { alertMessage != nil }, set: { if !$0 { alertMessage = nil } })) {
            Button("OK") { alertMessage = nil }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    // MARK: Barra superiore

    private var topBar: some View {
        HStack(spacing: 12) {
            Text("SETT. \(Cal.weekNumber(store.weekStart))")
                .font(.system(size: 14, weight: .bold))
                .kerning(1.2)
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(white: 0.25)))

            Text(Cal.weekRangeTitle(store.weekStart))
                .font(.system(size: 30, weight: .light))
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text("oggi \(Cal.format(Date(), "EEE d MMM"))")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)

            barButton(icon: "chevron.left") { store.goToWeek(offset: -1) }
                .keyboardShortcut(.leftArrow, modifiers: .command)
            barButton(text: "Oggi") { store.goToToday() }
                .keyboardShortcut("t", modifiers: .command)
            barButton(icon: "chevron.right") { store.goToWeek(offset: 1) }
                .keyboardShortcut(.rightArrow, modifiers: .command)

            Spacer()

            barButton(icon: "arrow.uturn.backward") { undoManager?.undo() }
                .keyboardShortcut("z", modifiers: .command)
            barButton(icon: "arrow.uturn.forward") { undoManager?.redo() }
                .keyboardShortcut("z", modifiers: [.command, .shift])

            Menu {
                Button("Salva backup", systemImage: "square.and.arrow.up") { exportBackup() }
                Button("Ripristina backup", systemImage: "square.and.arrow.down") { showImporter = true }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 44, height: 38)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Theme.card))
            }
        }
        .foregroundStyle(.primary)
    }

    // MARK: Colonna settimana

    private var weekColumn: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 8
            let rowH = (geo.size.height - spacing * 5) / 7
            let days = store.weekDays
            VStack(spacing: spacing) {
                ForEach(0..<5, id: \.self) { i in
                    DayRow(date: days[i], index: i)
                        .frame(height: rowH)
                }
                HStack(spacing: spacing) {
                    VStack(spacing: spacing) {
                        DayRow(date: days[5], index: 5, eventsWidth: 120)
                            .frame(height: rowH)
                        DayRow(date: days[6], index: 6, eventsWidth: 120)
                            .frame(height: rowH)
                    }
                    .frame(width: geo.size.width * 0.44)
                    MiniCalendar()
                }
                .frame(height: rowH * 2 + spacing)
            }
        }
    }

    // MARK: Barra inferiore

    private var bottomBar: some View {
        @Bindable var store = store
        return HStack {
            Spacer()
            Picker("Modalità", selection: $store.inputMode) {
                Label("Penna", systemImage: "pencil.tip").tag(InputMode.pen)
                Label("Tastiera", systemImage: "keyboard").tag(InputMode.keyboard)
            }
            .pickerStyle(.segmented)
            .frame(width: 300)
            Spacer()
        }
    }

    private func barButton(icon: String? = nil, text: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Group {
                if let icon { Image(systemName: icon).font(.system(size: 15, weight: .semibold)) }
                if let text { Text(text).font(.system(size: 17)) }
            }
            .frame(minWidth: 44, minHeight: 38)
            .padding(.horizontal, text == nil ? 0 : 10)
            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.card))
        }
        .buttonStyle(.plain)
    }

    // MARK: Backup

    private func exportBackup() {
        do {
            exportDoc = BackupDocument(data: try store.backupData())
            showExporter = true
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func importBackup(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            try store.restore(from: Data(contentsOf: url))
        } catch {
            alertMessage = "Backup non valido: \(error.localizedDescription)"
        }
    }
}

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
