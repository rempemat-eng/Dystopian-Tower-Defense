# Medium · first camera pass

Reference build 0f37720, original 35° camera and original crew meshes. Each window replays the same wave and receipt as the corresponding image in [the first camera pass](../README.md). Each includes 120 consecutive F3 presentation intervals after warmup. See [raw intervals](Medium35.csv) in µs and [device and scene receipts](Medium35.jsonl). The scenes use 165% Play, a native 1280 × 720 window, 1× simulation steps of 50 ms, fixed Medium with automatic reductions disabled and a 60 fps ceiling.

| Window | Wave | Median ms | Mean ms | p95 ms | Longest ms |
|---|---:|---:|---:|---:|---:|
| Deadwater Pass | 8 | 380.5 | 385.9 | 531.5 | 660.5 |
| Limekiln Cut | 9 | 560.6 | 730.4 | 1,752.6 | 2,607.7 |
| Salt Exchange | 10 | 466.2 | 527.6 | 1,017.1 | 1,845.6 |
| Low Tide Works | 9 | 708.4 | 747.2 | 1,129.1 | 2,105.3 |

**Medium is unstable on this host. Expansion is on hold.** The Linux guest uses Mesa llvmpipe software rendering. Replay workers were suspended for this measurement. The guest still reported 84,802 additional CPU ticks of steal time across its virtual cores during this run. This result cannot establish Mac performance. Rerun `tools/benchmark.py` on hardware before drawing conclusions about GPU cost. These data predate the 29° full-detail pass.
