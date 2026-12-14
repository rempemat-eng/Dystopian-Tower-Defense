# Dustline · 1.0 RC1

Protect a water main from the canyon reservoir to the harbour. Leave a Bowser wreck on the road to slow a convoy and earn more scrap, or pull it clear before a Picker hooks it or a heavy crushes it. Four stops, forty waves, six towers, three difficulties and four local challenges. Plays offline.

![Low Tide Works, wave ten](review/Works-Medium.png)

## Play

Open `project.godot` in **Godot 4.7.2 Standard** and press **F5** after import. On a Mac, extract the universal ZIP in Finder and open **Dustline.app**. This is an ad hoc signed test build. If Gatekeeper blocks it, record the message and run the Godot project.

On first launch press Space, place a tower at the bend and start the convoy. At the next stop, follow the local equipment drill. Campaign lets you choose any stop. Clear a stop to open its challenge. Stars unlock workshop fittings. A regular Works clear plays the ending.

**P** freezes a live wave. **Campaign → Continue** or **Main menu → Continue** restores your last build. Leaving during combat rolls back to dispatch, including purchases and water spent during that wave. The next new run asks before replacing a checkpoint. Settings, progress and one run live in `user://profile.json`.

## Controls

| Input | Action |
|---|---|
| Space or Enter · F | Start the highlighted run or next wave · Switch 1× and 2× |
| Click, drag or 1–5 · 6 at Salt | Choose a tower and place on open ground. At Salt use the numbered pads. The sixth card is the Axle counter. |
| Select tower · U / I · T | Choose the upper or lower branch, then U for the capstone. T cycles target priority on aimed towers. Stripes mark half Stovepipe blast radius behind cover. |
| Click a wreck · V · R | Salvage before a hook finishes. V toggles automatic collection of safe wrecks. R switches the selected Tow hook’s reel. |
| B, then click the road | Spill once per wave. Water slows ground traffic, cuts a tow and can interrupt a repair or boss warning. Blue grates widen and lengthen the pool. |
| G at the Cut | Aim the fan between waves. Click the direction to set. |
| C at Salt or the Works | Lift a loose wreck at full value or select a bank to keep dry for 16 s. Once per wave. |
| J · Click scrap | Buy one water from wave seven at the displayed price · Inspect the ledger |
| Esc · Secondary click | Cancel, go back or pause · Cancel selection. Control-click works on Mac. |
| P · M · H · L | Pause · Mute · Quick help during play · Field guide |
| F11 or Control + Command + F · F3 | Toggle fullscreen · Show FPS, mean and peak frame time, renderer, active preset and resolution |

## Five-minute Mac test

Use a disposable run on **Low Tide Works**. Keep a checkpoint you care about. For function keys try Fn if macOS intercepts them.

| Minute | Action | Record |
|---|---|---|
| 0–1 | Launch cold. Press F3. | Gatekeeper message, renderer, window and world size. Check that the title truck and horizon appear. |
| 1–2 | In Settings try High, Medium and Low. Switch fullscreen and 90% / 115% UI. | Look for a blank world, bad depth, clipped text or clicks landing off-centre. Check the active preset under Graphics. |
| 2–3 | Start a wave. Try the trackpad, F, P and M. | F3 FPS, average and peak ms at both speeds. Listen for dropouts and check that the road freezes on pause. |
| 3–4 | Try the pump drill. C then bank 1. Enable safe markers. | Verify the wet shoulder drains, the Tender queues and the road stays visible. Check the numbered bank, timer and Spillway. |
| 4–5 | Change preset in a paused wave, then resume. Return to Campaign, quit and relaunch. | Confirm saved settings and Continue at the start of the wave with the expected build and balances. |

Please include Mac model and chip, RAM, macOS, screen scaling, fullscreen state, preset, automatic setting, wave and an F3 capture. If you have a late checkpoint, repeat at wave ten.

## Known issues

- The Intel and Apple silicon slices have passed package checks. Actual Mac performance, input and audio are unverified. This build lacks Apple notarization.
- Automatic mode drops one tier after three consecutive slow seconds during combat. It stays down for the session. Click a preset to retry. Low preserves the HUD and bank markers, with coarser silhouettes. Older GPUs may still miss 50 FPS.
- The Pass and Cut can punish wave nine more than a well-rehearsed finale. The Pass challenge still asks for 32 manual pickups. See the [release report](REVIEW.md) and [cold review](AUDIT.md).

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to the executable. Set `FULL_MATRIX=1` to include challenges and 120 campaigns, and `FULL_SPEED=1` for 2× checkpoint comparisons. With a display, `godot -s test/world_cache_test.gd` compares cached and live terrain. `godot -s test/adaptive_test.gd` deliberately delays frames to exercise fallback.

For live profiling use `godot --resolution 1280x720 -s test/performance.gd -- --tier=2`. Choose 2, 1 or 0 for High, Medium or Low. Add `--matched` for three simulation ticks per presentation and `--stop=1` for just the Cut. CSV output goes under `user://dustline-frame-*`. The simulation scan alone works headless. See the [Mac build instructions](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.0-rc1/tools/README.md), `GODOT-NOTICES.txt` and the font license in `art/fonts/`.
