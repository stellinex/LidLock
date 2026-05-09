import Foundation
import IOKit.ps

class PowerSourceMonitor: ObservableObject {
    @Published var isOnACPower: Bool = true
    private var timer: Timer?

    func start() {
        check()
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.check()
        }
    }

    private func check() {
        let info = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let sources = IOPSCopyPowerSourcesList(info).takeRetainedValue() as [CFTypeRef]

        if sources.isEmpty {
            // Desktop Mac or no battery info — assume AC
            DispatchQueue.main.async { self.isOnACPower = true }
            return
        }

        for source in sources {
            if let desc = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
               let powerSource = desc[kIOPSPowerSourceStateKey] as? String {
                let onAC = powerSource == kIOPSACPowerValue
                DispatchQueue.main.async { self.isOnACPower = onAC }
                return
            }
        }
    }
}
