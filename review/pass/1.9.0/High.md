# Uncapped High · the return line

**Hardware proxy only.** These are full-window Godot 4.7.2 runs on Apple M1 virtual Macs using ANGLE, macOS 15.8.3. They compare rendering work and frame pacing. They cannot tell us the frame rate on a physical M4 Max. That test stays with 2.0.0.

[All frame intervals and render counters](High.json.gz) · [First appearances by stop](diagnostics/) · [Original spike list](../1.9.0-field2/High.md)

The first eight-stop run found the largest call count at The thaw line and the most primitives at Deadwater Pass. Each candidate then ran on the **same VM** as both controls, in separate game processes. Each window starts 24.1 seconds into the midpoint or last wave. The same camera, 1920 × 1080 world, 165% Play, 35° tilt, High shadows, 4× MSAA and disabled VSync, automatic quality and FPS limit apply throughout. The test takes the peak of each counter over every frame. Nothing is averaged away for the spike test.

| Stop | Wave | Field 2 worst ms | New worst ms | Median ms | Worst ÷ median | Calls / cap | Primitives / cap | Pass |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| [09 · siphon](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668/job/154622238969) | 13 | 1,903.0 | 162.4 | 75.9 | 2.14× | 762 / 932 | 1,367,996 / 2,218,316 | Yes |
| [09 · siphon](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668/job/154622238969) | 25 | 234.7 | 371.7 | 143.3 | 2.59× | 836 / 932 | 1,627,721 / 2,218,316 | Yes |
| [10 · draw](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668/job/154622239191) | 13 | 2,202.6 | 191.3 | 88.4 | 2.16× | 667 / 934 | 1,049,688 / 2,218,724 | Yes |
| [10 · draw](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668/job/154622239191) | 25 | 236.0 | 304.2 | 119.5 | 2.55× | 774 / 934 | 1,315,556 / 2,218,724 | Yes |
| [11 · registry](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50146317820/job/154631847939) | 13 | 875.1 | 232.7 | 118.9 | 1.96× | 576 / 936 | 957,540 / 2,218,890 | Yes |
| [11 · registry](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50146317820/job/154631847939) | 25 | 249.0 | 130.3 | 84.7 | 1.54× | 761 / 936 | 1,496,062 / 2,218,890 | Yes |
| [12 · ferry](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668/job/154622239055) | 13 | 1,084.0 | 295.4 | 111.5 | 2.65× | 677 / 936 | 969,766 / 2,218,946 | Yes |
| [12 · ferry](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668/job/154622239055) | 26 | 253.9 | 220.8 | 88.4 | 2.50× | 763 / 936 | 1,153,238 / 2,218,946 | Yes |

## What stalled

The earliest usable trace put almost the entire pause between Godot’s pre-draw and post-draw callbacks. During the 1,311 ms First draw frame the update took 9 ms and rendering took 1,294 ms. Neither a path rebuild nor the number of enemies explained it. First-visible draw traces and the response to preheating point to first-use graphics pipelines. There is no Metal compiler trace on this host, so the table identifies correlations rather than attributing every millisecond to shader compilation.

- At the siphon the header sheet and jets first enter view 6.4 seconds into the sample. The instanced working cable follows at 6.8. Priming just the flood left a 1,016 ms frame at 6.78 seconds.
- First draw shows both regional paint formats, exhaust, a torn panel and a gallery flash in quick succession. The earlier pauses lined up with those appearances at about 0.3, 0.6, 1.5 and 3.6 seconds.
- Wind registry brings paint, drill spoil, stack heat and the officer finish into the first second.
- Chain ferry exposes damaged trim early and uses a different draw for the crews’ moving lines. On an isolated launch the finale stalled 1,147 ms at 5.71 seconds, the first appearance of the cable in that cut.

The game now draws these materials and vertex layouts once in a private 96 × 96 viewport. It uses the current shadow and antialiasing settings. The primer covers both single and instanced contacts. The viewport is freed after four submissions so that the in-flight buffers see it too. Material references last for the stop. No traffic, artwork, effects, shadows or player resolution are cut. This trades some first-entry work for steadier combat. The damage panels also use precomputed hinge points instead of reading a whole vehicle mesh back on first damage.

## Limits and earlier tests

[Initial full sweep](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50137091704) · [First paired build](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50138763384) · [Independent starts](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50138860424)

The initial full sweep stayed below 2.61× on all eight new windows. The first integrated pair hit 3.88× on the siphon and 3.32× on First draw. Isolated starts before the final primer exposed 690 ms on the ferry and 572 ms on First draw. Those observations prompted the exhaust, Glider and drill warm-up. The next paired trial still showed outliers. For example, the 365.6 ms First draw frame included 357.2 ms in rendering and 4.7 ms in the update. We extended the primer and added instanced contact shadows. The fast-forward test now renders traffic at 15 seconds of each preceding wave and every second of the approach on **both** the control and the candidate. Previously it jumped directly to the cut and skipped all those earlier draws. The same 24.1–32.1 s interval still counts in full. In that first rerun wave 25 cleared at 1.81× but wave 13 had one isolated 452.6 ms spike at +5.86 s. Render work on the preceding and slow frames was identical (539 calls, 886,624 primitives, four vehicles and 706 nodes). Of that interval 439.1 ms fell inside rendering. We repeated both windows and controls on another VM on the exact same commit. The outlier remains in the paired trial below and the raw data. It cannot be attributed conclusively to the host or the renderer. The registry finale still registered 435 ms during a traffic change in this run. The last version also primes the direct-hit overlay with both of the moving cab layouts, including the coast and salt paint pass. There is no evidence attributing that whole frame to one material. On the final four-host sweep the only remaining breach was the registry finale at 3.36× (+7.75 s), with 454 of 469 ms between draw callbacks. No new vehicle class or node appeared in that frame. The event moved from +1.46 to +0.52 to +7.75 s between builds. The same host also recorded a 4.24× spike in the winter control. We found no reproducible class or spawn behind this variation. Only the registry scenery changed after this sweep. The pan still receives shadows but its flat surface no longer submits 24,480 sediment triangles as casters. Each yard can leave the camera independently. The registry was tested again against both old controls in a fresh job. Its before and after rows use the same survey clock. The three unchanged sites retain their complete paired runs. The table below keeps the earlier runs visible so the change in lead-in can be assessed. Virtual Macs can also stall on the original controls. The measurement covers two eight-second sections per stop, not an entire half-hour shift or an FPS guarantee. The original report used the last frame for render counts. The new comparison uses the maximum for both sides.

Run `python3 tools/highwatch/budget.py review/pass/1.9.0/High.json.gz` to check the recorded windows independently. Sample columns are frame, update, through pre-draw, draw, after draw (all in microseconds), calls, primitives, live traffic, first vehicle types and node count.

## Worst frame in each paired trial

Each link goes to a complete run. The raw data retains every control on each machine. The first scan paired each new stop with two of the eight originals to identify the two ceilings. The subsequent pairs used The thaw line and Deadwater Pass on every host.

| Build | Siphon 13 / 25 | Draw 13 / 25 | Registry 13 / 25 | Ferry 13 / 26 |
|---|---:|---:|---:|---:|
| [Full sweep](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50137091704) | 173 / 177 ms | 159 / 143 ms | 92 / 105 ms | 111 / 160 ms |
| [First pair](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50138763384) | 513 / 240 ms | 241 / 363 ms | 126 / 171 ms | 285 / 188 ms |
| [Exhaust and drill](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50140603346) | 222 / 201 ms | 366 / 276 ms | 204 / 320 ms | 253 / 235 ms |
| [Contacts and approach](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50142268101) | 316 / 464 ms | 238 / 198 ms | 245 / 435 ms | 160 / 155 ms |
| [Direct hits](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50143614668) | 162 / 372 ms | 191 / 304 ms | 236 / 469 ms | 295 / 221 ms |
| [Separated pan](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50145228525) | — | — | 453 / 204 ms | — |
| [Admission · registry rerun](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50146317820) | 162 / 372 ms | 191 / 304 ms | 233 / 130 ms | 295 / 221 ms |

The fixed recording clock used for the downloadable films is unrelated to these uncapped runs.
