# macOS release

Use Python 3.9 or newer, Godot 4.7.2 Standard, and the matching official export templates installed through **Editor → Manage Export Templates**. If needed, set `GODOT` to the absolute path of the executable. On a Mac, the executable is typically `/Applications/Godot.app/Contents/MacOS/Godot`.

Run from the repository root.

```sh
bash test/check.sh
python3 tools/export_macos.py
python3 tools/verify_macos.py
```

Both Python tools accept an optional output ZIP path, defaulting to `exports/Dustline-macOS.zip`. The exporter imports assets, builds an ad hoc signed universal bundle, includes the licenses, verifies the result, then runs the exported game pack for 90 headless frames before replacing the output file. Standalone verification uses only Python and the repository’s notice files. The verifier checks the expected version, both Mach-O slices, embedded page and resource hashes, Retina support, game pack and license contents.

For the next release, update the project version in `project.godot`, both version fields in `export_presets.cfg` and `VERSION` in `tools/verify_macos.py`. The preset is for local testing. Apple notarization and Developer ID signing are separate distribution steps. Check launch, graphics and controls on a real Mac before distribution.

## Art sources

The checked-in stock and yard assets are ready for the Godot importer. Rebuilding them is optional.

* Run `python3 tools/surface_stock.py` with NumPy and SciPy to generate the three-channel linear paint and ground data in `art/surface.png`. Red holds broad deposits, green contains scuffs and runoff, blue contains pits. Keep mipmaps enabled for distance.
* Run `blender -b --factory-startup --python-exit-code 1 -P tools/bake_shed.py` in Blender 4.3 from this directory's parent to convert the MAIN 06 study in `review/v1.3/study` into the single live mesh. This also needs Godot on PATH.
* The remaining meshes are authored in the game source. The [study instructions](../review/v1.3/README.md) reproduce the proposed direction against the prior camera. The actual release comparisons use the exported game pack.

## Main 06 balance and performance

### Four-stop Mac timing check

From a source checkout with Python 3.9+ and Godot 4.7.2 Standard installed, close the editor and run

```sh
python3 tools/benchmark.py
```

The runner finds `/Applications/Godot.app`, the user Applications directory or Godot on PATH. Use `--godot "/path/to/Godot.app"` for a different location. The test scripts and reference receipts are excluded from the distributed app.

Keep the window in front and leave it untouched. This imports the project, launches the game with an in-memory profile and muted audio, then times four staged waves with F3. Each live Medium sample advances three ticks per frame at 165% zoom, 1280 × 720 native resolution and a 60 FPS cap. Automatic reductions are disabled. A missing stop, interrupted window, unsupported renderer or incomplete frame sequence invalidates the report.

Share the new `Summary.md` and `Frames.csv` under `exports/benchmarks/`. They include the GPU, rendering method, resolution and 120 intervals per stop. The device names come from Godot. No profile, console transcript or editor log is included. Manual checks still cover Retina scaling, input, audio and the exported app. Run `python3 -B tools/benchmark_test.py` to check the report with synthetic data only.

### Campaign replays

From the repository root, use Python 3.10+ for the optional wave ledger. The report validates cash flow and water against the four campaign rosters. The profiler scans all ten waves of a winning Standard run before sampling its busiest window. Use an idle computer with a real display for the timed pass.

```sh
bash test/matrix.sh exports/replays
python3 tools/balance_ledger.py --logs exports/replays --out exports/ledger
godot --resolution 1280x720 --disable-vsync -s test/performance.gd -- --tier=1 --matched --out=exports/medium
```

[Scale models and bake instructions](crews/README.md) cover all five issues of the ten crews.
