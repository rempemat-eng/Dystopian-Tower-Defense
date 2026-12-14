# Dustline · 0.6

Keep a patched water main running across two industrial stops. Defend the reservoir at **Deadwater Pass** or hold two freight queues above the weighbridge at **Limekiln Cut**. Each has ten authored waves, about 13 minutes of traffic at 1×, five towers and two refit paths per tower.

## Play

**Source** — Open `project.godot` in **Godot 4.7.2 Standard**, wait for import and press **F5**. The game runs offline with the Compatibility renderer.

**Mac test build** — Extract the release ZIP in Finder and open **Dustline.app**. The bundle includes Apple silicon and Intel executables. It is ad hoc signed and lacks Apple notarization. Gatekeeper may block launch. If that happens, record the message and use the source instructions above.

**Campaign** opens the route. Select either open stop, choose a difficulty and fit a workshop part before departure. Salt Exchange and Low Tide Works are locked concepts. **Quick Play** starts the Pass on Standard with stock equipment. **Continue** restores the latest build phase.

| Control | Action |
|---|---|
| 1–5, click or drag | Place on open ground. A preview shows coverage and obstructions. |
| Select a tower, U or I | Pick a refit path. U buys its final fitting. |
| T or target button | Cycle first, last, strongest and weakest within specialist preferences. |
| Click a wreck | Collect before the Picker finishes its hook or a heavy crushes it. |
| R on a Tow hook | Toggle its reel. One unclaimed wreck in range takes 2.25 s. A Picker interrupts it. |
| G or click the fan, then click a direction | Aim the Cut’s crosswind between waves. Bright edges mark the covered road. |
| B, then click the road | Spend one water on a spill. Esc cancels before spending. |
| Space / F | Send the next convoy / toggle 1× and 2×. |
| Scrap counter | Pause and inspect the ledger. |
| P / H / M | Pause / field guide / mute. |
| Esc or secondary click | Cancel a selection. Esc also goes back or pauses. |
| F11 or Control + Command + F | Toggle fullscreen. |
| F3 | Toggle frame timing, renderer and resolution. |

A Bowser wreck starts at 18 scrap. Each light ground vehicle crossing adds 6 up to 42. Click loose wrecks before launching again. Any left at launch or at the end of the run are lost. If a Picker has already pulled away, destroy it, use Cable shear or spill water on it, then click the dropped wreck.

With stock fittings, one spill per wave slows ground traffic by 70%, cuts cables and interrupts a ram. Keep at least one water. Aim anywhere along the road for 5 seconds within 4 m or use a blue valve for 10 seconds within 5.5 m. Brake lights flag packed vehicles taking 35% extra blast damage. A hot engine resists further slows. Augers dive between yellow markers. Cover the ridge before wave eight. Stovepipe cannot hit Gliders.

**Limekiln Cut** — Check the high and rail grade dispatch signs for ground traffic and tipper counts. A crossed eye marks lime dust. It blocks direct ground shots longer than 3 m for up to 3 seconds. Stovepipe can lob shells over it. The fan stops new deposits in its arc and removes the Runner’s shoulder boost there. The fan drill before wave two keeps your new bearing.

**Difficulty** — Standard gives 20 water, one spill per wave at a cost of one water and 2 seconds to interrupt a hook. Relief previews the next train, gives 3 seconds and waives the cost of the first spill of the run. Drought starts with 15 water and adds an escort to the first Bowser in each wave containing one.

**Progress** — Earn up to three stars in a clear. Hold the depot, retain 10 water and meet the local challenge. Save 20 wrecks at the Pass or prevent all leaks in wave ten at the Cut. The two best star counts add together. Two stars unlock Wide spill, trading half the duration for 50% more radius. Four unlock Safety cable, trading the Sorting tray’s two prepaid passes for 1.5 more seconds to interrupt nearby hooks.

Quitting in combat restarts that wave from the pre-launch checkpoint. Starting a new run replaces the one checkpoint after confirmation. The local profile in `user://profile.json` also stores route choices, settings, both drills and best results by stop and mode. Existing 0.5 records belong to Deadwater Pass on Standard.

## Five-minute Mac test

Use Campaign to enter Limekiln Cut for this check. Keep any existing checkpoint you want to preserve.

| Minute | What to try | What to record |
|---|---|---|
| 0–1 | Cold launch. Press F3 or Fn + F3 if Mission Control takes the key. | Launch warning, renderer and driver, window and world sizes. Check for black terrain or missing models. |
| 1–2 | Open Settings. Toggle fullscreen, try 90% and 115% UI and switch on colour-blind markers. | Look for clipped labels, misplaced clicks and unreadable signs on a Retina display. |
| 2–3 | Place a Spark gap on the marked pad. Launch with Space. Try the trackpad, F, P and M. | Compare FPS, average and peak frame time at 1× and 2×. Check pause, music transition and mute. |
| 3–4 | Before wave two, press G and aim at the dust ring. Launch and watch the first tipper. | Check that the fan turns, the covered road lights up and a tipper outside its arc leaves a pale trail. Check the score changes on launch. |
| 4–5 | Pause, visit Settings, change music and effects separately, return to the menu, quit, relaunch and Continue. | Check settings and the map, wave, fan bearing, towers, scrap and water. Record any hitch or audio dropout. |

Send the Mac model, chip, RAM, macOS version, display and scaling, window mode, shadow setting, F3 screenshot during play, wave and steps to reproduce any issue. F3 reports wall-clock intervals over roughly half a second. The world renders at 1280 × 720 independent of the window.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to the executable. The suite includes full Standard replays, cross-map transfers, queue stress and integration tests. The optional Pass opening sweep runs with `godot --headless -s test/openings.gd` and again with `-- rounded` appended. See [Mac export instructions](tools/README.md). Engine and font notices live in `GODOT-NOTICES.txt` and `art/fonts/`.

[0.6 review and balance tables](REVIEW.md) · [Design audit](AUDIT.md) · [Campaign proposal](PLAN.md)
