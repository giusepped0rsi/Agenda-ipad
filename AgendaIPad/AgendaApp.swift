import SwiftUI

@main
struct AgendaApp: App {
    @State private var store = AgendaStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
