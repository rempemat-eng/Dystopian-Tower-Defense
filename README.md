# Dustline

Hold the water depot at Deadwater Pass through ten convoys. Build on open ground, specialize five tower types, defend a winding freight road and decide when to salvage a wreck. The game uses an orthographic 3D battlefield and runs offline.

## Play

Import `project.godot` in **Godot 4.7.2 Standard**. Wait for asset import and press **F5**. No plug-ins are required. The included macOS preset targets Apple Silicon and Intel using the matching Godot export templates.

| Control | Action |
| --- | --- |
| 1–5, click or drag | Pick a tower and place on clear ground |
| Click a tower, then U or I | Choose a path, then U for the final overhaul |
| Click a wreck | Take 24 scrap plus 4 per passing ground vehicle, up to 44 |
| B | Double fire rate for five seconds once per wave |
| Space / F | Start a wave / toggle speed |
| Click the scrap count | Pause and review earnings and spending |
| P / H / M | Pause / field guide / sound |
| Esc | Deselect, go back or pause |
| F11 or Ctrl + Cmd + F | Toggle full screen |

The first nine clears pay 50 each. A Bowser leaves a wreck that slows traffic for eight seconds. Pickers can steal it. If it expires or the wave ends, you receive just 12. Tow hook marks pay separately on a kill. Selling returns 65% of the total invested, rounded down.

## Check from the project directory

```sh
bash test/check.sh
```

Engine and font notices are in `GODOT-NOTICES.txt` and `art/fonts/`. See [macOS export and verification](tools/README.md) for the universal build.

[Read the 0.3 review, screenshots and feature audit](REVIEW.md)
