# Waterworks miniatures

The game loads the indexed assemblies in `art/crew_shift.res` directly. Rebuilding is optional. Run `python3 tools/crews/rebuild.py` from the checkout with Blender 4.3 and Godot 4.7.2 installed. Set BLENDER and GODOT to override the executables.

The ten families share the study’s painted materials and proportions. The working models omit the scale figure. Each family has five versions in stock, A2, A3, B2, B3 order. Moving heads, secondary fittings and rollers use local pivots. The floor and fixed pieces form one shared mesh per version. The cut-down view simplifies curves and omits fine wire and lettering. Its placement and moving joints match the close assembly.

`stamp.py` builds both levels of detail, samples 12 directions per full-detail vertex (eight on Low) and stores local sky visibility in vertex alpha. Interior samples keep tank walls, decking and long pipes visible when their ends sit beneath trim. UV2 records the material and grain direction so steel, timber and painted numbers sharing a surface take different finishes. A per-joint hull includes the four exact extrema projected by the atlas camera. This keeps the original portrait framing without measuring the dense mesh on every startup. The live shader combines this with the site's light, enamel and mipmapped wear stock. The upper surface of the road strip is generated at runtime to match the current crossing, water height and remaining sections.

Verify with `godot --headless -s test/model_test.gd`, `test/exchange_rigs_test.gd` and `test/traffic_paint_test.gd`. Inspect all three quality settings at Play and at full magnification, especially the two-view threshold, road-mat orientation, weather and small stencil lettering.

## Deck and footing review

`braces.gd` adds the small stock bearers, case straps and steps to each fixed mesh during packing. These strips use bevelled stock on the full tier, rectangular stock on Low and darker contact faces near the foot. They share the existing material and shadow caster. `test/crew_issue_test.gd` checks both outputs using their stored geometry and finish classes.

To compare two editions of the depot, run the following from each source checkout with imported art, Godot and a display. Use the same proof scripts on both checkouts. Replace `after` with `before` on the older one. From the later checkout run the Python command once with Pillow. Each panel is checked against the source RGB bytes after saving.

```sh
godot --audio-driver Dummy --resolution 1920x1080 -s test/shift_roll.gd -- /tmp/after review
python3 tools/crews/proof.py /tmp/before /tmp/after review/roll/crews
```

Omit `review` to photograph all 50 close poses and the stock and two capstone Play views for each family. Run the model, studio and issue geometry checks separately with `godot --headless -s test/model_test.gd`, `test/studio_proof.gd` and `test/crew_issue_test.gd`.
