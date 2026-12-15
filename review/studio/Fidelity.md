# Thirty matched views

Each left crop is checked against its original plate. The centre uses the live High mesh at 29° elevation, 25° azimuth and 142 pixels per study metre. The right-hand play view has a different scale and is excluded.

The mesh supplies the measurement area. We discard the outside pixel and the scale figure's margin, align by whole-pixel translation alone, then compare the remaining bodywork. **Edge** counts the percentage of the projected silhouette within four pixels along each axis of a strong contrast in the reference (over 32 levels across two pixels). Wood grain, shadows and noise can also trigger it. **Error** is mean absolute channel difference on the 0–255 scale. **Light** is median display brightness weighted 26% red, 63% green, 11% blue. **Dark** counts body pixels below 20. Paired figures give concept then engine.

These describe geometry and tone. They cannot decide whether a material feels real. The two columns use different renderers, lighting models and amounts of surface detail.

| Crew | Δx | Δy | Edge % | Error | Light | Dark % |
|---|---:|---:|---:|---:|---:|---:|
| [01 Ratchet](Crew01.png) I | 128 | 0 | 98.4 | 25.8 | 83.0 / 85.0 | 7.4 / 3.6 |
| [01 Ratchet](Crew01.png) III A | 116 | 0 | 98.4 | 24.5 | 67.6 / 72.3 | 5.3 / 3.8 |
| [01 Ratchet](Crew01.png) III B | 116 | 0 | 98.2 | 25.2 | 72.0 / 73.7 | 5.7 / 1.4 |
| [02 Pitch pot](Crew02.png) I | 124 | 0 | 97.4 | 25.2 | 72.2 / 72.7 | 6.4 / 3.5 |
| [02 Pitch pot](Crew02.png) III A | 117 | 0 | 98.3 | 24.6 | 58.3 / 61.3 | 9.8 / 5.6 |
| [02 Pitch pot](Crew02.png) III B | 99 | 1 | 98.9 | 24.6 | 67.5 / 67.7 | 8.3 / 3.4 |
| [03 Stovepipe](Crew03.png) I | 116 | 1 | 76.6 | 25.0 | 113.6 / 107.2 | 3.8 / 1.8 |
| [03 Stovepipe](Crew03.png) III A | 115 | 1 | 83.7 | 26.9 | 119.2 / 110.4 | 2.2 / 2.3 |
| [03 Stovepipe](Crew03.png) III B | 119 | 0 | 92.3 | 28.2 | 107.8 / 103.8 | 2.8 / 3.3 |
| [04 Long sight](Crew04.png) I | 105 | 0 | 98.7 | 30.7 | 95.5 / 94.2 | 6.7 / 2.9 |
| [04 Long sight](Crew04.png) III A | 108 | 0 | 99.2 | 27.3 | 78.3 / 80.1 | 3.8 / 1.3 |
| [04 Long sight](Crew04.png) III B | 107 | -1 | 98.0 | 25.9 | 86.8 / 85.1 | 4.7 / 3.5 |
| [05 Bottle rack](Crew05.png) I | 135 | 0 | 99.9 | 20.6 | 64.5 / 63.4 | 9.2 / 2.8 |
| [05 Bottle rack](Crew05.png) III A | 134 | 0 | 100.0 | 20.4 | 66.2 / 63.6 | 9.6 / 3.6 |
| [05 Bottle rack](Crew05.png) III B | 105 | 0 | 99.7 | 23.9 | 68.8 / 65.4 | 8.2 / 3.2 |
| [06 Cloudburst](Crew06.png) I | 137 | 1 | 96.9 | 22.2 | 73.0 / 68.0 | 9.5 / 6.4 |
| [06 Cloudburst](Crew06.png) III A | 129 | 0 | 97.6 | 22.9 | 63.8 / 64.7 | 13.0 / 7.2 |
| [06 Cloudburst](Crew06.png) III B | 116 | 0 | 98.0 | 23.6 | 65.7 / 67.1 | 7.5 / 4.0 |
| [07 Road comb](Crew07.png) I | 134 | -1 | 96.2 | 28.7 | 66.8 / 67.0 | 10.6 / 8.2 |
| [07 Road comb](Crew07.png) III A | 134 | -1 | 96.6 | 28.9 | 69.3 / 69.2 | 10.3 / 5.6 |
| [07 Road comb](Crew07.png) III B | 134 | 0 | 98.5 | 30.4 | 64.7 / 70.6 | 10.4 / 8.3 |
| [08 Tow hook](Crew08.png) I | 110 | 1 | 99.0 | 28.0 | 82.4 / 82.3 | 4.9 / 2.6 |
| [08 Tow hook](Crew08.png) III A | 110 | 1 | 96.7 | 27.2 | 81.5 / 79.9 | 5.5 / 3.1 |
| [08 Tow hook](Crew08.png) III B | 110 | 0 | 99.7 | 27.4 | 79.7 / 84.7 | 7.3 / 3.5 |
| [09 Standpipe](Crew09.png) I | 135 | 0 | 97.8 | 26.6 | 86.6 / 76.5 | 5.0 / 3.3 |
| [09 Standpipe](Crew09.png) III A | 130 | 0 | 98.5 | 25.7 | 78.5 / 74.5 | 6.9 / 3.3 |
| [09 Standpipe](Crew09.png) III B | 135 | 1 | 96.5 | 26.5 | 75.9 / 74.2 | 6.2 / 3.7 |
| [10 Night watch](Crew10.png) I | 143 | 0 | 99.4 | 22.1 | 61.2 / 65.3 | 10.8 / 6.3 |
| [10 Night watch](Crew10.png) III A | 143 | 0 | 99.3 | 23.6 | 60.8 / 66.1 | 10.3 / 5.0 |
| [10 Night watch](Crew10.png) III B | 143 | -1 | 99.6 | 25.5 | 69.7 / 69.4 | 8.8 / 4.6 |
| Median | 121.5 | 0 | 98.4 | 25.6 | 72.1 / 72.5 | 7.3 / 3.5 |
