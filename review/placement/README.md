# Surveying the next post

Pick up a crew. Chalk on the ground shows suggested sites. Strong marks put a lane or a flight path in reach. Faint dashes warn of marginal coverage or a flooded strip. A diagonal strike and a short reason mean the crew cannot be placed there. The pointer checks the exact ground between marks. Salt still uses its numbered pads.

| Job | Before | After |
|---|---|---|
| Road comb · Low Tide Works | [![Earlier strip](CombBefore.png)](CombBefore.png) | [![Low road](CombAfter.png)](CombAfter.png) |
| Standpipe · Low Tide Works | [![Earlier supply](PressureBefore.png)](PressureBefore.png) | [![Pipe connection](PressureAfter.png)](PressureAfter.png) |
| Cloudburst · Limekiln Cut | [![Earlier reach](GlidersBefore.png)](GlidersBefore.png) | [![Glider course](GlidersAfter.png)](GlidersAfter.png) |

These are matched 1920 × 1080 views at Standard tilt and 165% Play, using the same pointer, clock and camera. The crew choice and pointer are scripted. The images isolate the survey change before the yard animation update.

* **Road comb** previously drew the preview cable right through the road, even though the real crew connected it to the near anchor. The cable now runs to the correct end. A high tide warning follows the bank and pump. Behind the flyover only the preview and selection chalk show through the deck. The label identifies the low road. The installed shed can still be partly hidden.
* **Standpipe** uses a pair of chalk strokes for a place to connect. The feed line runs to the main. In the previous frame the marks competed with the model itself.
* **Cloudburst** has a legal site in the Cut view. It cannot reach the next Glider course there. Follow the flight line to a stronger mark or pick a different crew. An advisory never blocks a purchase.

In the first shift the ring follows the chosen crew. This matters especially on Salt. The pad marked for Long sight was a poor recommendation for a short-range Pitch pot. The lesson now tests actual reach, including the next air lane, before recommending a plot. The original four opening orders keep their original sites. No purchase price, terrain permission, range or damage changed.

[Site checks](../../test/site_survey_test.gd) · [Opening orders](../../test/induction_sites_test.gd) · [Camera](../../test/camera_test.gd) · [Flyover](../../test/tilt_test.gd)
