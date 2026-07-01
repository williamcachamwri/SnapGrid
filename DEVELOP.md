# Developer Guide

## Project structure

```
SnapGrid/
  App/                     # Application entry points
    SnapGridApp.swift      # SwiftUI @main
    AppDelegate.swift      # Coordinator, wires all services
    MenuBarController.swift# NSStatusItem + menu
  Core/
    WindowManagement/      # Snap logic, AX window access
    Permissions/           # Accessibility / screen recording services
    Shortcuts/             # Hotkey model, Carbon registration, recorder
    Settings/              # Preferences model, settings store (UserDefaults)
    Updates/               # Sparkle wrapper
  UI/
    Settings/              # 7 tab views + root + toolbar + window controller
    Components/            # Reusable UI: cards, rows, shortcut field, previews
```

## Architecture

- **MVVM‑like**: SwiftUI views observe `SettingsStore` (an `@EnvironmentObject` ObservableObject). Window management state is stateless (preferences are passed as a value `SnappingPreferences` struct each invocation).
- **Pure functions**: `SnapLayout.frame(for:in:gap:)` and `ScreenResolver.screen(forWindow:in:)` are unit‑tested with no dependencies on AppKit.
- **Window control**: `ActiveWindowProvider` → `AXUIElement`; `WindowManager` orchestrates.
- **Global hotkeys**: Carbon `RegisterEventHotKey` is used directly (no third‑party package).

## Adding a new setting

1. Add a property to `AppPreferences.swift`.
2. Add the `@Published` property + UserDefaults key in `SettingsStore.swift`.
3. Add a UI row or control in the appropriate settings tab view.

## Adding a new snap action

1. Add a case to `SnapAction`.
2. Add the region logic in `SnapLayout.region(for:in:)`.
3. Add a default shortcut in `ShortcutDefinition.defaultShortcuts` (optional).
4. Add a row in `LayoutsSettingsView`.
5. Add a `ShortcutField` in `ShortcutsSettingsView`.

## Testing

All tests are in `SnapGridTests/`. Run with:

```bash
xcodebuild test -project SnapGrid.xcodeproj -scheme SnapGrid -destination 'platform=macOS'
```

## Generating the Xcode project

```bash
xcodegen generate
```

This reads `project.yml` and creates `SnapGrid.xcodeproj`. The file is included in git so Xcode can open the project immediately without running xcodegen, but regenerate after any project.yml changes.

## Release process

1. Run `scripts/bump-version.sh <version>` which updates `project.yml`.
2. Commit and tag `v<version>`.
3. Push; the release workflow builds and publishes.
4. The generate‑appcast script updates `appcast.xml` with the new signature.
