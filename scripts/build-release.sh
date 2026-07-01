#!/usr/bin/env bash
# Builds SnapGrid.app for distribution, creates a .zip, and (optionally) signs
# and notarises it when Apple credentials are provided as environment variables.
#
# Usage:
#   APPLE_ID="user@icloud.com" APPLE_TEAM_ID="ABCD1234" \
#     APPLE_APP_SPECIFIC_PASSWORD="xxxx-yyyy-zzzz" \
#     ./scripts/build-release.sh
#
# Without the Apple environment variables the .app is built with ad-hoc signing
# and notarisation is skipped.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SCHEME="SnapGrid"
ARCHIVE_PATH="$ROOT_DIR/build/SnapGrid.xcarchive"
RELEASE_DIR="$ROOT_DIR/build/release"
ZIP_PATH="$RELEASE_DIR/SnapGrid.zip"
EXPORT_PLIST="$ROOT_DIR/build/export.plist"

mkdir -p "$RELEASE_DIR"

# ─── resolve packages ─────────────────────────────────────────────────────────
echo "→ Resolving Swift packages..."
xcodebuild -resolvePackageDependencies -project "$ROOT_DIR/SnapGrid.xcodeproj" \
  -scheme "$SCHEME" 2>&1 | tail -3

# ─── build release ────────────────────────────────────────────────────────────
echo "→ Archiving..."
xcodebuild archive -project "$ROOT_DIR/SnapGrid.xcodeproj" \
  -scheme "$SCHEME" \
  -archivePath "$ARCHIVE_PATH" \
  -configuration Release \
  CODE_SIGN_IDENTITY="${CODE_SIGN_IDENTITY:--}" \
  DEVELOPMENT_TEAM="${APPLE_TEAM_ID:-}" \
  ENABLE_HARDENED_RUNTIME=YES \
  SWIFT_VERSION=5.9 \
  2>&1 | xcbeautify --quiet || xcpretty || echo "(raw log above)"

if [[ ! -d "$ARCHIVE_PATH" ]]; then
  echo "Archive failed – no .xcarchive produced." >&2
  exit 1
fi

# ─── export .app from archive ─────────────────────────────────────────────────
echo "→ Exporting .app..."

cat > "$EXPORT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key>
  <string>developer-id</string>
  <key>signingStyle</key>
  <string>manual</string>
  <key>teamID</key>
  <string>${APPLE_TEAM_ID:-}</string>
  <key>installerSigningCertificateName</key>
  <string>${APPLE_SIGNING_CERT:-}</string>
</dict>
</plist>
PLIST

xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$RELEASE_DIR" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  2>&1 | xcbeautify --quiet || xcpretty || true

# ─── zip ──────────────────────────────────────────────────────────────────────
echo "→ Zipping .app..."
pushd "$RELEASE_DIR" > /dev/null
  ditto -c -k --keepParent "SnapGrid.app" "SnapGrid.zip"
popd > /dev/null

# ─── notarization (optional) ──────────────────────────────────────────────────
if [[ -n "${APPLE_ID:-}" && -n "${APPLE_APP_SPECIFIC_PASSWORD:-}" && -n "${APPLE_TEAM_ID:-}" ]]; then
  echo "→ Notarizing..."
  xcrun notarytool submit "$ZIP_PATH" \
    --apple-id "$APPLE_ID" \
    --team-id "$APPLE_TEAM_ID" \
    --password "$APPLE_APP_SPECIFIC_PASSWORD" \
    --wait

  echo "→ Stapling..."
  xcrun stapler staple "$RELEASE_DIR/SnapGrid.app"
  ditto -c -k --keepParent "$RELEASE_DIR/SnapGrid.app" "$ZIP_PATH"
fi

# ─── checksum ─────────────────────────────────────────────────────────────────
echo "→ Computing checksum..."
shasum -a 256 "$ZIP_PATH" > "$RELEASE_DIR/SnapGrid.zip.sha256"

echo ""
echo "Release ready at: $ZIP_PATH"
