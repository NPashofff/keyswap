#!/bin/bash
# uninstall.sh — remove keyswap and restore the keyboard to its original state.

set -uo pipefail

BIN_DIR="$HOME/.local/bin"
AGENT="$HOME/Library/LaunchAgents/com.local.KeyRemapping.plist"
LABEL="com.local.KeyRemapping"

echo "==> Restoring original key mapping"
/usr/bin/hidutil property --set '{"UserKeyMapping":[]}' >/dev/null || true

echo "==> Unloading and removing the LaunchAgent"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$AGENT"

echo "==> Removing $BIN_DIR/keyswap"
rm -f "$BIN_DIR/keyswap"

echo ""
echo "Done. keyswap is uninstalled and all keys are back to normal."
echo "The PATH line in ~/.zprofile was left in place (harmless); remove it"
echo "manually if you want."
