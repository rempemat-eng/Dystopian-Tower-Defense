# Uncapped High hardware check

## Verifying the entire campaign

Run `python3 -B tools/highwatch/release.py --verify` in an existing checkout with the 2.0 review pack. This recalculates all 44 midpoint and finale windows from raw frames, including duplicate controls. Every later stop shares a hosted Mac with The thaw line, Deadwater Pass and at least one other original stop. The busiest original draw call and primitive counts on **that job** are the two limits. The third check uses all measured intervals and rejects any over three times the median. The 48 nominal simulation ticks immediately before measurement have a separate table of any spikes. Both the original and revised scans stay in the archive.

To collect a completed `hosted-review.yml` run, supply `--id RUN_ID` instead of `--verify`. An authenticated GitHub CLI with read access can retrieve the workflow notices. If notices are incomplete, unpack that run's four `hosted-high-*` artifacts into one fresh folder and add `--logs FOLDER`. The collector requires a successful workflow, one job per host group, complete series, matching settings, repeated host details and matching monitor counts. Exit 0 means all current timed windows pass, 1 means a measured limit was exceeded, and 2 indicates invalid evidence. The verifier keeps older receipts and reproduces their failed checks in the same report.

Run `python3 -B tools/highwatch/release_test.py` for offline checks of missing, duplicated, reordered and conflicting receipts. On a Godot-imported checkout, `godot --headless -s tools/highwatch/thaw_trace.gd` prints the exact reference actions around the first advancing frame of The thaw line. It cannot measure display time.

## Comparing Campaign crews on High

Run `python3 tools/highwatch/run.py controls /tmp/max-play --mode maxed` in a clean, imported checkout. Use a single stop ID in place of `controls` to repeat a pair. The workflow trigger `[max-play]` runs the eight released stops on hosted Mac displays.

Each pair uses separate launches and the same GOOD order up to the densest eight seconds of simultaneous traffic in the final third of the route. The second launch reuses the first camera and start. At that point each installed crew buys its remaining refits in order. A temporary grant covers each exact purchase, leaving the same wallet. Existing Q and E choices stay locked. Uncommitted posts take Q. Both clocks start after the rig refresh. No player actions occur during either stress window, so a purchase in the last seconds cannot change one roster. Both samples cover eight seconds of gameplay. Slow displays may take longer in wall time, and each stall counts toward the mean. Record how many purchases were needed. A completed order may already have fully fitted posts. The stronger crews can reduce the traffic visible later in the second sample.

High uses 4× MSAA, shadows, the live HUD and 165% Play. VSync and the frame limit are disabled. Each STRESS annotation contains the profile, host renderer, initial and mean vehicle count, frame timing and the final frame’s draw statistics. The `point` field counts tenths of a second. Software, virtual display, editor and hosted timings are diagnostics only.

## Physical hardware procedure

Run at the root of the exact revision to be tested. Use a fresh output folder and unpack the official Godot 4.7.2 export templates. The editor imports the project once. Point TEMPLATE at the macOS release executable inside the unpacked export template without an embedded game pack. Keep the physical display active, set it to native resolution and leave the app in front. SCREEN selects the display, default 0.

```sh
"$GODOT" --headless --import
python3 tools/highwatch/run.py controls "$HOME/Desktop/control" --template --godot "$TEMPLATE" --mode full --width 3456 --height 2168
python3 tools/highwatch/run.py all "$HOME/Desktop/comparison" --mount --template --godot "$TEMPLATE" --mode full --width 3456 --height 2168
```

* `controls` runs the eight real Campaign dispatches in order. `all` repeats the controls and requests the four detached studies. Use --mount from a clean campaign checkout for this comparison. Only study launches receive a private source copy, the detached visual files and the siege patch. Controls always use the campaign files. A missing visual controller blocks that study. No placeholder, film or simulation-only timing is substituted.
* For a short diagnostic with a normal editor binary, run `python3 tools/highwatch/run.py deadwater,canal /tmp/high-check --godot "$GODOT" --mode probe`. Smoke covers 2 seconds of the first convoy. Probe covers a busy 8 seconds of late traffic. The hosted Mac workflow runs paired diagnostics at 1920×1080, has read-only repository permissions and uploads only diagnostics. A successful diagnostic records data and cannot certify hardware.
* Full uses two fresh launches per stop, 60 seconds each. The untrained GOOD pilot chooses the final-third interval with the largest sum of simultaneous vehicles, sampling at 10 Hz. The map stays centred on their mean position. Dispatch and setup are outside the measured interval. The native graphics loop includes normal HUD, effects and gameplay updates at 1×. No movie clock, screenshots or forced frame steps during timing. Full uses the normal audio device. The short diagnostic modes use the dummy driver. Each reading logs actual draws, full window and world dimensions, High with shadows and 4× AA, Standard tilt, Play 165%, automatic reduction off, VSync off and cap zero.
* Inspect timing.csv, result.json, per-stop JSON and logs. Frame time uses monotonic wall time. The low FPS figure is the reciprocal of the mean slowest 1% of frames. Hitch offsets are milliseconds into the measured traffic, marking each sequence of frames over 33⅓ ms. Compare both runs at the same stop. Verify actual device, physical display, driver, lack of other throttling and repeatable stalls by hand before accepting anything.
* The reference is Matt’s Apple M4 Max at 3456×2168. Comparable physical Apple Silicon systems with verified hardware Metal support can supply additional evidence. The engine still uses the game’s Compatibility renderer. A VM, hosted desktop, software renderer, editor, reduced resolution, missing GPU, incomplete sample, invalid camera, missing controls or any control under 60 FPS blocks hardware clearance. Each new stop must also reach 60 FPS in both runs. Even an eligible timing set says NEEDS_REVIEW pending physical hardware and frame-tail checks. Existing Apple data at a 60 FPS cap cannot prove uncapped headroom.
