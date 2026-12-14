#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HADES_APP="${HADES_APP:-/Applications/Hades.app}"
SDL_RELATIVE="Contents/Game/Game.macOS.app/Contents/MacOS/SDL2.framework/Versions/A/SDL2"
TARGET="${HADES_APP}/${SDL_RELATIVE}"
BACKUP="${TARGET}.backup-original"
NEW_LIBRARY="${ROOT_DIR}/build/libSDL2-2.0.0.dylib"
EXPECTED_ID="@rpath/SDL2.framework/Versions/A/SDL2"

if pgrep -x "Hades" >/dev/null 2>&1; then
  echo "Error: Hades appears to be running. Quit Hades before installing." >&2
  exit 1
fi

if [[ ! -d "$HADES_APP" ]]; then
  echo "Error: Hades app not found: $HADES_APP" >&2
  echo 'Set HADES_APP="/path/to/Hades.app" and try again.' >&2
  exit 1
fi

if [[ ! -f "$TARGET" ]]; then
  echo "Error: SDL2 framework binary not found at:" >&2
  echo "  $TARGET" >&2
  echo "Your Hades version may use a different app layout." >&2
  exit 1
fi

if [[ ! -f "$NEW_LIBRARY" ]]; then
  echo "Error: built SDL library not found. Run scripts/build.sh first." >&2
  exit 1
fi

if [[ -e "$BACKUP" ]]; then
  echo "Error: backup already exists; refusing to overwrite it:" >&2
  echo "  $BACKUP" >&2
  echo "If this is a previous installation, use scripts/uninstall.sh first." >&2
  exit 1
fi

echo "Checking architectures..."
file "$NEW_LIBRARY"
if ! lipo -verify_arch arm64 x86_64 "$NEW_LIBRARY" >/dev/null 2>&1; then
  echo "Error: built SDL library is not universal (arm64 + x86_64)." >&2
  exit 1
fi

echo "Backing up original SDL2 binary..."
sudo cp -p "$TARGET" "$BACKUP"

restore_on_error() {
  echo "Installation failed; attempting to restore the original SDL2 binary..." >&2
  sudo cp -p "$BACKUP" "$TARGET" || true
}
trap restore_on_error ERR

echo "Installing replacement..."
sudo cp "$NEW_LIBRARY" "$TARGET"
sudo install_name_tool -id "$EXPECTED_ID" "$TARGET"

echo "Installed SDL2 identifier:"
otool -D "$TARGET"

trap - ERR
echo
echo "Installation complete. Original backup:"
echo "  $BACKUP"
echo "Launch Hades and test the controller. If it does not work, run scripts/uninstall.sh."
