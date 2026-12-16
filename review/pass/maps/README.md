# Eight stops at Play · 1.4.5

The [1.4.4 frames](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/d50d1c0/review/pass/maps) are the baseline. Dry Dock 12, Low Tide Works and Rag mill were recaptured at the same ticks in 1.4.5. The other five frames are from 1.4.4.

These are native 1920 × 1080 Godot frames, captured with the HUD at 165%, Standard tilt (35°), High graphics and Standard difficulty. The PNGs are untouched. Each capture follows a live order from wave one. The recorder requires at least four posts, eight vehicles and a firing event in the simulation. Some traffic can be outside the crop. Ticks are local to the named wave.

| Stop | Wave / tick | Reserve / scrap | What to check in the frame |
|---|---:|---:|---|
| [Deadwater Pass](deadwater.png) | 9 / 2439 | 15 / 96 | Look above the beam pump at the Buggy following a Bowser. The [same-tick crop](Queue.png) pairs 1.4.3 above 1.4.4. The east bank is a free building area. |
| [Limekiln Cut](limekiln.png) | 9 / 1296 | 12 / 86 | The kiln apron stays open between the cooling line and the siding. The two slopes show different sight lines into the queue. |
| [Salt Exchange](salt.png) | 9 / 2454 | 12 / 141 | The original sampling tick no longer met the firing requirement. This frame shows a shot on the crossing run. Brine, the working radius of the crane and empty pads stay clear. |
| [Low Tide Works](coast.png) | 10 / 4944 | 9 / 74 | The Gate tug name sits on the upper left entry. Its health gauge travels on the lower road. The band below the ramp is reserved for the changing tide. The elevated deck can briefly hide traffic below it. |
| [Ropewalk](canal.png) | 10 / 1152 | 8 / 14 | Look right of the table for the winding shed, twin pitch tubs, bound coils and tension frame. The west cart track gives access to the large drums. |
| [Rag mill](mill.png) | 10 / 2094 | 15 / 66 | Between the blinds, look for strapped offcuts on the left and a winding stand on the right. Compare the [first revision at the same tick](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/0b8056d/review/pass/maps/mill.png). |
| [Dry Dock 12](dock.png) | 10 / 1377 | 11 / 71 | Follow the left lift rail past the Stovepipe sandbags. Steps lead up from the repair apron. The turn and crane travel stay clear. |
| [The thaw line](thaw.png) | 10 / 1056 | 12 / 108 | A sledge of insulated stock sits between the basins. Keep both thaw surfaces and the steam visible. |

## Open ground

I checked all eight images on the 16 × 9 grid. For a second pass I looked for groups of four or more neighbouring quiet cells. Each cell is 120 pixels square. The screen test uses the seven full rows between HUD bars, luminance deviation under 13.2 and fewer than 3.8% of pixels with a combined horizontal and vertical brightness step above 30. A low-detail surface can be useful, so the flags lead to a visual inspection.

* **Pass, B13–B15 and C15–C16.** Outer dirt along the long bend. The rock and dry scrub break its surface. I kept the open shoulder available for placement.
* **Ropewalk, E2–E5 and F2.** The wheel tracks end at the bank of cable drums. A rack or another cart would fill the access path. The new yard work sits across the water.
* **Mill, E14 and F13–G14.** This area was flagged in the earlier frame. The dye header and three vats break it up in this one. I also added work between the blinds after visual feedback, even though that area passed the image test.
* No other group of four met both thresholds. The test does not cover other camera positions or prove clearance throughout a wave.

[Workyard notes](Workyards.md) · [Runner and Bowser outlines](Runner.svg) · [All shifts](../Balance.md) · [1.4.3 comparison](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/0b38e89/review/pass/maps)

Pass-final.png is the same Pass frame for existing links. Crossing.png and the CSVs are earlier inspection files. No new performance measurements were taken.
