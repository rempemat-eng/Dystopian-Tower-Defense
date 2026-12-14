# Dustline

Defend the water depot on Deadwater Pass. Ten road trains introduce bikes, tankers, salvage crews, gliders, tunnelling Augers and a final armored truck. Five towers each have two specialist paths and a unique third-level fitting per path.

## Play

Open `project.godot` in **Godot 4.7.2 Standard**, wait for import and press **F5**. The game runs offline.

| Control | Action |
|---|---|
| 1–5, click or drag | Place a tower on clear sand |
| Click tower, then U or I | Choose a path. Use U again for the capstone |
| T or target button | Cycle first, last, strongest or weakest within the tower’s specialist preference |
| Click wreck | Collect before a heavy crushes it or a Picker finishes hooking it |
| B, then click a road section | Spend one water on a spill. Esc cancels before spending |
| Space / F | Start next wave / switch between 1× and 2× |
| Scrap counter | Pause and check income and expenses |
| P / H / M | Pause / field guide / sound |
| Esc or secondary click | Clear selection. Esc also goes back or pauses |
| F11 or Control + Command + F | Toggle full screen |

Bikes pass queues on the shoulder. Brake lights identify packed vehicles taking 35% extra blast damage. Yellow-striped shoulders mark where Augers dive. Only Stovepipe misses Gliders.

Wrecks start at 6 scrap. Every passing light ground vehicle adds 4 up to 22. Intact wrecks settle at full value between waves. A Picker takes two seconds to attach. Destroy it, use Cable shear or open the spillway to recover a tow. Once per wave the spillway slows traffic in a 4 m radius for 5 seconds and interrupts the Toll collector’s ram. You must keep one water.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH. See [Mac export instructions](tools/README.md) for universal builds. Engine and font notices live in `GODOT-NOTICES.txt` and `art/fonts/`.

See the [0.4 report and screenshots](REVIEW.md), [design audit](AUDIT.md) and [one-page campaign proposal](PLAN.md).
