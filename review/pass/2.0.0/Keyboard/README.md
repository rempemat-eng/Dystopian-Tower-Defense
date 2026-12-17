# Keyboard controls

Open **Settings → Key bindings** from the title or a paused shift. Click a key, or use Tab and Enter. Press a free letter or number from 1 to 9. A brass mark shows a changed key. If a shortcut is taken, the panel names the action that owns it and waits for a different key. Esc cancels the edit. **Restore default keys** asks before replacing the layout. Changes save immediately.

[Changing speed from F to W](Keyboard.png) · [Trying B while it belongs to the Spillway](Conflict.png)

The 23 road shortcuts use the same defaults on all 16 stops. F changes speed, C operates the local equipment, T changes target, K tilts the camera. Mac Delete and forward Delete both sell the selected post. The panel accepts a physical key event when a keyboard supplies no Latin key label. Ctrl + Cmd + F remains the macOS full-screen control.

Menu navigation, camera movement, zoom, Shift + arrows, Shift + Enter and system shortcuts stay fixed. Menu shortcuts still work in menus. The old standalone regional test scenes keep their original controls. The key editor covers individual keys only. An invalid saved layout restores standard keys without touching other preferences or campaign progress.

## Checks

- `godot --headless -s test/key_bindings_test.gd` passed 753 checks covering both controller mappings, invalid save data, focus, non-overlapping controls, cancellation, conflict feedback, physical-only input, reload and confirmed reset. The two images add two checks. To recapture both run `godot --windowed --resolution 1920x1080 -s test/key_bindings_test.gd -- photos`.
- `godot --headless -s test/key_routes_test.gd` passed 1,216 checks. These include all 960 survey checks for Fit and Play at three tilts on every stop. At Standard Fit, each stop also exercises remapped crew selection, speed, shared upgrades, alternate refit paths, targeting, retired-key suppression, sale and the exact refund using the in-game controllers.
- Captures and tests ran on Linux. The synthetic Mac Delete check exercises the same Godot event path. A physical Mac keyboard remains to be checked.
