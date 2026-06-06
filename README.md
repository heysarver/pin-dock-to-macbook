# Pin Dock to MacBook Display

This is a tiny local helper for multi-monitor Macs where the Dock jumps to an external display when the cursor touches the bottom edge.

It does not modify Dock preferences, kill the Dock, disable SIP, or use private APIs. It watches the cursor and nudges it upward if it reaches the bottom few pixels of any non-built-in display. That prevents macOS from seeing the bottom-edge cursor pressure that moves the Dock.

The helper does not move the cursor while a mouse button is held down, so bottom-edge window resizing and dragging can still work normally.

## Install

```zsh
~/.config/pin-dock-to-macbook/install-pin-dock-to-macbook.sh
```

If macOS prompts for Accessibility permission, grant it to the helper or the app that launched it.

## Tune

The defaults are intentionally small:

- `DOCK_PIN_GUARD_POINTS=3`: bottom-edge band to protect on external displays.
- `DOCK_PIN_LIFT_POINTS=16`: how far to lift the cursor.
- `DOCK_PIN_INTERVAL=0.04`: polling interval in seconds.

To change these permanently, edit the LaunchAgent created at:

```text
~/Library/LaunchAgents/com.sarver.pin-dock-to-macbook.plist
```

## Uninstall

```zsh
~/.config/pin-dock-to-macbook/uninstall-pin-dock-to-macbook.sh
```

## Notes

- This targets the built-in MacBook display using `CGDisplayIsBuiltin`.
- If you run in clamshell mode with the MacBook display off, the helper has no built-in display to protect and does nothing.
- If a bottom-edge workflow still feels too sensitive, lower `DOCK_PIN_GUARD_POINTS`.
