# Play rendering · 1.4.3

Fixed campaign frames at 1920 × 1080, 165% Play, Standard tilt. Godot 4.7.2 Compatibility on Mesa llvmpipe, Linux. Each pair uses the same simulation tick. The first four stops use wave nine or ten, the others use wave ten. Click a stop for its High frame.

| Stop | Wave / tick | Preset | Cabs / posts | Draw calls | Primitives | Objects | Shadow lights | Shadow atlas | Shadow primitives | Particle slots | Video MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [Deadwater Pass](maps/deadwater.png) | 9 / 2439 | High | 18 / 5 | 609 | 2,164,112 | 2,268 | 1 | 4096² | 1,077,391 | 0 | 405.0 |
| [Deadwater Pass](maps/deadwater.png) | 9 / 2439 | Medium | 18 / 5 | 412 | 1,086,715 | 2,028 | 0 | off | 0 | 0 | 405.0 |
| [Limekiln Cut](maps/limekiln.png) | 9 / 1296 | High | 14 / 4 | 567 | 1,553,496 | 2,569 | 1 | 4096² | 770,701 | 0 | 420.6 |
| [Limekiln Cut](maps/limekiln.png) | 9 / 1296 | Medium | 14 / 4 | 423 | 782,125 | 2,270 | 0 | off | 0 | 0 | 420.6 |
| [Salt Exchange](maps/salt.png) | 9 / 2454 | High | 15 / 5 | 568 | 1,648,771 | 2,323 | 1 | 4096² | 847,618 | 0 | 424.6 |
| [Salt Exchange](maps/salt.png) | 9 / 2454 | Medium | 15 / 5 | 417 | 800,461 | 2,111 | 0 | off | 0 | 0 | 424.6 |
| [Low Tide Works](maps/coast.png) | 10 / 4944 | High | 17 / 6 | 670 | 1,859,030 | 2,834 | 1 | 4096² | 923,438 | 0 | 448.1 |
| [Low Tide Works](maps/coast.png) | 10 / 4944 | Medium | 17 / 6 | 476 | 935,136 | 2,611 | 0 | off | 0 | 0 | 448.1 |
| [Ropewalk](maps/canal.png) | 10 / 1152 | High | 8 / 8 | 594 | 1,410,849 | 1,944 | 1 | 4096² | 765,602 | 0 | 448.2 |
| [Ropewalk](maps/canal.png) | 10 / 1152 | Medium | 8 / 8 | 404 | 645,175 | 1,691 | 0 | off | 0 | 0 | 448.2 |
| [Rag mill](maps/mill.png) | 10 / 2094 | High | 8 / 6 | 532 | 1,217,877 | 1,836 | 1 | 4096² | 642,478 | 0 | 413.0 |
| [Rag mill](maps/mill.png) | 10 / 2094 | Medium | 8 / 6 | 385 | 575,349 | 1,648 | 0 | off | 0 | 0 | 413.0 |
| [Dry Dock 12](maps/dock.png) | 10 / 1377 | High | 8 / 5 | 495 | 1,390,592 | 1,582 | 1 | 4096² | 726,857 | 0 | 482.3 |
| [Dry Dock 12](maps/dock.png) | 10 / 1377 | Medium | 8 / 5 | 360 | 663,721 | 1,440 | 0 | off | 0 | 0 | 482.3 |
| [The thaw line](maps/thaw.png) | 10 / 1056 | High | 12 / 6 | 610 | 1,810,882 | 1,902 | 1 | 4096² | 964,083 | 0 | 490.9 |
| [The thaw line](maps/thaw.png) | 10 / 1056 | Medium | 12 / 6 | 401 | 846,777 | 1,682 | 0 | off | 0 | 0 | 490.9 |

Calls, primitives, objects and memory are total renderer monitors, including the HUD. Memory is Godot’s allocation estimate for the running process. The atlas is the configured directional shadow size. Shadow primitives are the world viewport’s shadow pass count. A zero slot count means there are no emitting Godot particle nodes. The game draws pooled sparks, dust, smoke and weather with geometry and canvas commands. Those still cost draw calls.

The [raw monitor records](Monitors.json) pair both settings with the tick and image checksum for each stop. Each world has one shadow-casting directional light on High. A shared aggregate called *Traffic and posts* can also contain fixed meshes. Primitive counts describe submissions and can include several passes. Lower counts alone don’t predict frame time on an M4.

## Where the geometry goes

The following are examples from the largest mesh groups visible to the camera. Counts sum authored triangles for instances of the same resource touching the frustum. The renderer can batch, cache or cull these, and a shadow pass can submit them again. These are geometry estimates, not timings. The shadow column above measures the extra render work on High.

| Stop | Large mesh groups on High |
|---|---|
| Deadwater Pass | Fixed site and shared batches (519,450), Picker (88,584), Ratchet (71,492), Stovepipe (55,914), Bowser (33,046) |
| Limekiln Cut | Site mesh batches (184,586), Auger (94,440), Shared world batches (89,462), Stovepipe (86,671), Bowser (66,092) |
| Salt Exchange | Shared world batches (182,258), Site mesh batches (180,362), Auger (47,220), Tow hook (37,754), Ratchet (34,213) |
| Low Tide Works | Site mesh batches (154,626), Amphibious tender (130,872), Shared world batches (129,458), Ratchet (68,426), Cloudburst (50,085) |
| Ropewalk | Road surfacing (108,804), Transfer plant and lock traffic (71,810), Ratchet (69,959), Site mesh batches (35,052), Bowser (33,046) |
| Rag mill | Site mesh batches (86,905), Road surfacing (76,826), Ratchet (69,959), Bowser (66,092), Picker (44,292) |
| Dry Dock 12 | Road surfacing (109,288), Bowser (76,472), Ratchet (63,472), Picker (48,728), Site mesh batches (34,399) |
| The thaw line | Road surfacing (133,765), Bowser (114,438), Ratchet (105,705), Shared world batches (74,400), Picker (48,588) |

## MacBook Pro M4

Start with Medium at native resolution. High keeps 4× MSAA and adds live directional shadows. At a stable Play view Medium retains this antialiasing and can reuse a native static surface. A 60 Hz display allows 16.67 ms per frame. Retina screens can require substantially more pixels than this test. Linux software rasterization cannot predict Apple GPU throughput.

From the title, click **Benchmark / 3 min**. Keep the window size and focus unchanged. The isolated run uses the same time window per stop across presets, a consistent benchmark strip in place of the interactive dock, and a separate book. It excludes loading and twelve warm-up frames. It saves only a completed report. **Show file** reveals the text file. **Copy report** copies the same 24 rows.

Average is elapsed milliseconds divided by actual frames. Worst is the longest interval. For 1% low, average the slowest 1% of frame times, rounding the count up, then divide 1,000 by that average. At 60 FPS a 7.5-second sample contributes about five frames to this tail. Repeat borderline results. Render counts in that file are an end-of-window sample and can differ from these review frames.
