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
