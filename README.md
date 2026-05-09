# LidLock

A macOS menu bar app that prevents sleep when the lid is closed, keeping long-running CLI processes (Claude Code, Node.js, builds, etc.) alive.

## Requirements

- macOS 14 (Sonoma) or later
- Apple Silicon (arm64)
- Charger must be plugged in for lid-close sleep prevention to work

## Usage

1. Launch `LidLock.app` from `/Applications`
2. A menu bar icon appears (moon icon when inactive, bolt icon when active)
3. Click the icon to see status and change modes

### Modes

- **Auto** (default) — Automatically prevents sleep when watched processes are detected
- **Always On** — Prevents sleep continuously
- **Off** — Disables sleep prevention

### Watchlist

Default watched processes: `claude`, `node`, `npm`, `pnpm`, `yarn`, `bun`, `next`, `vite`, `tsc`, `playwright`

Edit the watchlist via the Settings window (click "Watchlist & Settings..." in the menu).

## Building from Source

```bash
cd ~/Developer/LidLock
xcodebuild -scheme LidLock -configuration Release -destination 'platform=macOS,arch=arm64' build
```

The built app will be in `~/Library/Developer/Xcode/DerivedData/LidLock-*/Build/Products/Release/LidLock.app`.

## Verification

Check that the sleep assertion is active:
```bash
pmset -g assertions | grep LidLock
```

## Important Notes

- Sleep prevention only works when the charger is plugged in — this is a macOS/firmware limitation
- On first launch, you may need to allow the app in System Settings > Privacy & Security
- The app runs as a menu bar item only (no Dock icon)
