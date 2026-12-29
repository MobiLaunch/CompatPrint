import Foundation
import Network
import Combine

struct BonjourPrinterService: Identifiable, Hashable {
    let name: String
    let serviceType: String
    let domain: String
    let isSecure: Bool

    var id: String { "\(serviceType)|\(domain)|\(name)" }
    var protocolLabel: String { isSecure ? "IPPS" : "IPP" }

    static func make(name: String, type: String, domain: String) -> BonjourPrinterService? {
        let normalizedType = type.lowercased()
        guard normalizedType == "_ipp._tcp" || normalizedType == "_ipps._tcp" else { return nil }
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return nil }
        return BonjourPrinterService(name: cleanName, serviceType: normalizedType, domain: domain, isSecure: normalizedType == "_ipps._tcp")
    }
}

@MainActor
final class BonjourPrinterDiscoveryStore: ObservableObject {
    @Published private(set) var services: [BonjourPrinterService] = []
    @Published private(set) var isSearching = false
    @Published private(set) var statusMessage = "Network discovery has not started."

    private let queue = DispatchQueue(label: "com.mobilaunch.compatprint.bonjour")
    private var browsers: [NWBrowser] = []
    private var resultsByType: [String: [String: BonjourPrinterService]] = [:]

    func start() {
        guard browsers.isEmpty else { return }
        isSearching = true
        statusMessage = "Searching the local network for IPP printers…"
        for type in ["_ipp._tcp", "_ipps._tcp"] {
            let browser = NWBrowser(for: .bonjour(type: type, domain: nil), using: .tcp)
            browser.stateUpdateHandler = { [weak self] state in
                Task { @MainActor [weak self] in self?.handle(state: state) }
            }
            browser.browseResultsChangedHandler = { [weak self] results, _ in
                let discovered = results.compactMap { result -> BonjourPrinterService? in
                    guard case let .service(name, serviceType, domain, _) = result.endpoint else { return nil }
                    return BonjourPrinterService.make(name: name, type: serviceType, domain: domain)
                }
                Task { @MainActor [weak self] in self?.replaceResults(discovered, for: type) }
            }
            browsers.append(browser)
            browser.start(queue: queue)
        }
    }

    func stop() {
        browsers.forEach { $0.cancel() }
        browsers.removeAll()
        isSearching = false
        statusMessage = "Network discovery paused."
    }

    func restart() {
        stop()
        resultsByType.removeAll()
        services = []
        start()
    }

    private func handle(state: NWBrowser.State) {
        switch state {
        case .ready:
            statusMessage = "Searching for IPP and secure IPP printers on your local network."
        case .waiting(let error):
            statusMessage = "Waiting for local network access: \(error.localizedDescription)"
        case .failed(let error):
            statusMessage = "Discovery encountered an error: \(error.localizedDescription)"
            stop()
        case .cancelled:
            break
        default:
            break
        }
    }

    private func replaceResults(_ discovered: [BonjourPrinterService], for type: String) {
        resultsByType[type] = Dictionary(discovered.map { ($0.id, $0) }, uniquingKeysWith: { _, newest in newest })
        services = resultsByType.values.flatMap { $0.values }.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
        statusMessage = services.isEmpty
            ? "No IPP printers found yet. Make sure the printer and Mac are on the same network."
            : "Found \(services.count) network printer service(s). Capabilities have not been checked yet."
    }
}
