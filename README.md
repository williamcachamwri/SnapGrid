# SnapGrid

**Window snapping for macOS — inspired by Windows Snap Layouts.**

SnapGrid is a native macOS utility that lives in the menu bar and lets you move/resize the active window with global keyboard shortcuts, just like Windows Snap Layouts.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-brightgreen)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)
![CI](https://github.com/williamcachamwri/SnapGrid/actions/workflows/ci.yml/badge.svg)

> **Screenshot placeholder**  
> _Insert a screenshot of the Settings window here._

---

## Features

- **Menu bar icon** — quick access to settings, updates, and snap actions.
- **Global keyboard shortcuts** — snap, maximize, center, restore with `⌃⌥←`, `⌃⌥→`, etc.
- **Shortcut recorder** — re-bind every action, with conflict detection.
- **All layouts** — left/right/top/bottom half, four quarters, maximize, center.
- **Multi‑monitor** — snaps to the screen containing the largest part of the window.
- **Restore** — undo your last snap or center a floating window.
- **Dark native Settings** — 7‑tab preferences window matching macOS design.
- **Accessibility‑first** — uses the official Accessibility API; no private SPI for core snapping.
- **Sparkle auto‑update** — optional signed updates via GitHub Releases.

---

## Requirements

- **macOS 13.0+** (Ventura or later)
- **Xcode 15+** (to build from source)
- **Accessibility permission** (granted on first use via Settings > Permissions)

---

## Build from source

```bash
# 1. Clone the repository
git clone https://github.com/williamcachamwri/SnapGrid.git
cd SnapGrid

# 2. Generate the Xcode project
xcodegen generate

# 3. Build
xcodebuild -project SnapGrid.xcodeproj -scheme SnapGrid -configuration Debug build

# 4. Run (locally)
open build/Debug/SnapGrid.app
```

---

## Accessibility Permission

SnapGrid requires the **Accessibility** permission to control other windows.

1. Open **System Settings → Privacy & Security → Accessibility**.
2. Click **+** (or toggle) and add `SnapGrid.app`.
3. The app will detect the permission automatically.

Alternatively, open the **Permissions** tab inside SnapGrid Settings and click **Open Accessibility Settings**.

---

## Keyboard Shortcuts

| Action | Default |
|---|---|
| Snap left half | `⌃⌥←` |
| Snap right half | `⌃⌥→` |
| Maximize | `⌃⌥↑` |
| Restore / Center | `⌃⌥↓` |
| Top‑left quarter | `⌃⌥⌘←` |
| Top‑right quarter | `⌃⌥⌘→` |
| Bottom‑left quarter | `⌃⌥⇧←` |
| Bottom‑right quarter | `⌃⌥⇧→` |

Each shortcut can be customised or disabled in **Settings → Shortcuts**. Actions without a default can be assigned manually.

---

## Sparkle Update Setup

1. **Generate an EdDSA key pair** (once):

   ```bash
   openssl pkey -algorithm ed25519 -genkey -out ed25519.priv
   cat ed25519.priv | openssl pkey -pubout > ed25519.pub
   base64 -i ed25519.pub | pbcopy
   ```

2. Set `SUPublicEDKey` in `SnapGrid/Resources/Info.plist` to the base‑64 public key.

3. When releasing, use `scripts/generate-appcast.sh` with `--ed-key-file` to sign the appcast.

---

## GitHub Release Flow

```bash
# 1. Bump the version
./scripts/bump-version.sh 1.2.3

# 2. Commit and tag
git add -u && git commit -m "chore(release): bump to 1.2.3"
git tag v1.2.3
git push origin main
git push origin v1.2.3

# 3. CI (release.yml) builds, zips, and publishes the release
```

---

## Troubleshooting

| Problem | Solution |
|---|---|
| Shortcuts do nothing | Grant Accessibility permission (Settings → Permissions). |
| Window doesn't move | Ensure the frontmost window is a standard macOS window (not full‑screen). |
| Sparkle doesn't find updates | The appcast hasn't been deployed to GitHub Pages yet; release via CI. |
| Build fails | Run `xcodegen generate` first, ensure Xcode 15+ is selected. |

---

## Development Commands

```bash
xcodegen generate                     # (Re)generate .xcodeproj
xcodebuild build -scheme SnapGrid     # Build Debug
xcodebuild test -scheme SnapGrid      # Run unit tests
scripts/bump-version.sh 1.2.3 42      # Bump version
scripts/build-release.sh              # Build release .zip
scripts/generate-appcast.sh           # Create signed appcast
```

---

## License

[MIT](LICENSE)
