#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${BUILD_DIR:-$ROOT_DIR/build}"
APP_NAME="Keep Awake"
APP_DIR="$BUILD_DIR/$APP_NAME.app"

if ! xcrun --find swiftc >/dev/null 2>&1; then
    echo "Swift compiler not found."
    echo "Install Apple's Command Line Tools with: xcode-select --install"
    exit 1
fi

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

swiftc \
    "$ROOT_DIR/Sources/KeepAwake/main.swift" \
    -o "$APP_DIR/Contents/MacOS/KeepAwake" \
    -framework AppKit

cp "$ROOT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
plutil -lint "$APP_DIR/Contents/Info.plist" >/dev/null
codesign --force --deep --sign - "$APP_DIR"

echo "Built $APP_DIR"
