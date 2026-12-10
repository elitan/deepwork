#!/bin/bash

set -euo pipefail

REPO="https://raw.githubusercontent.com/elitan/deepwork/main"
BIN_DIR="$HOME/bin"
LAUNCH_AGENTS="$HOME/Library/LaunchAgents"
PLIST="com.deepwork.enforce.plist"

mkdir -p "$BIN_DIR" "$LAUNCH_AGENTS"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fsSL "$REPO/deepwork" -o "$TMP_DIR/deepwork"
curl -fsSL "$REPO/deepwork-enforce" -o "$TMP_DIR/deepwork-enforce"
chmod +x "$TMP_DIR/deepwork" "$TMP_DIR/deepwork-enforce"

mv "$TMP_DIR/deepwork" "$BIN_DIR/deepwork"
mv "$TMP_DIR/deepwork-enforce" "$BIN_DIR/deepwork-enforce"
ln -sf "$BIN_DIR/deepwork" "$BIN_DIR/dw"

launchctl unload "$LAUNCH_AGENTS/$PLIST" 2>/dev/null || true

cat > "$LAUNCH_AGENTS/$PLIST" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.deepwork.enforce</string>
    <key>ProgramArguments</key>
    <array>
        <string>$BIN_DIR/deepwork-enforce</string>
    </array>
    <key>StartCalendarInterval</key>
    <array>
        <dict><key>Hour</key><integer>6</integer><key>Minute</key><integer>30</integer></dict>
        <dict><key>Hour</key><integer>20</integer><key>Minute</key><integer>30</integer></dict>
    </array>
    <key>StartInterval</key>
    <integer>300</integer>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF

launchctl load "$LAUNCH_AGENTS/$PLIST"

echo "Installed! Run: dw status"
case ":${PATH:-}:" in
    *":$BIN_DIR:"*) ;;
    *) echo "Note: $BIN_DIR is not in your PATH. Add 'export PATH=\"\$HOME/bin:\$PATH\"' to your shell profile." ;;
esac
