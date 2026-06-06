#!/usr/bin/env zsh
set -euo pipefail

agent_file="$HOME/Library/LaunchAgents/com.sarver.pin-dock-to-macbook.plist"
binary="$HOME/.config/pin-dock-to-macbook/bin/pin-dock-to-macbook"

launchctl bootout "gui/$(id -u)" "$agent_file" >/dev/null 2>&1 || true
rm -f "$agent_file" "$binary"

echo "Removed pin-dock-to-macbook."
