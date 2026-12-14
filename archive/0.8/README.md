# Dustline · 0.8

Defend a water main from a canyon reservoir to a working harbour. Forty authored waves cover four stops. Each stop takes roughly thirteen minutes of traffic at 1×, plus time spent building. The game runs offline.

## Play

Open `project.godot` in **Godot 4.7.2 Standard**, wait for import and press **F5**. On a Mac, you can also extract the release ZIP in Finder and open **Dustline.app**. The app includes Apple silicon and Intel executables. This is an ad hoc signed test build without Apple notarization. If Gatekeeper stops it, record the message and use the Godot project.

**First run** — Press Space on the title or click **Begin at Deadwater**. Select a tower, put it on the marked bend and press Space. Before the second convoy, try the tow rescue. Practice uses its own board. Press H for quick help or L to open the field guide.

**Campaign** — Follow the four stops in order or select any stop. A clear opens that stop’s challenge. A regular clear at Low Tide Works plays the illustrated ending, which you can replay from the title. **Quick Play** starts the Pass on Standard with stock equipment. **Continue** restores your latest build. Quitting during combat rolls back to just before that wave. Starting another run asks before replacing this checkpoint.

| Control | Action |
|---|---|
| 1–5, click or drag | Place a tower on open ground. Preview its coverage and obstructions. |
| 6 at Salt Exchange | Build the local Axle counter. All towers here snap to numbered pads. |
| Select a tower, U or I | Fit the first or second branch. U buys its final fitting. |
| T | Cycle First, Last, Strongest and Weakest within special targeting rules. The Axle counter detects crossings automatically. |
| Click a wreck | Take the displayed value. If a Picker has already taken it, destroy the Picker, use Cable shear or soak the tow before collecting. |
| R on a Tow hook | Toggle the reel. One loose load in range takes 2.25 s with stock equipment. |
| V | Toggle the road crew. It collects after 3 clear seconds. A nearby claim or approaching heavy can reset the clock. |
| B, then click the road | Open the Spillway once per wave. Esc cancels before spending. |
| G, then click a direction | Aim the Crosswind fan between waves at Limekiln Cut. |
| C, then click a loose wreck | At Salt Exchange the yard crane lifts one loose load per wave for 42 scrap. |
| C, then click a number or bank | At Low Tide Works the sump pump keeps one pocket dry for 16 s, once per wave. |
| J | From wave 7, buy one missing water. Stock repairs cost 80, 125 and 180 scrap in order. |
| Scrap counter | Pause and inspect the ledger. |
| Space / F | Start the next wave / toggle 1× and 2×. |
| P / M | Pause / mute. |
| H / L | Quick help / field guide. Meet a vehicle, place a tower or fit a branch to open its page. |
| Esc or secondary click | Cancel a selection. Esc also goes back or pauses. Control-click works on Mac. |
| F11 or Control + Command + F | Toggle fullscreen. |
| F3 | Toggle live frame times, renderer and resolution. |

A Bowser wreck starts at 18 scrap. Light crossings raise it to 24, 30, 33, 36, 39 and finally 42. Heavy vehicles crush it. Collect leftovers before the next launch. The run ending clears any still on the road. Brake lights mark a jam. Stovepipe gets +35% against jammed traffic, reduced to +15% for secondary hits on heavy vehicles. Hot engines resist further slows. Augers dive between yellow signs. Stovepipe and Axle counter miss Gliders. Sky dish and First light favour them.

With stock fittings, one spill costs one water. It slows ground traffic by 70%, cuts cables and interrupts a warning. Keep one water in reserve. The pool lasts 5 s within 4 m on the road, or 10 s within 5.5 m at a blue grate.

| Stop | Watch for | Third star | Challenge after clearing |
|---|---|---|---|
| Deadwater Pass | Salvage before a heavy arrives. A Toll collector that crushes a load refills its plates. | Save 20 wrecks | Bank at least 32 by hand without crew or reels |
| Limekiln Cut | Aim at the merge or one grade. Chalk breaks ground shots beyond 3 m. The Kiln rake can dust both approaches. | No leaks in wave 10 | Fixed fan |
| Salt Exchange | A recovery flatbed rebuilds in 2.5 s. Interrupt it before lifting. Take a Rail jack’s marked load to deny eight plates. | Deny every rebuild | Pad 02 closed |
| Low Tide Works | Banks 1, 2 and 3 flood at 6, 18 and 30 s and repeat every 36 s. A flooded bank lets tenders pass a queue. The Gate tug can flood all three. | Stop every tender | No sump pump |

Each clear earns one star. Keep **10 / 11 / 12 / 13 water** respectively for a second and meet the local goal for another. The two bonuses are independent. Your best count per stop unlocks workshop fittings at 2, 4, 6, 8 and 10 stars. Fit one before departure. Stars stay on your record. Challenge wins count separately.

- **Relief** gives 20 water, a free first spill, a staffed crew, traffic previews and 3 s Picker hooks. Convoys have 53%, 61%, 75% and 90% of local Standard health in route order.
- **Standard** gives 20 water and 2 s Picker hooks.
- **Drought** starts at 15. A second Bowser follows the first on waves with one. Salt adds 7.5% health from wave six. Spill during the first boss warning to avoid 36 plates and an eight-second rush.

Settings, records, discoveries, lessons, route choices and the single checkpoint live in `user://profile.json`. Older records migrate by stop. The guide fills as you encounter entries in this version.

## Five-minute Mac test

Use Campaign to enter Low Tide Works for this check. Keep any existing checkpoint you want to preserve.

| Minute | What to try | What to record |
|---|---|---|
| 0–1 | Cold launch. Press F3 or Fn + F3 if Mission Control takes the key. | Launch warning, renderer and driver, window and world sizes. Check for black terrain or missing models. |
| 1–2 | Open Settings. Toggle fullscreen, try 90% and 115% UI and switch on colour-blind markers. | Look for clipped labels, misplaced clicks and unreadable signs on a Retina display. |
| 2–3 | Add Stovepipe at the marked bend. Launch with Space. Try the trackpad, F, P and M. | Compare FPS, average and peak frame time at 1× and 2×. Check pause, music transition and mute. |
| 3–4 | Before wave two, watch the tender pass. Press C, click bank 1, then check that the next tender queues. | Check rain, water, the pump cue and the dry shoulder. Listen for the switch from the build theme on launch. |
| 4–5 | Pause, visit Settings, change music and effects separately, return to the menu, quit, relaunch and Continue. | Check settings and the map, wave, bank markers, towers, scrap and water. Record any hitch or audio dropout. |

Send the Mac model, chip, RAM, macOS version, display and scaling, window mode, shadow setting, F3 screenshot during play, wave and steps to reproduce any issue. F3 reports wall-clock intervals over roughly half a second. The world renders at 1280 × 720 independent of the window.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to its executable. Set `FULL_MATRIX=1` to add challenge clears and the four-stop matrix. These commands also run individual parts.

```sh
bash test/matrix.sh /tmp/dustline-results
godot --headless -s test/challenges_test.gd
for stop in 0 1 2 3
do
    godot --headless -s test/drought_test.gd -- "$stop"
done
godot --resolution 1280x720 -s test/performance.gd
```

The matrix runs 120 campaigns. The Drought controls repeat active orders without spills and without salvage. The graphical timing script uses an in-memory profile, scans each Standard replay for peak traffic and writes 120 live F3 intervals per stop under `user://dustline-frame-*.csv`. Add `-- --stop=3` to select only the Works or `-- --no-shadows` to run all four without directional shadows. Use `--headless` for the simulation scan alone. See [Mac export instructions](../../tools/README.md). Engine and font notices live in `GODOT-NOTICES.txt` and `art/fonts/`.

[Review, screenshots and balance tables](REVIEW.md) · [Design audit](AUDIT.md) · [Campaign design](PLAN.md)
