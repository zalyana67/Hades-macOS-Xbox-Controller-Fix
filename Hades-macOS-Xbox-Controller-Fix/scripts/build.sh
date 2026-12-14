#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SDL_VERSION="release-2.32.10"
SDL_REPO="https://github.com/libsdl-org/SDL.git"
SOURCE_DIR="${ROOT_DIR}/.deps/SDL"
BUILD_DIR="${ROOT_DIR}/.build"
OUTPUT_DIR="${ROOT_DIR}/build"

for tool in git cmake xcrun; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Error: '$tool' is required but was not found." >&2
    exit 1
  fi
done

mkdir -p "${ROOT_DIR}/.deps" "$BUILD_DIR" "$OUTPUT_DIR"

if [[ ! -d "${SOURCE_DIR}/.git" ]]; then
  echo "Cloning official SDL source (${SDL_VERSION})..."
  git clone --depth 1 --branch "$SDL_VERSION" "$SDL_REPO" "$SOURCE_DIR"
else
  echo "Using existing SDL source checkout: ${SOURCE_DIR}"
  git -C "$SOURCE_DIR" fetch --depth 1 origin "$SDL_VERSION"
  git -C "$SOURCE_DIR" checkout --detach FETCH_HEAD
fi

echo "Configuring universal macOS build..."
cmake -S "$SOURCE_DIR" -B "$BUILD_DIR" \
  -DSDL_SHARED=ON \
  -DSDL_STATIC=OFF \
  -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" \
  -DCMAKE_BUILD_TYPE=Release

echo "Building SDL..."
cmake --build "$BUILD_DIR" --config Release --parallel

LIBRARY="${BUILD_DIR}/libSDL2-2.0.0.dylib"
if [[ ! -f "$LIBRARY" ]]; then
  echo "Error: expected SDL library not found at: $LIBRARY" >&2
  echo "Inspect the build directory; the SDL CMake output layout may have changed." >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"
cp "$LIBRARY" "${OUTPUT_DIR}/libSDL2-2.0.0.dylib"

echo
echo "Build complete:"
echo "  ${OUTPUT_DIR}/libSDL2-2.0.0.dylib"
echo
file "${OUTPUT_DIR}/libSDL2-2.0.0.dylib"
