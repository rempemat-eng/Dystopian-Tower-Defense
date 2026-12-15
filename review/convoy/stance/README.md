# Breaker · rail shunter

The rail buffers and white roof tallies stay. The rear quarter now carries the weight. Pressed side plates close the gap behind the cab, rails extend under a low ballast deck and smaller tyres tuck under rolled wheel arches.

| Earlier rail front · 4cfdf16 | Longer body |
| --- | --- |
| ![East cut, before](BeforeCorner.png) | ![East cut, after](AfterCorner.png) |
| ![South bank, before](BeforeSide.png) | ![South bank, after](AfterSide.png) |
| ![Play 165%, before](BeforePlay.png) | ![Play 165%, after](AfterPlay.png) |

These are staged Godot road studies at Deadwater Pass. Both versions use the same 35° camera, heading and light in each pair. The first two pairs move the lens in for inspection. The last pair shows actual Play scale. All six are unscaled crops of native 1920 × 1080 High frames.

The donor body grew from 5.88 to 6.53 m and the rear tyre diameter dropped from 81% to 60% of roof height. Both fit the same 1.51 road units from tail to buffers. At Play the silhouette now spans 81 × 67 pixels instead of 85 × 71. The smaller tyres cost a few pixels of width. The nose, roof and white strokes still carry the read.

## Checks

- All 19 geometry checks pass, including tread contact, arch clearance, proportions and the straight queue gap.
- The fixed obstacle sweep passed on the Pass, both Cut grades and Salt. Straight clearance between two Breakers is 0.060 road units. The conservative paired hull estimate on the tightest bend is −0.052. Moving pairs still need checking through bends before release.
- No wave or spacing rule changes in this study.

## Reproduce

Cast and bake the earlier mesh at 4cfdf16, save its stock as `previous.stock`, then repeat with this revision. Use one absolute output directory for both.

```sh
godot --headless -s test/dry_road/cast.gd -- "$out" breaker
blender -b -t 1 --python test/dry_road/bake.py -- "$out/breaker.raw"
godot --headless -s test/dry_road/breaker_test.gd
godot --windowed --resolution 1920x1080 -s test/dry_road/stance.gd -- "$out" breaker previous
```
