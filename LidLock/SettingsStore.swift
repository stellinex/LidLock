import Foundation
import ServiceManagement

extension UserDefaults {
    static let lidlock = UserDefaults.standard
}

class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    static let defaultWatchlist = [
        "claude", "node", "npm", "pnpm", "yarn", "bun", "next", "vite", "tsc", "playwright"
    ]

    @Published var watchlist: [String] {
        didSet { UserDefaults.lidlock.set(watchlist, forKey: "watchlist") }
    }

    @Published var pollingInterval: Double {
        didSet { UserDefaults.lidlock.set(pollingInterval, forKey: "pollingInterval") }
    }

    @Published var gracePeriod: Double {
        didSet { UserDefaults.lidlock.set(gracePeriod, forKey: "gracePeriod") }
    }

    @Published var launchAtLogin: Bool {
        didSet { updateLaunchAtLogin() }
    }

    init() {
        self.watchlist = UserDefaults.lidlock.array(forKey: "watchlist") as? [String] ?? Self.defaultWatchlist
        let interval = UserDefaults.lidlock.double(forKey: "pollingInterval")
        self.pollingInterval = interval > 0 ? interval : 5.0
        let grace = UserDefaults.lidlock.double(forKey: "gracePeriod")
        self.gracePeriod = grace > 0 ? grace : 30.0
        self.launchAtLogin = false
        checkLaunchAtLogin()
    }

    private func checkLaunchAtLogin() {
        if #available(macOS 13.0, *) {
            let status = SMAppService.mainApp.status
            launchAtLogin = (status == .enabled)
        }
    }

    private func updateLaunchAtLogin() {
        if #available(macOS 13.0, *) {
            do {
                if launchAtLogin {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                // Silently fail — user can retry
            }
        }
    }

    func resetToDefaults() {
        watchlist = Self.defaultWatchlist
        pollingInterval = 5.0
        gracePeriod = 30.0
    }
}
