# High rendering review · 09–12

**No stop qualifies for campaign admission.** These are real-time measurements on a hosted Mac with an Apple M1 (Virtual) CPU and an Apple Paravirtual GPU, running Godot 4.7.2 in the editor’s debug build through ANGLE. No physical M4 Max was available. Neither the hosted frame rate nor the fixed-clock films establish how that Mac will perform.

[Hosted run](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50127730674) · [All samples and host information](High.json) · [Hardware checks](../../../test/highgate/README.md)

The table uses the regular renderer on each road, 1920 × 1080 window and world, 165% Play, Standard tilt, High with shadows, one 4096 px atlas and 4× MSAA. Auto quality, VSync and frame cap were off. Each sample follows the GOOD order to 24.1 seconds into the selected wave, warms the view for twelve frames and measures at least eight seconds of wall time. Performance monitors in the final frame give the call and primitive counts.

| Stop | Wave | FPS | 1% low | Average ms | Worst ms | Game update ms | Calls | Primitives | Rendered frames |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 09 | 13 | 8.70 | 0.53 | 114.9 | 1903.0 | 5.4 | 742 | 1,364,289 | 73 |
| 09 | 25 | 7.79 | 4.26 | 128.4 | 234.7 | 6.5 | 789 | 1,488,302 | 63 |
| 10 | 13 | 4.89 | 0.45 | 204.6 | 2202.6 | 5.4 | 647 | 963,366 | 47 |
| 10 | 25 | 10.40 | 4.24 | 96.1 | 236.0 | 4.6 | 753 | 1,236,102 | 84 |
| 11 | 13 | 9.37 | 1.14 | 106.7 | 875.1 | 3.6 | 535 | 911,516 | 75 |
| 11 | 25 | 8.44 | 4.02 | 118.5 | 249.0 | 6.0 | 702 | 1,378,488 | 68 |
| 12 | 13 | 7.20 | 0.92 | 138.8 | 1084.0 | 4.2 | 619 | 907,182 | 58 |
| 12 | 26 | 7.99 | 3.94 | 125.1 | 253.9 | 5.8 | 729 | 1,040,236 | 64 |

The frame times include display and driver waits. The game-update column times a smaller section of the loop. A slow overall frame cannot be attributed to one mesh, one function or the GPU from this data alone. The short samples make a single hitch disproportionately important to the 1% low. These views also ran with the experimental indexing path. It found **zero** eligible batches and produced identical pixels on all four roads. Its runs are in the raw report as repeats. There is no measured basis here for enabling a geometry change.

The Linux check also rendered all four stops on High using Mesa llvmpipe. On this shared CPU even one frame took seconds. The hosted Mac is the more useful diagnostic for this build. A full check still needs two 60-second runs at 3456 × 2168 on a physical Apple GPU, plus the existing eight campaign controls. The separate High Gate app collects those readings locally. The four routes remain in the field preview regardless of the outcome of a single test.
