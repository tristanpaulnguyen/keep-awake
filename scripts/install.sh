#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL_DIR="${INSTALL_DIR:-$HOME/Applications}"
APP_NAME="Keep Awake"
BUILT_APP="$ROOT_DIR/build/$APP_NAME.app"
INSTALLED_APP="$INSTALL_DIR/$APP_NAME.app"

"$ROOT_DIR/scripts/build.sh"

osascript -e 'tell application id "au.com.tristan.keepawake" to quit' \
    >/dev/null 2>&1 || true
sleep 1

mkdir -p "$INSTALL_DIR"
rm -rf "$INSTALLED_APP"
ditto "$BUILT_APP" "$INSTALLED_APP"

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
    -f "$INSTALLED_APP"
mdimport -f "$INSTALLED_APP" >/dev/null 2>&1 || true
open "$INSTALLED_APP"

echo "Installed $INSTALLED_APP"
