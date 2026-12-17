# Mac frame test

1. Open Dustline on the display and at the window size you normally play with. Open **Settings** from the title screen.
2. Under **Advanced**, click **60 FPS** to test ordinary play or **Uncapped** to measure spare capacity. Run both for a direct comparison. Keep Dustline in front without resizing. Each run measures six minutes plus setup time. Esc cancels safely.
3. On the results screen press **Enter** to copy the report, or choose **Show file**. Please send the reports with your display refresh rate and whether the Mac was plugged in.

The two modes write separate files in Dustline’s application support folder, `Dustline-benchmark.txt` and `Dustline-benchmark-uncapped.txt`. Only complete runs replace those files. Progress, settings and campaign checkpoints stay untouched.

## Reading the results

- At 60 FPS the budget is **16.67 ms per frame**. The 1% low averages the slowest one percent of frame times, then converts that time to FPS. A low number points to uneven motion.
- Each preset summary names its slowest stop and counts stops with any frame longer than three times that stop’s median. The second table locates these spikes in the wave and shows how much of the worst frame was spent in the game update. This cannot isolate GPU or operating system delays.
- The uncapped run requests both the frame cap and VSync off. Check the recorded settings at the top. A display driver can still limit speed.

## Coverage

All 16 Campaign finales use their actual roads and dispatches. Each watch places seven posts through the campaign’s building rules, starts a busy 7.5-second section, and repeats it on Low, Medium and High. The final eight use each stop’s full default crew list. Standard tilt, Play 165%, native draw size, 1× traffic, automatic reductions off and High shadows on stay fixed. Setup and twelve warm-up frames are excluded from the timers. Draw calls, geometry and memory describe the final sampled frame, not a maximum.

These are new, longer encounters. Compare the two modes on the same build. The earlier eight-stop, wave-10 reports measure a different workload.
