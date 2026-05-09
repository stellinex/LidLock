import Foundation
import Combine

enum LidLockMode: String, CaseIterable {
    case auto = "Auto"
    case alwaysOn = "Always On"
    case off = "Off"
}

@MainActor
class AppState: ObservableObject {
    @Published var mode: LidLockMode {
        didSet {
            UserDefaults.lidlock.set(mode.rawValue, forKey: "mode")
            updateAssertion()
        }
    }
    @Published var detectedProcesses: [String] = []
    @Published var isOnACPower: Bool = true
    @Published var isAssertionActive: Bool = false

    private let processMonitor = ProcessMonitor()
    private let powerMonitor = PowerSourceMonitor()
    private var cancellables = Set<AnyCancellable>()
    private var graceTimer: Timer?
    private var lastDetectionTime: Date?

    init() {
        let savedMode = UserDefaults.lidlock.string(forKey: "mode") ?? "Auto"
        self.mode = LidLockMode(rawValue: savedMode) ?? .auto

        processMonitor.$detectedProcesses
            .receive(on: DispatchQueue.main)
            .sink { [weak self] processes in
                self?.detectedProcesses = processes
                if !processes.isEmpty {
                    self?.lastDetectionTime = Date()
                    self?.graceTimer?.invalidate()
                    self?.graceTimer = nil
                }
                self?.updateAssertion()
            }
            .store(in: &cancellables)

        powerMonitor.$isOnACPower
            .receive(on: DispatchQueue.main)
            .assign(to: &$isOnACPower)

        processMonitor.start()
        powerMonitor.start()
        updateAssertion()
    }

    func updateAssertion() {
        switch mode {
        case .off:
            graceTimer?.invalidate()
            graceTimer = nil
            deactivate()
        case .alwaysOn:
            graceTimer?.invalidate()
            graceTimer = nil
            activate()
        case .auto:
            if !detectedProcesses.isEmpty {
                activate()
            } else if isAssertionActive && graceTimer == nil {
                let grace = UserDefaults.lidlock.double(forKey: "gracePeriod")
                let period = grace > 0 ? grace : 30.0
                graceTimer = Timer.scheduledTimer(withTimeInterval: period, repeats: false) { [weak self] _ in
                    Task { @MainActor [weak self] in
                        self?.deactivate()
                        self?.graceTimer = nil
                    }
                }
            }
        }
    }

    private func activate() {
        SleepAssertion.shared.create()
        isAssertionActive = true
    }

    private func deactivate() {
        SleepAssertion.shared.release()
        isAssertionActive = false
    }
}
