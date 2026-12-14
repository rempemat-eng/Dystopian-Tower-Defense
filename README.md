# Dustline · 0.5

Hold the last water depot on Deadwater Pass. Ten fixed convoys cross one 2.5D desert map in about thirteen minutes at 1×. Build five types of tower, pick one of two refit paths for each and decide when to cash in a roadblock.

## Play

**Source** — Open `project.godot` in **Godot 4.7.2 Standard**, wait for import and press **F5**. The game runs offline with the Compatibility renderer.

**Mac test build** — Extract the release ZIP in Finder and open **Dustline.app**. The bundle includes Apple silicon and Intel executables. It is ad hoc signed and lacks Apple notarization. Gatekeeper may block launch. If that happens, record the message and use the source instructions above.

| Control | Action |
|---|---|
| 1–5, click or drag | Place on open sand. A preview shows coverage and obstructions. |
| Select a tower, U or I | Pick a refit path. U buys its final fitting. |
| T or target button | Cycle first, last, strongest and weakest within specialist preferences. |
| Click a wreck | Collect before the Picker finishes its two-second hook or a heavy crushes it. |
| B, then click the road | Spend one water on a spill. Esc cancels before spending. |
| Space / F | Send the next convoy / toggle 1× and 2×. |
| Scrap counter | Pause and inspect the ledger. |
| P / H / M | Pause / field guide / mute. |
| Esc or secondary click | Cancel a selection. Esc also goes back or pauses. |
| F11 or Control + Command + F | Toggle fullscreen. |
| F3 | Toggle frame timing, renderer and resolution. |

A Bowser wreck starts at 18 scrap. Each light ground vehicle crossing adds 6 up to 42. Click loose wrecks before launching again. Any left at launch or at the end of the run are lost. If a Picker has already pulled away, destroy it, use Cable shear or spill water on it, then click the dropped wreck.

One spill per wave slows ground traffic by 70%, cuts cables and interrupts a ram. Keep at least one water. Aim anywhere along the road for 5 seconds within 4 m or use a blue valve for 10 seconds within 5.5 m. Brake lights flag packed vehicles taking 35% extra blast damage. A hot engine resists further slows. Augers dive between yellow markers. Cover the ridge before wave eight. Stovepipe cannot hit Gliders.

**Progress** — Continue restores the latest build phase. Quitting in combat restarts that wave from its pre-launch checkpoint. The local profile in `user://profile.json` also stores settings, training completion and best results. Earn a star for clearing, another for at least 10 water and another for saving 20 wrecks in that clear.

## Five-minute Mac test

Use a fresh run for the tutorial if available. Keep any existing checkpoint you want to preserve.

| Minute | What to try | What to record |
|---|---|---|
| 0–1 | Cold launch. Press F3 or Fn + F3 if Mission Control takes the key. | Launch warning, renderer and driver, window and world sizes. Check for black terrain or missing models. |
| 1–2 | Open Settings. Toggle fullscreen, try 90% and 115% UI and switch on colour-blind markers. | Look for clipped labels, misplaced clicks and unreadable signs on a Retina display. |
| 2–3 | Place a Stovepipe at the suggested bend. Launch with Space. Try the trackpad, F, P and M. | Compare FPS, average and peak frame time at 1× and 2×. Check pause, music transition and mute. |
| 3–4 | Launch wave two. In the drill, press B, hit the middle valve and collect the freed wreck. If already trained, try it in live traffic. | Check the cable, payout and effects volume. Practice leaves the run untouched. A live spill costs one water. |
| 4–5 | Pause, visit Settings, change music and effects separately, return to the menu, quit, relaunch and Continue. | Check settings and the pre-launch wave, towers, scrap and water. Record any hitch or audio dropout. |

Send the Mac model, chip, RAM, macOS version, display and scaling, window mode, shadow setting, F3 screenshot during play, wave and steps to reproduce any issue. F3 reports wall-clock intervals over roughly half a second. The world renders at 1280 × 720 independent of the window.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to the executable. The optional opening sweep runs with `godot --headless -s test/openings.gd` and again with `-- rounded` appended. See [Mac export instructions](tools/README.md). Engine and font notices live in `GODOT-NOTICES.txt` and `art/fonts/`.

[0.5 review and balance tables](REVIEW.md) · [Design audit](AUDIT.md) · [Campaign proposal](PLAN.md)
