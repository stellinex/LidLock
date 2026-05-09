import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var settings = SettingsStore.shared
    @State private var watchlistText: String = ""

    var body: some View {
        TabView {
            generalTab
                .tabItem {
                    Label("General", systemImage: "gearshape")
                }

            watchlistTab
                .tabItem {
                    Label("Watchlist", systemImage: "list.bullet")
                }
        }
        .frame(width: 420, height: 340)
        .onAppear {
            watchlistText = settings.watchlist.joined(separator: "\n")
        }
    }

    // MARK: - General Tab

    @ViewBuilder
    private var generalTab: some View {
        Form {
            Section {
                HStack {
                    Text("Polling interval")
                    Spacer()
                    Text("\(Int(settings.pollingInterval))s")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .frame(width: 30)
                }
                Slider(value: $settings.pollingInterval, in: 2...30, step: 1)

                HStack {
                    Text("Grace period before release")
                    Spacer()
                    Text("\(Int(settings.gracePeriod))s")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .frame(width: 40)
                }
                Slider(value: $settings.gracePeriod, in: 10...120, step: 5)
            }

            Section {
                Toggle("Launch at login", isOn: $settings.launchAtLogin)
            }

            Section {
                HStack {
                    Spacer()
                    Button("Reset to Defaults") {
                        settings.resetToDefaults()
                        watchlistText = settings.watchlist.joined(separator: "\n")
                    }
                    Spacer()
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    // MARK: - Watchlist Tab

    @ViewBuilder
    private var watchlistTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Watched Processes")
                .font(.headline)

            Text("One process name per line. Matches exact names only (via pgrep -x).")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextEditor(text: $watchlistText)
                .font(.system(.body, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                .frame(minHeight: 160)

            HStack {
                Button("Reset to Defaults") {
                    watchlistText = SettingsStore.defaultWatchlist.joined(separator: "\n")
                    saveWatchlist()
                }

                Spacer()

                Button("Save") {
                    saveWatchlist()
                }
                .keyboardShortcut(.return, modifiers: .command)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }

    private func saveWatchlist() {
        settings.watchlist = watchlistText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
