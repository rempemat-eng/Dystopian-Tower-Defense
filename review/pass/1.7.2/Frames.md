# Fully equipped crews on High

**Hosted Mac only.** 0 of 16 samples reached 60 FPS. All used the Compatibility renderer through OpenGL, ANGLE and an Apple paravirtual Metal device. These figures cannot predict the frame rate on Matt’s M4 Max.

[Job receipts](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50090706331) · 2f2d1f81 · Godot 4.7.2 · 1920 × 1080 · Standard 35° · Play 165% · HUD on · High · 4× MSAA · 4096 px shadow atlas · automatic reduction off · VSync off · no engine cap · dummy audio.

The untrained GOOD order selected the busiest eight seconds in the final third of each stop by the sum of simultaneous vehicles. A second launch replayed that wave to the same starting time, camera, post IDs, locations, purchases, reserve, wallet and vehicle count. Both runs held player input after that point. The clock counted every frame until eight seconds of gameplay elapsed. Long stalls can make that take longer in real time.

In the second launch the test bought 54 more refits across 57 installed posts at the normal prices. Temporary grants covered the exact costs. The test kept each Q or E choice and used Q on posts that had yet to choose. Stronger crews can clear the next vehicles sooner, so traffic counts can diverge. Both clocks started after the posts were fully assembled.

Each pair reads GOOD / fully equipped. Q3 and E3 count the posts at each capstone. No training or spell upgrades were applied.

| Stop | Wave · start s | Posts | Q3 count | E3 count | Extra buys | Extra scrap | Vehicles at start | Vehicles, mean |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 13 · 37.5 | 5 | 1 / 2 | 3 / 3 | 5 | 328 | 14 | 16.0 / 14.8 |
| Limekiln Cut | 17 · 40.6 | 6 | 3 / 5 | 1 / 1 | 7 | 381 | 19 | 19.7 / 18.5 |
| Salt Exchange | 18 · 70.8 | 7 | 1 / 3 | 4 / 4 | 9 | 432 | 15 | 17.3 / 16.8 |
| Low Tide Works | 18 · 59.8 | 6 | 4 / 4 | 1 / 2 | 2 | 135 | 15 | 16.6 / 16.7 |
| Ropewalk | 21 · 11.5 | 9 | 4 / 7 | 1 / 2 | 13 | 758 | 8 | 7.4 / 6.8 |
| Rag mill | 22 · 25.1 | 8 | 4 / 6 | 2 / 2 | 7 | 352 | 7 | 8.4 / 8.5 |
| Dry Dock 12 | 22 · 74.2 | 8 | 6 / 8 | 0 / 0 | 4 | 252 | 9 | 10.8 / 10.7 |
| The thaw line | 22 · 55.5 | 8 | 4 / 5 | 2 / 3 | 7 | 311 | 23 | 23.6 / 23.6 |

Mean FPS comes from wall time. The 1% low is the reciprocal of the mean slowest 1% of frame durations. Update time covers the game loop. Draw calls and triangle counts describe the final frame.

| Stop | Mean FPS | 1% low FPS | Mean ms | Change ms | Worst ms | Update ms | Calls | Triangles, M |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 8.15 / 10.26 | 0.90 / 5.24 | 122.7 / 97.5 | -25.3 | 1117.9 / 191.0 | 9.35 / 7.42 | 666 / 685 | 2.18 / 2.05 |
| Limekiln Cut | 5.49 / 5.63 | 0.68 / 2.46 | 182.2 / 177.6 | -4.6 | 1475.1 / 407.1 | 14.09 / 12.51 | 816 / 777 | 2.05 / 2.06 |
| Salt Exchange | 10.03 / 8.43 | 4.83 / 4.32 | 99.7 / 118.7 | +18.9 | 207.2 / 231.4 | 7.55 / 9.37 | 670 / 680 | 2.23 / 2.17 |
| Low Tide Works | 6.36 / 6.24 | 2.41 / 3.30 | 157.2 / 160.2 | +3.0 | 415.2 / 302.8 | 10.20 / 10.79 | 829 / 838 | 2.23 / 2.25 |
| Ropewalk | 9.64 / 10.68 | 3.43 / 5.88 | 103.7 / 93.6 | -10.1 | 291.4 / 170.1 | 4.40 / 4.31 | 600 / 638 | 1.22 / 1.23 |
| Rag mill | 12.50 / 11.09 | 2.00 / 1.05 | 80.0 / 90.2 | +10.2 | 758.0 / 1682.8 | 3.46 / 3.81 | 659 / 686 | 0.83 / 0.86 |
| Dry Dock 12 | 7.07 / 7.17 | 3.11 / 3.64 | 141.5 / 139.4 | -2.1 | 321.7 / 274.8 | 8.00 / 7.84 | 591 / 581 | 1.49 / 1.48 |
| The thaw line | 4.56 / 4.52 | 2.59 / 2.53 | 219.5 / 221.4 | +1.9 | 385.8 / 395.3 | 22.93 / 18.95 | 1112 / 1136 | 2.64 / 2.67 |

Each short sample contained 55–110 frames. The slowest 1% therefore covers very few frames per run. Treat those tails as individual stalls.

Both loads completed all eight stops. All 1,176 intervals exceeded the 16.67 ms frame budget. The live simulation covered 8.01–8.11 seconds per sample. The engine submitted 1,176 frames.

Averaging each stop equally gave 138.3 / 137.3 ms per frame. Fully equipped crews coincided with higher frame times at 4 stops. The largest changes were Salt Exchange (+18.9 ms) and Deadwater Pass (-25.3 ms). The original order ran first on each worker. Traffic changes, driver warm-up and host load can outweigh the added meshes. A single pair cannot isolate the cost of refits.

The game update averaged 10.0 / 9.4 ms, 7% of the combined mean frame time. At the longest stall (Rag mill, fully equipped), the update took 3.4 of 1682.8 ms. The larger delay falls outside the measured update. These counters cannot separate rendering, presentation, driver and host scheduling time.

The thaw line warrants the first physical check. With 23 vehicles at the start, it had the most drawn triangles and calls in both final frames. Its update alone averaged 22.93 / 18.95 ms on the host. Repeat wave 22 at 55.5 seconds on the physical Mac and profile traffic, targeting and scene updates before changing any art settings.

**Physical test still required.** Follow the [hardware procedure](../../../tools/highwatch/README.md) on the M4 Max at native 3456 × 2168 with the release template. Repeat the busiest late minute twice per stop, check 1% lows and repeatable stalls, and keep power and display settings fixed. The in-game Settings benchmark is a shorter wave-ten test.

An [earlier trial](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50089641385) timed eight wall seconds. Slow virtual frames hit the game’s 150 ms update limit and one roster changed mid-test. The revised comparison above uses the same duration of play and holds the paired rosters fixed.

[Raw paired samples](Frames.json) include draw calls, primitives, update time and the matched starting roster. This timing pass predates the last nozzle and sight-line refinements. It measures the expense of installing the upper refits on every deployed post. It is not a hardware sign-off for the final binary.
