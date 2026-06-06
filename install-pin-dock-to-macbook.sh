#!/usr/bin/env zsh
set -euo pipefail

config_dir="$HOME/.config/pin-dock-to-macbook"
source_file="$config_dir/pin-dock-to-macbook.swift"
install_dir="$config_dir/bin"
binary="$install_dir/pin-dock-to-macbook"
agent_dir="$HOME/Library/LaunchAgents"
agent_file="$agent_dir/com.sarver.pin-dock-to-macbook.plist"

if ! command -v swiftc >/dev/null 2>&1; then
  echo "swiftc is not available. Install Xcode Command Line Tools first: xcode-select --install" >&2
  exit 1
fi

if [[ ! -f "$source_file" ]]; then
  echo "Missing source file: $source_file" >&2
  exit 1
fi

mkdir -p "$install_dir" "$agent_dir"
swiftc "$source_file" -o "$binary"
chmod +x "$binary"

cat > "$agent_file" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.sarver.pin-dock-to-macbook</string>
  <key>ProgramArguments</key>
  <array>
    <string>$binary</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>$HOME/Library/Logs/pin-dock-to-macbook.log</string>
  <key>StandardErrorPath</key>
  <string>$HOME/Library/Logs/pin-dock-to-macbook.err</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)" "$agent_file" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$(id -u)" "$agent_file"
launchctl enable "gui/$(id -u)/com.sarver.pin-dock-to-macbook"

echo "Installed and started: com.sarver.pin-dock-to-macbook"
echo "If macOS asks for Accessibility permission, grant it to the helper or Terminal/Codex app that launched it."
