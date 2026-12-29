import Foundation
import Combine

struct PrinterQueue: Identifiable, Equatable {
    let name: String
    let isAcceptingJobs: Bool
    let details: String
    var id: String { name }
}

enum PrinterCommandError: LocalizedError {
    case commandUnavailable
    case commandFailed(String)

    var errorDescription: String? {
        switch self {
        case .commandUnavailable: return "The macOS CUPS utility lpstat is unavailable."
        case .commandFailed(let message): return message
        }
    }
}

enum CUPSQueueParser {
    static func parsePrinters(_ output: String) -> [PrinterQueue] {
        output.split(whereSeparator: \.isNewline).compactMap { line in
            let text = String(line)
            guard text.hasPrefix("printer ") else { return nil }
            let remainder = text.dropFirst("printer ".count)
            let fields = remainder.split(maxSplits: 1, whereSeparator: \.isWhitespace)
            guard fields.count == 2 else { return nil }
            let name = String(fields[0])
            let status = String(fields[1])
            guard !name.isEmpty, !status.isEmpty else { return nil }
            return PrinterQueue(
                name: name,
                isAcceptingJobs: !status.localizedCaseInsensitiveContains("disabled"),
                details: status
            )
        }
    }
}

@MainActor
final class PrinterStore: ObservableObject {
    @Published private(set) var printers: [PrinterQueue] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            printers = try await Self.loadQueues()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private static func loadQueues() async throws -> [PrinterQueue] {
        try await Task.detached(priority: .userInitiated) {
            let executable = URL(fileURLWithPath: "/usr/bin/lpstat")
            guard FileManager.default.isExecutableFile(atPath: executable.path) else {
                throw PrinterCommandError.commandUnavailable
            }
            let process = Process()
            process.executableURL = executable
            process.arguments = ["-p"]
            let output = Pipe()
            let errors = Pipe()
            process.standardOutput = output
            process.standardError = errors
            try process.run()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else {
                let errorData = errors.fileHandleForReading.readDataToEndOfFile()
                throw PrinterCommandError.commandFailed(
                    String(data: errorData, encoding: .utf8) ?? "Unable to query CUPS."
                )
            }
            return CUPSQueueParser.parsePrinters(String(data: data, encoding: .utf8) ?? "")
        }.value
    }
}
