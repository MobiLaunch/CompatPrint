import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var printerStore: PrinterStore
    @State private var selection = "overview"

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Label("Overview", systemImage: "square.grid.2x2").tag("overview")
                Label("Printers", systemImage: "printer").tag("printers")
                Label("Scanner", systemImage: "viewfinder").tag("scanner")
                Label("Diagnostics", systemImage: "stethoscope").tag("diagnostics")
            }
            .navigationTitle("CompatPrint")
        } detail: {
            Group {
                switch selection {
                case "printers": PrinterListView()
                case "scanner": PlaceholderView(title: "Scanner", message: "Scanner discovery and capture are planned next using ImageCaptureCore and supported network scanning protocols.", symbol: "viewfinder")
                case "diagnostics": PlaceholderView(title: "Diagnostics", message: "Local connection and protocol diagnostics will appear here.", symbol: "stethoscope")
                default: OverviewView()
                }
            }
            .environmentObject(printerStore)
        }
        .toolbar {
            ToolbarItem {
                Button { Task { await printerStore.refresh() } } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }
        }
    }
}

private struct OverviewView: View {
    @EnvironmentObject private var printerStore: PrinterStore
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Printing, without the baggage.").font(.largeTitle.weight(.semibold))
                    Text("A local-first home for your printers and scanners.").foregroundStyle(.secondary)
                }
                HStack(spacing: 14) {
                    SummaryCard(title: "Configured printers", value: "\(printerStore.printers.count)", symbol: "printer")
                    SummaryCard(title: "Cloud required", value: "No", symbol: "wifi.slash")
                }
                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Local printer status", systemImage: "network").font(.headline)
                        if let error = printerStore.errorMessage {
                            Text(error).foregroundStyle(.red)
                        } else if printerStore.printers.isEmpty {
                            Text("No configured CUPS queues found. Network discovery is coming next.").foregroundStyle(.secondary)
                        } else {
                            ForEach(printerStore.printers) { printer in
                                HStack {
                                    Image(systemName: "printer")
                                    Text(printer.name)
                                    Spacer()
                                    Text(printer.isAcceptingJobs ? "Ready" : "Disabled")
                                        .foregroundStyle(printer.isAcceptingJobs ? .green : .secondary)
                                }
                            }
                        }
                        Button("Refresh printer list") { Task { await printerStore.refresh() } }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }
                Text("Early prototype: a listed queue confirms macOS configuration, not successful printing or full device compatibility.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(28)
        }
        .navigationTitle("Overview")
    }
}

private struct PrinterListView: View {
    @EnvironmentObject private var printerStore: PrinterStore
    var body: some View {
        List {
            Section("Configured on this Mac") {
                if printerStore.printers.isEmpty {
                    ContentUnavailableView("No printer queues", systemImage: "printer", description: Text("Refresh to check the macOS print system. Automatic network discovery is not implemented yet."))
                } else {
                    ForEach(printerStore.printers) { printer in
                        VStack(alignment: .leading, spacing: 4) {
                            Label(printer.name, systemImage: "printer")
                            Text(printer.details).font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
        }
        .navigationTitle("Printers")
    }
}

private struct SummaryCard: View {
    let title: String
    let value: String
    let symbol: String
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: symbol).font(.title2).foregroundStyle(.secondary)
                Text(value).font(.title.weight(.semibold))
                Text(title).font(.subheadline).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(6)
        }
    }
}

private struct PlaceholderView: View {
    let title: String
    let message: String
    let symbol: String
    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text(message))
            .navigationTitle(title)
    }
}
