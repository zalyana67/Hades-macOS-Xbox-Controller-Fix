#!/usr/bin/env bash
set -euo pipefail

HADES_APP="${HADES_APP:-/Applications/Hades.app}"
SDL_RELATIVE="Contents/Game/Game.macOS.app/Contents/MacOS/SDL2.framework/Versions/A/SDL2"
TARGET="${HADES_APP}/${SDL_RELATIVE}"
BACKUP="${TARGET}.backup-original"

if pgrep -x "Hades" >/dev/null 2>&1; then
  echo "Error: Hades appears to be running. Quit Hades before restoring." >&2
  exit 1
fi

if [[ ! -f "$BACKUP" ]]; then
  echo "Error: original backup not found:" >&2
  echo "  $BACKUP" >&2
  exit 1
fi

echo "Restoring original SDL2 binary..."
sudo cp -p "$BACKUP" "$TARGET"

echo "Restored. The backup has been kept at:"
echo "  $BACKUP"
echo "Remove it manually only after confirming Hades works normally."
