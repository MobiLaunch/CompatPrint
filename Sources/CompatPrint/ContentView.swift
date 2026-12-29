import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var printerStore: PrinterStore
    @EnvironmentObject private var discoveryStore: BonjourPrinterDiscoveryStore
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
            .environmentObject(discoveryStore)
        }
        .toolbar {
            ToolbarItem {
                Button {
                    Task { await printerStore.refresh() }
                    discoveryStore.restart()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }
        }
    }
}

private struct OverviewView: View {
    @EnvironmentObject private var printerStore: PrinterStore
    @EnvironmentObject private var discoveryStore: BonjourPrinterDiscoveryStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Printing, without the baggage.").font(.largeTitle.weight(.semibold))
                    Text("A local-first home for your printers and scanners.").foregroundStyle(.secondary)
                }
                HStack(spacing: 14) {
                    SummaryCard(title: "Configured printers", value: "\(printerStore.printers.count)", symbol: "printer")
                    SummaryCard(title: "Network printers", value: "\(discoveryStore.services.count)", symbol: "dot.radiowaves.left.and.right")
                    SummaryCard(title: "Cloud required", value: "No", symbol: "wifi.slash")
                }
                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Local printer status", systemImage: "network").font(.headline)
                        if let error = printerStore.errorMessage {
                            Text(error).foregroundStyle(.red)
                        } else if printerStore.printers.isEmpty {
                            Text("No configured CUPS queues found.").foregroundStyle(.secondary)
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
                        Button("Refresh configured queues") { Task { await printerStore.refresh() } }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }
                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("Network discovery", systemImage: "dot.radiowaves.left.and.right").font(.headline)
                            Spacer()
                            Button("Scan again") { discoveryStore.restart() }
                        }
                        Text(discoveryStore.statusMessage).font(.subheadline).foregroundStyle(.secondary)
                        if discoveryStore.services.isEmpty {
                            Text("Discovered devices will appear here. Bonjour IPP discovery does not yet verify printer capabilities or install a queue.")
                                .font(.footnote).foregroundStyle(.secondary)
                        } else {
                            ForEach(discoveryStore.services) { service in
                                HStack {
                                    Image(systemName: "printer")
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(service.name)
                                        Text(service.domain).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(service.protocolLabel).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }
                Text("A discovered Bonjour service is not yet proof of print compatibility. CompatPrint will inspect IPP capabilities before recommending setup.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(28)
        }
        .navigationTitle("Overview")
    }
}

private struct PrinterListView: View {
    @EnvironmentObject private var printerStore: PrinterStore
    @EnvironmentObject private var discoveryStore: BonjourPrinterDiscoveryStore

    var body: some View {
        List {
            Section("Discovered on the local network") {
                if discoveryStore.services.isEmpty {
                    ContentUnavailableView("No network printers found", systemImage: "dot.radiowaves.left.and.right", description: Text(discoveryStore.statusMessage))
                } else {
                    ForEach(discoveryStore.services) { service in
                        VStack(alignment: .leading, spacing: 4) {
                            Label(service.name, systemImage: "printer")
                            Text("\(service.protocolLabel) · \(service.domain)").font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
            Section("Configured on this Mac") {
                if printerStore.printers.isEmpty {
                    ContentUnavailableView("No printer queues", systemImage: "printer", description: Text("No configured CUPS queues were found."))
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
