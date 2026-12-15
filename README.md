# Better Windows

A tiny macOS menu bar app that arranges windows from the keyboard.

Press <kbd>⌃⌥M</kbd> and Better Windows takes over the front window until you press <kbd>esc</kbd>, press a key it doesn't know, click somewhere, or wait five seconds:

| Key | Action |
|---|---|
| <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Nudge the window in that direction, 10 pt by default (hold to keep moving) |
| <kbd>⌘</kbd> + <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Left, right, top or bottom half of the screen |
| <kbd>⌘←</kbd> then quickly <kbd>⌘↑</kbd> | Quarter (any horizontal + vertical pair) |
| <kbd>⌥</kbd> + <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Move to the next display in that direction, keeping the window's relative size and position |
| <kbd>↩</kbd> | Maximize, or restore if already maximized |
| <kbd>Space</kbd> | Center without resizing |
| <kbd>⌫</kbd> | Restore the size and position the window had before Better Windows first touched it |
| <kbd>esc</kbd> | Done |

Both the shortcut and the nudge step can be changed in **Settings…** in the menu bar. Click the shortcut field and press the new combination; it needs <kbd>⌘</kbd> or <kbd>⌃</kbd>, because macOS no longer allows global shortcuts with only <kbd>⌥</kbd>. The nudge step goes from 1 to 200 pt.

Every action keeps the mode open, so you can chain them: <kbd>⌃⌥M</kbd> <kbd>⌥→</kbd> <kbd>⌘←</kbd> moves a window to the right display and puts it on the left half.

## Why

I used [Moom](https://manytricks.com/moom/) for exactly this. Better Windows is the single-purpose replacement, a sibling of [Better Keyboard](https://github.com/5minpause/Better-Keyboard).

## Requirements

- macOS 15 or later
- Accessibility access (System Settings → Privacy & Security → Accessibility). Moving other apps' windows isn't possible without it.

## How it works

- <kbd>⌃⌥M</kbd> is a Carbon hotkey (`RegisterEventHotKey`).
- While the mode is active, a `CGEventTap` captures the mode keys and swallows them. The tap only exists while the mode is active; outside of it Better Windows sees no keystrokes at all. The tap is needed because macOS refuses Carbon hotkeys whose only modifier is <kbd>⌥</kbd>.
- Windows are read and moved through the Accessibility API (`AXUIElement`). Size is set, then position, then size again, so apps with minimum sizes still land in place. `AXEnhancedUserInterface` is switched off while resizing, because it makes Chromium and Electron apps animate and drift.
- Windows that can't be resized are centered in the target area. Full-screen windows are left alone.
- The app is not sandboxed, because Accessibility control doesn't work from inside the App Sandbox.

## Development

```sh
swift test                                        # geometry, key bindings, history
xcodebuild -project "Better Windows.xcodeproj" -scheme "Better Windows" build
```

The pure logic in `Better Windows/Core` is compiled into the app and into a small Swift package for the tests.

macOS ties the Accessibility grant to the code signature. Development builds signed with the same team keep the grant. If moving windows stops working after a rebuild, remove the app from the Accessibility list and add it again.

## Releasing

Same as Better Keyboard. One-time setup:

```sh
xcrun notarytool store-credentials better-windows --apple-id <apple-id> --team-id <team-id>
```

Then bump `MARKETING_VERSION` and run `scripts/release.sh` (or `--skip-publish` to build and notarize only). `NOTARY_PROFILE=better-keyboard scripts/release.sh` reuses Better Keyboard's credentials.

## License

[MIT](LICENSE)
