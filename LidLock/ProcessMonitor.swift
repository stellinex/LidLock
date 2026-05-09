import Foundation
import Combine

class ProcessMonitor: ObservableObject {
    @Published var detectedProcesses: [String] = []
    private var timer: Timer?

    func start() {
        tick()
        let interval = UserDefaults.lidlock.double(forKey: "pollingInterval")
        let period = interval > 0 ? interval : 5.0
        timer = Timer.scheduledTimer(withTimeInterval: period, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func restart() {
        stop()
        start()
    }

    private func tick() {
        let watchlist = SettingsStore.shared.watchlist
        let uid = ProcessInfo.processInfo.environment["UID"] ?? String(getuid())

        DispatchQueue.global(qos: .utility).async { [weak self] in
            var found: [String] = []

            for name in watchlist {
                let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { continue }

                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
                process.arguments = ["-u", uid, "-x", trimmed]
                let pipe = Pipe()
                process.standardOutput = pipe
                process.standardError = Pipe()

                do {
                    try process.run()
                    process.waitUntilExit()
                    if process.terminationStatus == 0 {
                        found.append(trimmed)
                    }
                } catch {
                    // pgrep not found or other error — skip
                }
            }

            DispatchQueue.main.async {
                self?.detectedProcesses = found
            }
        }
    }
}
