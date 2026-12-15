# Thirty matched views at 35°

[Previous 29° sheets and measurements](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/850fd9cbf21b7f457e368121bfed7420019e14d3/review/studio/Fidelity.md)

**Blender** shows a fresh Cycles exposure of each original construction using the study's procedural material library. The previous standing figure was available only in the 29° images. A 1.76 m survey staff replaces it. **Engine** uses the live High assembly, paint and shadows on a neutral floor. Both use 35° elevation, 25° azimuth and 142 pixels per study metre. **Play** is a 340 × 236 crop of a 1920 × 1080 High frame on Deadwater Pass at 165% zoom. These crews occupy actual sites and face the crossing. Only the budget and facing are staged and the interface is hidden. All three columns use native pixels, with no resampling or post sharpening.

The table compares the two close views. Play has a different scale and bearing, so it stays outside the score. A five-sample studio exposure retains some visible grain in shadow. The sun, fill light and floor differ from both Godot and the previous study. Use the 29° link to compare the views by eye. A change in the numbers alone cannot isolate the effect of pitch.

The mesh supplies the measurement area. We discard the outside pixel and the staff's margin. The two cameras put the silhouette centre at x = 490 and 370 respectively. The comparison uses this same 120-pixel shift for all 30 pairs without fitting any images. **Edge** counts the percentage of the projected silhouette within four pixels along each axis of a strong contrast in the reference (over 32 levels across two pixels). Wood grain, shadows and noise can also trigger it. **Error** is mean absolute channel difference on the 0–255 scale. **Light** is median display brightness weighted 26% red, 63% green, 11% blue. **Dark** counts body pixels below 20. Paired figures give concept then engine.

These describe geometry and tone. They cannot decide whether a material feels real. The two columns use different renderers, lighting models and amounts of surface detail.

| Crew | Edge % | Error | Light | Dark % |
|---|---:|---:|---:|---:|
| [01 Ratchet](Crew01.png) I | 99.4 | 21.4 | 72.8 / 74.8 | 11.4 / 7.8 |
| [01 Ratchet](Crew01.png) III A | 99.5 | 20.0 | 58.0 / 55.6 | 9.9 / 10.1 |
| [01 Ratchet](Crew01.png) III B | 99.3 | 21.1 | 61.4 / 58.0 | 10.2 / 9.1 |
| [02 Pitch pot](Crew02.png) I | 99.6 | 22.0 | 61.5 / 62.3 | 10.9 / 10.7 |
| [02 Pitch pot](Crew02.png) III A | 99.9 | 21.6 | 49.8 / 51.6 | 15.9 / 13.9 |
| [02 Pitch pot](Crew02.png) III B | 99.9 | 22.0 | 57.4 / 56.1 | 13.4 / 11.5 |
| [03 Stovepipe](Crew03.png) I | 92.4 | 19.7 | 101.8 / 95.2 | 6.1 / 7.1 |
| [03 Stovepipe](Crew03.png) III A | 94.3 | 22.1 | 104.9 / 94.6 | 4.5 / 6.1 |
| [03 Stovepipe](Crew03.png) III B | 98.1 | 24.3 | 90.9 / 90.5 | 6.9 / 7.4 |
| [04 Long sight](Crew04.png) I | 99.3 | 25.1 | 88.4 / 84.2 | 8.9 / 6.5 |
| [04 Long sight](Crew04.png) III A | 99.3 | 22.2 | 68.9 / 71.7 | 8.5 / 4.8 |
| [04 Long sight](Crew04.png) III B | 99.8 | 20.9 | 77.0 / 77.5 | 7.3 / 7.5 |
| [05 Bottle rack](Crew05.png) I | 100.0 | 18.8 | 58.6 / 52.4 | 12.8 / 10.0 |
| [05 Bottle rack](Crew05.png) III A | 100.0 | 18.8 | 57.2 / 51.6 | 14.1 / 12.9 |
| [05 Bottle rack](Crew05.png) III B | 99.7 | 20.9 | 63.0 / 55.6 | 11.9 / 10.0 |
| [06 Cloudburst](Crew06.png) I | 99.6 | 18.0 | 63.0 / 59.1 | 13.4 / 9.7 |
| [06 Cloudburst](Crew06.png) III A | 96.4 | 18.5 | 56.5 / 57.2 | 17.3 / 10.7 |
| [06 Cloudburst](Crew06.png) III B | 98.1 | 19.9 | 57.6 / 56.2 | 13.3 / 8.0 |
| [07 Road comb](Crew07.png) I | 99.2 | 22.8 | 54.5 / 57.9 | 15.9 / 13.0 |
| [07 Road comb](Crew07.png) III A | 99.1 | 23.2 | 56.6 / 58.4 | 14.8 / 10.3 |
| [07 Road comb](Crew07.png) III B | 98.0 | 24.9 | 53.5 / 57.4 | 16.3 / 12.5 |
| [08 Tow hook](Crew08.png) I | 99.2 | 22.3 | 70.3 / 69.6 | 8.7 / 9.2 |
| [08 Tow hook](Crew08.png) III A | 97.7 | 21.5 | 71.1 / 69.9 | 8.4 / 8.5 |
| [08 Tow hook](Crew08.png) III B | 99.1 | 21.7 | 67.1 / 69.4 | 11.5 / 9.6 |
| [09 Standpipe](Crew09.png) I | 99.6 | 23.0 | 76.2 / 67.8 | 7.7 / 5.9 |
| [09 Standpipe](Crew09.png) III A | 99.9 | 22.5 | 68.2 / 65.4 | 10.0 / 6.4 |
| [09 Standpipe](Crew09.png) III B | 98.4 | 23.9 | 67.4 / 65.9 | 9.8 / 6.7 |
| [10 Night watch](Crew10.png) I | 100.0 | 19.7 | 55.0 / 54.2 | 15.6 / 11.0 |
| [10 Night watch](Crew10.png) III A | 100.0 | 20.8 | 54.4 / 54.3 | 15.9 / 11.2 |
| [10 Night watch](Crew10.png) III B | 100.0 | 23.8 | 61.3 / 59.6 | 12.7 / 9.4 |
| Median | 99.4 | 21.7 | 62.2 / 59.4 | 11.5 / 9.5 |

## Reproduce

The [publication script](../../test/crew_fidelity.py) lists both capture commands. For each plate it verifies every embedded source rectangle byte for byte after PNG encoding. The projection check can run separately from Blender and requires no display.
