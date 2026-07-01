#!/usr/bin/env bash
# Bumps MARKETING_VERSION (and CURRENT_PROJECT_VERSION) in project.yml.
#
# Usage:
#   scripts/bump-version.sh 1.2.3            # set marketing version, auto build
#   scripts/bump-version.sh 1.2.3 42         # set marketing version + build 42
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_FILE="$ROOT_DIR/project.yml"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <version> [build-number]" >&2
  exit 64
fi

VERSION="$1"

if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version must be semantic (x.y.z), got: $VERSION" >&2
  exit 65
fi

CURRENT_BUILD="$(awk -F'"' '/CURRENT_PROJECT_VERSION/ {print $2; exit}' "$PROJECT_FILE")"
BUILD="${2:-$((CURRENT_BUILD + 1))}"

# Replace MARKETING_VERSION and CURRENT_PROJECT_VERSION lines.
if [[ "$(uname -s)" == "Darwin" ]]; then
  sed -i '' -E "s/MARKETING_VERSION: \"[^\"]+\"/MARKETING_VERSION: \"$VERSION\"/" "$PROJECT_FILE"
  sed -i '' -E "s/CURRENT_PROJECT_VERSION: \"[^\"]+\"/CURRENT_PROJECT_VERSION: \"$BUILD\"/" "$PROJECT_FILE"
else
  sed -i -E "s/MARKETING_VERSION: \"[^\"]+\"/MARKETING_VERSION: \"$VERSION\"/" "$PROJECT_FILE"
  sed -i -E "s/CURRENT_PROJECT_VERSION: \"[^\"]+\"/CURRENT_PROJECT_VERSION: \"$BUILD\"/" "$PROJECT_FILE"
fi

echo "Bumped SnapGrid to $VERSION (build $BUILD) in $(basename "$PROJECT_FILE")"
echo "Regenerate the project with:  xcodegen generate"
