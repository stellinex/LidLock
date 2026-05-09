import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Status header
            statusHeader
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)

            Divider()
                .padding(.horizontal, 12)

            // Mode selector
            modeSelector
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

            Divider()
                .padding(.horizontal, 12)

            // Power source
            powerSourceSection
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            Divider()
                .padding(.horizontal, 12)

            // Actions
            VStack(spacing: 2) {
                menuButton("Watchlist & Settings...") {
                    openSettings()
                }
                menuButton("Quit LidLock", role: .destructive) {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
        .frame(width: 280)
    }

    // MARK: - Status Header

    @ViewBuilder
    private var statusHeader: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(appState.isAssertionActive ? Color.green : Color.secondary.opacity(0.4))
                .frame(width: 8, height: 8)
                .shadow(color: appState.isAssertionActive ? .green.opacity(0.5) : .clear, radius: 4)

            VStack(alignment: .leading, spacing: 2) {
                Text("Sleep Prevention: \(appState.isAssertionActive ? "Active" : "Inactive")")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(appState.isAssertionActive ? .primary : .secondary)

                if !appState.detectedProcesses.isEmpty {
                    Text("Detected: \(appState.detectedProcesses.joined(separator: ", "))")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                } else if appState.mode == .alwaysOn {
                    Text("Manual override active")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                } else {
                    Text("No watched processes running")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
    }

    // MARK: - Mode Selector

    @ViewBuilder
    private var modeSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mode")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)

            HStack(spacing: 4) {
                ForEach(LidLockMode.allCases, id: \.self) { mode in
                    modeButton(mode)
                }
            }
            .padding(3)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private func modeButton(_ mode: LidLockMode) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                appState.mode = mode
            }
        } label: {
            Text(mode.rawValue)
                .font(.system(size: 12, weight: appState.mode == mode ? .semibold : .regular))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
                .background(
                    appState.mode == mode
                        ? AnyShapeStyle(.tint.opacity(0.15))
                        : AnyShapeStyle(.clear),
                    in: RoundedRectangle(cornerRadius: 6)
                )
                .foregroundStyle(appState.mode == mode ? .primary : .secondary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Power Source

    @ViewBuilder
    private var powerSourceSection: some View {
        if appState.isOnACPower {
            Label {
                Text("Power: AC Connected")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            } icon: {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.green)
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Label {
                    Text("Power: Battery")
                        .font(.system(size: 12))
                        .foregroundStyle(.orange)
                } icon: {
                    Image(systemName: "battery.50")
                        .font(.system(size: 10))
                        .foregroundStyle(.orange)
                }

                Text("Sleep cannot be prevented when unplugged. Connect charger for lid-close protection.")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 20)
            }
        }
    }

    // MARK: - Menu Buttons

    @ViewBuilder
    private func menuButton(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            Text(title)
                .font(.system(size: 13))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(role == .destructive ? .red : .primary)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(.clear)
        )
        .onHover { hovering in
            // SwiftUI handles hover highlighting via buttonStyle
        }
    }

    private func openSettings() {
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
