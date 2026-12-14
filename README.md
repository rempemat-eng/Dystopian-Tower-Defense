# Dustline · 1.3 STUDY

Protect a water main from the canyon reservoir to the harbour. Leave a Bowser wreck on the road to slow a convoy and earn more scrap, or pull it clear before a Picker hooks it or a heavy crushes it. Four stops, forty waves, six towers, three difficulties and four local challenges. Plays offline.

![Low Tide Works, Green water](review/v1.3/live/Works-Play.png)

## Play

Open `project.godot` in **Godot 4.7.2 Standard** and press **F5** after import. On a Mac, extract the universal ZIP in Finder and open **Dustline.app**. This is an ad hoc signed test build. If Gatekeeper blocks it, record the message and run the Godot project.

On first launch press Space, place a tower by the crossing and start the convoy. At the next stop, follow the local equipment drill. Campaign lets you choose any stop. Clear a stop to open its challenge. Stars unlock workshop fittings. A regular Works clear plays the ending.

**P** freezes a live wave. **Campaign → Continue** or **Main menu → Continue** restores your last build. Leaving during combat rolls back to dispatch, including purchases and water spent during that wave. The next new run asks before replacing a checkpoint. Settings, progress and one run live in `user://profile.json`.

**Upgrading from 1.1 or 1.2** keeps your checkpoint, route and equipment. Version 1.3 changes the art and the in-world indicators. Survey corners mark a selected tower. A fine dashed line traces its range. The stencil shows 1ST, LAST, MAX or MIN for first, last, strongest or weakest. A small chevron picks out its target. Five ticks show the health of a damaged, targeted or inspected vehicle. Final threats get ten. A brass line shows delay and a nut marks a scrap bonus. See [comparisons and frame times](REVIEW.md).

**Upgrading from 1.0 or earlier** keeps your route records, discoveries, settings and challenge wins. The old roads are gone, so the game retires the active checkpoint and shows a message on the title screen. The placement drills reopen. Copy your profile before upgrading if you want to return to the old roads.

## Finding your way

Play opens at **165%** centred on each stop’s first working area. Click the percentage to fit the whole board at **100%**. Click it again to return to Play. Practice demonstrations frame the whole road and return to Play on completion.

| Stop | What to watch | Third star objective |
|---|---|---|
| Deadwater Pass | A load in the yellow box affects both passes of the convoy. Watch for a heavy on either arm. | Save 33 wrecks. |
| Limekiln Cut | Defend both sides of the scale or cover consecutive hairpins from the bench. Aim the fan before dispatch. | Keep waves nine and ten leak-free. |
| Salt Exchange | Gates close from the south. The crane can save a load while its queue is held. | Allow at most two rebuilds. |
| Low Tide Works | Bank 2 floods beneath the bridge. The pump dries a bank. The Spillway cannot reach the elevated deck. | Stop every Tender. |

A clear earns a star. Keep at least 10, 11, 12 or 13 water respectively for a second. The local objective earns an independent star. Challenge runs are recorded separately.

## Controls

| Input | Action |
|---|---|
| Space or Enter · F | Start the highlighted run or next wave · Switch 1× and 2× |
| Wheel, pinch, + / − | Zoom from the full board up to 3×. The wheel and pinch follow the pointer. |
| Middle drag, two-finger scroll, arrows | Pan while zoomed. Select an edge alert to inspect a threat or a contested load. |
| Home, 0, double middle click | Fit the map. Click the zoom percentage to switch between Fit and Play. |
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

Use a disposable profile or back up your existing checkpoint before launching. Try **Low Tide Works**. For function keys try Fn if macOS intercepts them.

| Minute | Action | Record |
|---|---|---|
| 0–1 | Launch cold. Press F3. | Gatekeeper message, renderer, window and world size. Check the title truck, type and guide portraits at native size. |
| 1–2 | In Settings try High, Medium and Low. Switch fullscreen and 90% / 115% UI. | Look for a blank world, bad depth, clipped text or clicks landing off-centre. Check the active preset under Graphics. |
| 2–3 | Start a wave. Pinch towards the bridge, scroll with two fingers, click an edge alert and press 0. Click 100% to return to Play. Try F, P and M. | F3 FPS, average and peak ms at both speeds. Listen for dropouts and check that the road freezes on pause. |
| 3–4 | Try the pump drill. C then bank 1. Enable safe markers. | Verify that the pump drains the shoulder. Select a tower at fit and at 300%. Check the survey corners, pointer alignment and target chevron. |
| 4–5 | Change preset in a paused wave, then resume. Return to Campaign, quit and relaunch. | Confirm saved settings and Continue at the start of the wave with the expected build and balances. |

Please include Mac model and chip, RAM, macOS, screen scaling, fullscreen state, preset, automatic setting, wave and an F3 capture. If you have a late checkpoint, repeat during Green water, wave nine.

## Known issues

- The Intel and Apple silicon slices have passed package checks. Actual Mac performance, input and audio are unverified. This build lacks Apple notarization.
- Automatic mode drops one tier after three consecutive slow seconds during combat. It stays down for the session. Click a preset to retry. All three settings draw at the window’s physical resolution inside its 16:9 play area. Low simplifies effects and lighting. On a slower GPU, try a smaller window.
- Play crops the outer approaches. Use edge alerts or Home to see what is coming. The Runner can still be hard to separate from a truck in deep shade at Fit. Fine lettering and wires can fall below one pixel.
- A concentrated Stovepipe and Sky dish defence still works well at both inland stops. The Works is generous on Relief. The [release report](REVIEW.md) includes matched Linux frame times for all three presets. The [1.1 balance tables](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.1-rc1/REVIEW.md) cover these rules.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to the executable. Set `FULL_MATRIX=1` to include challenges and 120 campaigns, and `FULL_SPEED=1` for 2× checkpoint comparisons. With a display, `godot -s test/sharpness_test.gd` checks native sizing, presets and camera changes. `godot -s test/world_cache_test.gd` compares cached and live terrain. `godot -s test/adaptive_test.gd` deliberately delays frames to exercise fallback.

For live profiling use `godot --resolution 1280x720 -s test/performance.gd -- --tier=2`. Choose 2, 1 or 0 for High, Medium or Low. Use `--matched --tiers` to compare all three presets with three simulation ticks per rendered frame. Add `--stop=1` for just the Cut. CSV output goes under `user://dustline-frame-*`. The simulation scan alone works headless. See the [Mac build instructions](tools/README.md), `GODOT-NOTICES.txt` and the font license in `art/fonts/`.
