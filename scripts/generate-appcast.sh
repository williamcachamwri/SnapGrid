#!/usr/bin/env bash
# Regenerates or updates the appcast.xml from a directory of release `.zip`
# files. Requires Sparkle's `generate_appcast` tool (available through the
# Sparkle SPM checkout or Homebrew).
#
# Usage:
#   ./scripts/generate-appcast.sh [--ed-key-file /path/to/ed25519.priv]
#
# The tool reads every `.zip` inside $RELEASE_DIR, computes EdDSA signatures
# (when a private key is provided), and writes the appcast file to
# SnapGrid/Resources/Sparkle/appcast.xml.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
RELEASE_DIR="$ROOT_DIR/build/release"
APPCAST_TARGET="$ROOT_DIR/SnapGrid/Resources/Sparkle/appcast.xml"

ED_KEY_FILE=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --ed-key-file) ED_KEY_FILE="$2"; shift 2 ;;
    *) echo "Unknown: $1" >&2; exit 64 ;;
  esac
done

# Locate generate_appcast.
GENERATE_APPCAST=""
if command -v generate_appcast &> /dev/null; then
  GENERATE_APPCAST=$(command -v generate_appcast)
elif [[ -d "$ROOT_DIR/DerivedData" ]]; then
  # Try Sparkle's build from SPM.
  GENERATE_APPCAST=$(find "$ROOT_DIR" -path "*/sparkle-project/Sparkle/bin/generate_appcast" -type f -print -quit 2>/dev/null || true)
fi

if [[ -z "$GENERATE_APPCAST" ]]; then
  echo "⚠️  generate_appcast not found."
  echo ""
  echo "Install it via Homebrew:  brew install sparkle"
  echo "Or build from the Sparkle package:"
  echo "  xcodebuild -scheme generate_appcast -project Sparkle.xcodeproj"
  echo ""
  echo "After installing, run:"
  echo "  generate_appcast $RELEASE_DIR"
  echo "  cp $RELEASE_DIR/appcast.xml $APPCAST_TARGET"
  echo ""
  echo "To generate an EdDSA key (for signing updates):"
  echo "  openssl pkey -algorithm ed25519 -genkey -out ed25519.priv"
  echo "  cat ed25519.priv | openssl pkey -pubout > ed25519.pub"
  echo ""
  echo "Then fill SUPublicEDKey in Info.plist with the base-64 public key."
  echo "Set SUPublicEDKey value as follows (without spaces):"
  echo "  base64 -i ed25519.pub | pbcopy"
  exit 0
fi

echo "→ generate_appcast found at $GENERATE_APPCAST"

ARGS=()
if [[ -n "$ED_KEY_FILE" ]]; then
  ARGS+=("--ed-key-file" "$ED_KEY_FILE")
fi

"$GENERATE_APPCAST" "${ARGS[@]}" "$RELEASE_DIR"

# Copy the generated appcast to the source tree.
GENERATED_APPCAST="$RELEASE_DIR/appcast.xml"
if [[ -f "$GENERATED_APPCAST" ]]; then
  cp "$GENERATED_APPCAST" "$APPCAST_TARGET"
  echo "→ appcast.xml updated at $APPCAST_TARGET"
else
  echo "generate_appcast did not produce appcast.xml in $RELEASE_DIR" >&2
  exit 1
fi
