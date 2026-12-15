# Native Medium · camera at rest

**The Mac performance gate stays closed.** These short samples took seconds per frame on a Linux CPU renderer. That is unplayable on this computer. The game has not been timed on a Mac. The numbers below are useful for catching rendering mistakes and picking a test scene.

| Dock before | Dock after |
|---|---|
| [![Shadow pass forced](DockBefore.png)](DockBefore.png) | [![Native plate restored](Dock.png)](Dock.png) |

The G key used to change the material tier but leave the High sun shadow pass running on every frame. This prevented reuse of the fixed scenery. The corrected trial follows the campaign. Medium and Low render opaque ground, buildings and their depth into native textures while stationary. Traffic, equipment, moving water and effects stay live. The scenery updates when the camera moves, the tilt changes or the window resizes. High restores the dynamic shadows. Medium keeps material wear and vehicle contact marks but loses long cast shadows. Look at the pipe stacks and the crane on the quay.

## Frame intervals in milliseconds

| Play view | Ticks and raw intervals | Mean | p95 | Max |
|---|---|---:|---:|---:|
| [Dock · previous Medium](DockBefore.png) | [2769–2826](DockBefore.csv) | 6,873 | 10,490 | 10,593 |
| [Dock · current Medium](Dock.png) | [2769–2826](Dock.csv) | 3,008 | 4,621 | 4,640 |
| [The thaw line](Thaw.png) | [3180–3237](Thaw.csv) | 2,522 | 3,142 | 3,607 |
| [Ropewalk](Canal.png) | [1842–1899](Canal.csv) | 3,783 | 4,935 | 5,878 |
| [Rag mill](Mill.png) | [2751–2808](Mill.csv) | 1,543 | 1,848 | 1,923 |

Godot 4.7.2 release template, Linux Compatibility, Mesa llvmpipe 25.0.7 with two raster threads, windowed 1920 × 1080, 4× MSAA, 165% zoom and Standard 35°. Each sample starts from a real wave-one replay. The camera centres on the site at its [inspection tick](../../logic/). The simulation advances three 60 Hz ticks per frame. The first 12 draws settle the camera and cache. The table covers the next 20 intervals between frame-post-draw signals, including simulation, HUD, transfer and render work. It excludes sound, image capture and the cost of moving the camera. The two dock runs have identical ticks and counts at every sample. Other rendering and test jobs shared this CPU for part of the runs. Load varied, so the difference cannot be attributed entirely to caching. One second of simulated traffic does not establish sustained frame pacing.

Append `--medium` to any of the four grid commands, with a scratch output folder. For example, from an imported project run

```sh
godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/frontier/dock/play.gd -- /tmp/dock-medium --grid 0 10 2730 --medium
```

Add `--long` for 60 recorded intervals on a graphics-equipped computer. Each sample checks that the world and presentation are native size, the selected tier is Medium and the cached camera matches. The headless desk tests also change presets while paused, pick a ground site at three tilts and three zooms, resize, then restore High on each road.
