# Tap street at dusk

[1.10.0 before](Before.png) · [2.0.0 after](After.png) · [Head of line in motion with sound](Head-of-line.mp4)

Both stills show the GOOD order at **48.7 seconds into wave 30**. The tank, intake and pump are in the same positions. Both are native 1920 × 1080 at Play 165%, Standard tilt, Medium. The earlier frame comes directly from the [1.10.0 survey](../../1.10.0/frames/taps/Final.png). The new frame follows the 2.0.0 run from the opening. Its spending, supporting posts, wrecks and firing moments differ. The 1.10.0 frame was captured on macOS and the new one under Linux OpenGL. No image filter or colour correction was applied to either file.

## What caused the lavender

The district paint shader was repainting nearly every middle tone, including the fabricated steel on the final train, with a mauve door colour. Cool fill light amplified that cast, and the regional material replaced the train's soot finish. Fixing only the lights would have left purple armour.

* Tap street now uses a cool grey fill, a low warm sun and neutral limestone. The skyline, window light, amber lamp pools and shadow direction stay intact.
* Cab doors carry an oxide stripe over a worn blue-grey base. The paint respects the value of the donor panels. Fabricated armour carries only a trace of it.
* The three wagons use a separate sooted finish. Watch the copper pipe elbows, coarse steel and warm tank seams in the moving shot. The intake's soot never transfers to ordinary traffic.

## Read at Play

Median display values from the same small image regions in both stills. Luma uses Rec. 709 weights on 8-bit display values. The darker draw train now separates from the asphalt and the post beside it.

| Sample | Before RGB | After RGB | Before luma | After luma |
|---|---:|---:|---:|---:|
| Head of line | 86 / 68 / 73 | 70 / 60 / 53 | 72 | 62 |
| Empty asphalt | 78 / 70 / 69 | 78 / 73 / 70 | 72 | 74 |
| Ratchet at the bend | 91 / 77 / 69 | 92 / 80 / 69 | 79 | 82 |
| Streetlamp pool | 166 / 123 / 94 | 167 / 127 / 94 | 130 | 133 |

On the train, the share of pixels where both red and blue exceeded green by at least five levels fell from **47.1% to 0.7%**. The middle 95% of its sampled luma runs from 5 to 112. Below are the pixel regions for checking this result. The upper bounds are exclusive.

| Surface | Left, top, right, bottom |
|---|---|
| Train | 488,374,536,441 · 533,383,579,442 · 618,449,709,505 · 789,474,844,547 |
| Asphalt | 410,226,452,279 |
| Ratchet | 618,306,671,378 |
| Lamp | 1493,269,1557,307 |

## Reproduce

Use Godot 4.7.2 from a complete checkout with the original timestamp receipt. The still driver uses that receipt for timing only. It follows this campaign's actual dispatches. The action driver runs High at 210% and 1× speed, following the first reservoir separation over six seconds from 48.8 s. Its 12 recorded frames per second suit frame inspection. See the separate benchmark for performance.

```sh
mkdir -p /tmp/tap-dusk
godot --headless -s test/season/hauls_test.gd
godot --windowed --resolution 1920x1080 -s test/season/dusk_replay.gd -- taps /tmp/tap-dusk final stills 12
bash test/season/upper_action.sh mainhead /tmp/tap-dusk
```

The fleet regression passed 6,473 checks, including separation of the boss and escort materials. The film command uses Xvfb and FFmpeg on Linux.

After recording finished, Godot reported 14 objects and four resources still in use at exit from the Linux capture driver. The delivered film contains all 72 action frames and six seconds of stereo game audio, with a measured peak of −1.0 dBFS. The cause of the shutdown report remains unverified.
