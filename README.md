![Glance Screenshot](Ss/1771882087999.jpeg)

# Glance

A macOS menu bar camera app — one-click live mirror from the status bar. No recording, no photo capture. Built with SwiftUI and AVFoundation.

## Features

- **Menu bar popover** — Click the camera icon in the menu bar for a quick mirror view (like Sound or Wi‑Fi).
- **Main window** — Full camera view with camera picker, view shape, size presets, and mirror toggle.
- **View shapes** — Rectangle, Rounded, Circle, Ellipse, Capsule.
- **Size presets** — Small, Medium, Large, Full screen.
- **Mirror toggle** — Flip the preview for a mirror feel.
- **Camera permission** — Proper request and usage description; session only runs when access is granted.

## Camera permission

Glance needs **camera access** to show the live preview.

- **Usage description** — The app declares `NSCameraUsageDescription` in its Info.plist: *"Camera access is used to show a live mirror view."*
- **First launch** — macOS will prompt for camera access when the app first uses the camera. Grant access to use the mirror.
- **If you denied access** — Open **System Settings → Privacy & Security → Camera**, find **Glance**, and turn it on.
- **Simulator** — Has no camera; use a real Mac to test the camera and permission flow.

The app does **not** record video or capture photos; it only displays a live preview.

## Getting started

### 1. Open in Xcode

Open `Glance.xcodeproj` in Xcode.

### 2. Set your development team

**TARGET → Signing & Capabilities → Team** — Select your personal or team account.

### 3. Update the bundle identifier (optional)

Change `com.kdmobileapps.Glance` to your own identifier if you need a unique bundle ID.

### 4. Build and run

Run on a Mac (not Simulator for camera). The menu bar icon appears; click it for the popover or open the main window for the full camera UI.

## Project structure

```
Glance/
├── App/
│   ├── GlanceApp.swift      # App entry, menu bar via AppDelegate
│   └── AppDelegate.swift    # Menu bar status item and popover
├── Screens/
│   ├── ContentView.swift    # Main window: camera + controls
│   └── MirrorPopoverContent.swift  # Popover camera view (Close + Quit)
├── Camera/
│   ├── CameraManager.swift  # Session, permissions, devices, mirroring
│   ├── CameraPreview.swift  # NSViewRepresentable for live preview
│   └── PreviewShape.swift   # Preview size, shape, and clip shape
└── Assets.xcassets
```

## Requirements

- macOS (deployment target as set in the project)
- Xcode
- SwiftUI, AVFoundation, AppKit

## Notes

- If you see code signing errors, ensure **Team** and **Bundle ID** are set under Signing & Capabilities.
- The camera session starts only after the user grants camera permission.
