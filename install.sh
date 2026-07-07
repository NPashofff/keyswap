#!/bin/bash
# install.sh — install keyswap and enable it at every login.
#
# What it does:
#   1. copies ./keyswap to ~/.local/bin/keyswap (and makes it executable)
#   2. adds ~/.local/bin to PATH via ~/.zprofile if it isn't there already
#   3. writes a LaunchAgent that runs `keyswap on` at login
#   4. loads the agent now, so the swap is active immediately
#
# Re-running it is safe (idempotent).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
AGENT="$HOME/Library/LaunchAgents/com.local.KeyRemapping.plist"
LABEL="com.local.KeyRemapping"

echo "==> Installing keyswap to $BIN_DIR"
mkdir -p "$BIN_DIR"
install -m 0755 "$SCRIPT_DIR/keyswap" "$BIN_DIR/keyswap"

# Ensure ~/.local/bin is on PATH for future login shells (zsh is macOS default).
if ! echo "$PATH" | tr ':' '\n' | grep -qx "$BIN_DIR"; then
  if ! grep -qs '\.local/bin' "$HOME/.zprofile" 2>/dev/null; then
    echo "==> Adding $BIN_DIR to PATH in ~/.zprofile"
    printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.zprofile"
    echo "    (open a new terminal or run: source ~/.zprofile)"
  fi
fi

echo "==> Writing LaunchAgent $AGENT"
mkdir -p "$(dirname "$AGENT")"
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$BIN_DIR/keyswap</string>
        <string>on</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
PLIST

echo "==> Loading the agent"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT"

echo ""
echo "Done. The § and \` keys are now swapped on the built-in keyboard."
echo "Test it: the top-left key (below Esc) should type \`, and the key next"
echo "to left Shift should type §."
echo ""
echo "Manage it any time:  keyswap on | off | status"
echo ""
echo "If the swap is NOT applied, macOS may need one-time permission:"
echo "  System Settings > Privacy & Security > Input Monitoring -> enable /bin/bash"
echo "  then run:  keyswap on"
