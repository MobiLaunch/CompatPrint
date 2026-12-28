import SwiftUI

@main
struct CompatPrintApp: App {
    @StateObject private var printerStore = PrinterStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(printerStore)
                .frame(minWidth: 780, minHeight: 520)
                .task { await printerStore.refresh() }
        }
        .windowStyle(.automatic)
    }
}
