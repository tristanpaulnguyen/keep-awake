#!/bin/zsh

set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-$HOME/Applications}"
INSTALLED_APP="$INSTALL_DIR/Keep Awake.app"

osascript -e 'tell application id "au.com.tristan.keepawake" to quit' \
    >/dev/null 2>&1 || true
sleep 1

rm -rf "$INSTALLED_APP"
echo "Removed $INSTALLED_APP"
