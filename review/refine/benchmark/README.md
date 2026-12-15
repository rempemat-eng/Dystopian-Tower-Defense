# Main 06 · Mac frame test

Open **Benchmark / 3 min** from the title. Keep the same window size and leave Dustline in front. After all three presets, choose **Copy report** or press **Enter**. **Show file** reveals `Dustline-benchmark.txt` in Finder. **Esc** leaves the test.

[Title](Title.png) · [Low](Low.png) · [Medium](Medium.png) · [High](High.png) · [Results](Results.png) · [Software report](Linux.txt)

## What runs

Seven fully fitted posts face the Gate tug and its escorts at Low Tide Works. This is the Standard tenth dispatch at Fit and 35°. The test loads the same crews and plays seconds 15 through 75 on each preset. It switches off automatic quality changes. High includes cast shadows. The normal traffic, tide, lighting, receipts and effects use the game’s own renderer and 60 Hz simulation.

The title stays suspended. The dispatch uses a temporary profile and an isolated camera. No waves are marked complete, and no campaign checkpoint or user preference changes. Cancelling, leaving the foreground or resizing invalidates the run. Only a completed run replaces the report.

The default macOS path is `~/Library/Application Support/Godot/app_userdata/Dustline/Dustline-benchmark.txt`. On other platforms **Show file** uses Godot’s local user directory.

## Reading the result

- Average divides elapsed wall time by the number of frame intervals. Worst keeps the longest single interval, including stalls. At 60 FPS one frame has 16.67 ms.
- Each measurement ends at the first complete interval reaching 60 s. The game cap and requested VSync mode are in the report. The test records frame pacing, including any wait for presentation. It cannot isolate GPU execution.
- Rebuilding between presets and twelve preparation frames per preset stay outside the clock. The three native preset stills come from those preparation frames. No screenshot readback occurs during the timed sections.
- The software sample below exercises report generation. It is a Linux run on a shared CPU under Mesa llvmpipe while other captures and tests ran alongside it. That driver warns that changing VSync is unsupported. The numbers cannot predict Mac performance.

## Linux verification

The [title](Title.png) is 1920 × 1080. The three preparation frames and result are full-size captures at 1280 × 720. The sample uses game revision `b187dd2` with a private display and three Mesa worker threads.

| Preset | Mean (ms) | Worst (ms) | FPS | Intervals | Elapsed (s) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Low | 7707.06 | 10529.07 | 0.1 | 8 | 61.656 |
| Medium | 6842.16 | 15840.19 | 0.1 | 11 | 75.264 |
| High | 8475.56 | 11557.43 | 0.1 | 8 | 67.805 |

The run completed and returned to the title. Only 8 to 11 intervals fit in each section on this host. That makes the result unsuitable for ranking presets. Each sample includes the full final interval, which accounts for the overrun when one frame took almost 16 seconds.

The first run caught [frozen scrap receipts above the table](ResultsBefore.png). Results now retire the projected layers along with the navigation controls. [Results](Results.png) shows the same stored readings replayed through the corrected in-game panel. A regression check covers a second launch and verifies that its markers return.

The [capture script](../../../test/benchmark_proof.gd) clicks the title button, checks the reported text against the file, then returns to the title. Run on a desktop with a separate output folder.

```sh
godot --windowed --resolution 1280x720 -s test/benchmark_proof.gd -- /tmp/dustline-bench --native
```
