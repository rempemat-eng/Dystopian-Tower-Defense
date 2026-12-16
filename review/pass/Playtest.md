# Deadwater Pass · 1.4.6

[Mac build](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.4.6/Dustline-1.4.6-macOS.zip) · [Wave 9 with sound](Play.mp4) · [Refit cards](first-watch/Choices.png)

**A crew defence can stop the Toll collector without opening the Spillway.** A fresh Standard order with seven posts at the end, active salvage, no repairs and no Spillway finished at 20/20. The same stop with four posts, two follow-up refits and no further spending first leaked in wave four and eventually lost.

## What to try

1. [Start at Fit](first-watch/First.png). The first three crews teach direct fire, groups and recovery. Road comb arrives at Limekiln Cut, where its position decides which grade slows down. Existing Road comb unlocks and orders stay valid.
2. [Bank a wreck](first-watch/Wave2.png) or leave it to catch traffic. Hover for the current value and ceiling. Passing light traffic builds the price up to 42. A Picker or heavy can still take it away. The HUD suggests where to spend idle scrap. The first watch runs straight through wave two. The longer practice drills remain in Training.
3. Select a crew. The green line compares the next level against the installed post. The line above it states the branch perk. Ratchet gains the same base damage on either path. Feed drum changes the stock burst from 7 to 14 and shortens the delay after the third shot. Side deck cuts the airborne handoff penalty from 110 to 35 ms and removes the extra 65 ms air delay. Second pit adds 0.3 m of blast radius with clear sight and cuts repeat reload by 17%. Listening set flags buried Augers inside the upgraded reach. Its next level lets the crew act near the exit.
4. Try B in wave four. The wave eight tip teaches the direct counter. [Wave nine](first-watch/Wave9.png) gives the cost in advance. The campaign Toll collector stops to wind up near the first crossing on Standard and Relief unless already soaked. Smart fire can focus it within normal sight, minimum distance and range rules. Drought keeps its earlier compulsory windup. An extra compulsory stop had caused a second rush after players had already spent their release, so that combination was removed.
5. [Watch the countdown and health](first-watch/Ram.png). With a release available and water to spare, press **B** during the warning or rush. No second click is needed. Stopping the rush buys time. The cab still costs **eight water** if it gets through. This change applies to the Regional Line Pass. The separate classic rules remain available.
6. Pause or [lose a wave](first-watch/Result.png) and press **Y**. [Adjust the crew order before another attempt](first-watch/Restored.png). The example restores wave ten with 9 water and 986 scrap. The capture predates the Y label on the retry button. The backup lives in memory for this attempt. Leaving the stop or quitting discards it. Continue opens the last campaign stop at its last difficulty. A classic checkpoint has its own button.

![The two workshop choices on an untrained first visit](first-watch/Choices.png)

## Pressure and alternatives

The four-post order lets the player see the consequence of holding unspent scrap. Both runs salvaged and used the same orders. The numbers are water at the end of each wave.

| Standard | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Four posts, 1.4.5 |20|20|20|20|20|20|20|18|7|0|
| Four posts, 1.4.6 |20|20|20|17|17|17|16|11|9|0|
| Reinvest, no Spillway or repairs, 1.4.6 |20|20|20|20|20|20|20|20|20|20|

The four-post wave nine loss fell from eleven to two. These are scripted orders, separate from Matt's Mac sessions. The strong reinvestment line still makes Standard forgiving. Getting the timing right on the first visit needs another human playthrough.

The regular first-visit matrix uses no training. Each cell gives **water left / scrap left** at the end. These orders spend water on the road and can buy repairs, so a drop in water can be voluntary. All nine cleared.

| Order | Relief | Standard | Drought |
|---|---:|---:|---:|
| Second crossing | 17 / 54 | 15 / 110 | 11 / 101 |
| Tandem, sell the starter Ratchet | 17 / 25 | 15 / 95 | 11 / 135 |
| Crosscut, no Stovepipe | 18 / 65 | 14 / 83 | 8 / 41 |

## Controls, motion and sound

The fresh camera shows the entire road at 100%. Standard stays at 35° for the approved road and side-face balance. The profile remembers zoom and tilt. The window starts maximised. Control + Command + F toggles fullscreen on Mac. Benchmark is in Settings. Leaving for the line now restores input after a field card, and clicking a locked stop names the preceding stop to hold.

The Play clip follows 14 vehicles at the start of the take, at 165% in wave nine. It uses Godot's game mixer and a fixed recording clock. Short tracers, shell flight and landing cues, a bumper flash, dust and a forward jolt separate hits from shunts. Vehicle damage progresses through loosened bodywork at 72% health, smoke and sparks at 43%, then fire and uneven running at 18%. The new transients, low impacts, pitch variation, short tails and momentary ducking are synthesized. No new sample licenses are required.

## Verification and limits

- The 111-check playtest suite covers two attempts on each of eight stops, no duplicate scrap, no stale actors, a live target in the crossing, B, the refit descriptions and both pause and defeat recovery. The route test made 178 checks, including district settings and retry. The camera, profile, HUD, audio, fleet, effect, junction, clearance, lesson and benchmark suites also passed in the targeted runs.
- Reproduce the two Standard comparisons with `godot --headless -s test/frontier/line/first_watch_test.gd`. Use `godot --headless -s test/frontier/line/west_matrix.gd -- 0 all`, then append `sold` or `flat` for the other orders.
- The recorded MP4 is 1280 × 720 at 30 FPS with 48 kHz stereo. The movie recorder reported seven live Godot objects at shutdown. The capture script now mutes the remaining effect voices before exiting. I have not rerun the whole recording to confirm that clears the warning.
- Matt's **1.4.5** M4 Max report averaged the 60 FPS cap on every preset. Medium had the most even delivery, with a 22.50 ms worst frame. High reached 58.45 ms once on The thaw line and the slowest 1% there averaged 30.50 ms. This does not establish uncapped speed. I would start on Medium for consistency and try High for cast shadows.
- **1.4.6** passed universal binary, ad hoc signature, Retina, license and game pack checks, then a 90-frame Linux smoke test of the exported pack. The app is not Apple-notarized. Mac launch, keyboard behaviour and the new mix still need a hardware check.
