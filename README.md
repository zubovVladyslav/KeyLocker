<p align="center">
  <img src="KeyLocker/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="128" alt="KeyLocker icon">
</p>

<h1 align="center">KeyLocker</h1>

<p align="center">
  Minimal macOS app to temporarily block keyboard input while you clean your keyboard.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2013%2B-lightgrey" alt="macOS 13+">
  <img src="https://img.shields.io/badge/Swift-5.0-orange" alt="Swift 5">
  <img src="https://img.shields.io/badge/UI-SwiftUI-blue" alt="SwiftUI">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License">
</p>

---

## Overview

**KeyLocker** is a lightweight, privacy-focused utility for macOS. It intercepts keyboard events globally so accidental key presses don't reach other apps while you wipe or clean your keyboard.

No network access. No analytics. No key logging — events are blocked, not recorded.

## Features

- **One-click lock / unlock** — simple controls, no clutter
- **Global keyboard block** — keys don't reach other applications while locked
- **Accessibility-only permission** — the only system permission required
- **Sandboxed** — App Sandbox enabled by default
- **Zero dependencies** — pure Swift & SwiftUI, no third-party packages

## Requirements

| | |
|---|---|
| **OS** | macOS 13.0 (Ventura) or later |
| **Xcode** | 15.0+ recommended |
| **Permission** | Accessibility (Universal Access) |

## Getting Started

### Clone

```bash
git clone git@github.com:zubovVladyslav/KeyLocker.git
cd KeyLocker
```

### Build & Run

Open the project in Xcode:

```bash
open KeyLocker.xcodeproj
```

Then press **⌘R** to build and run.

Or from the command line:

```bash
xcodebuild -project KeyLocker.xcodeproj -scheme KeyLocker -configuration Debug build
```

### First Launch

1. Launch **KeyLocker**
2. Click **Lock Keyboard**
3. macOS will prompt for **Accessibility** access — grant it in System Settings
4. Click **Lock Keyboard** again — status changes to *Keyboard Locked*
5. Clean your keyboard safely
6. Click **Unlock Keyboard** with your mouse to restore input

> While the keyboard is locked, unlock can only be done via mouse — this is intentional.

## Project Structure

```
KeyLocker/
├── App/                 # App entry point
├── Views/               # SwiftUI views
├── ViewModels/          # MVVM view models
├── Services/            # Keyboard lock service (CGEventTap)
├── Models/              # Shared models
└── Assets.xcassets/     # App icon & colors
```

## How It Works

KeyLocker uses a `CGEventTap` at the HID level to intercept `keyDown`, `keyUp`, and `flagsChanged` events. When locked, events are consumed (`nil` return) and never forwarded to the system. When unlocked, the tap is removed and keyboard behavior returns to normal.

## Privacy & Security

| | |
|---|---|
| Key recording | **No** — events are never stored |
| Network | **No** — no internet access |
| Analytics / telemetry | **No** |
| Background processes | **No** — only active while the app runs |
| Permissions | Accessibility only |

## Keyboard Shortcuts

| Action | Shortcut |
|---|---|
| Lock Keyboard | `⇧⌘L` |
| Unlock Keyboard | `⇧⌘U` |

## License

MIT License — see [LICENSE](LICENSE) for details.

## Author

[Vladyslav Zubov](https://github.com/zubovVladyslav)
