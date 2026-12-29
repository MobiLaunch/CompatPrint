import SwiftUI

@main
struct CompatPrintApp: App {
    @StateObject private var printerStore = PrinterStore()
    @StateObject private var discoveryStore = BonjourPrinterDiscoveryStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(printerStore)
                .environmentObject(discoveryStore)
                .frame(minWidth: 780, minHeight: 520)
                .task {
                    await printerStore.refresh()
                    discoveryStore.start()
                }
        }
        .windowStyle(.automatic)
    }
}
