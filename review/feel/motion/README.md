# Main 06 · One crossing, ten shifts

[Joint travel](Stroke.png) · [Pressure and tension](Return.png) · [Verge and sky](Reel.png) · [Contact and roll](Contact.png)

These sequences use the campaign viewport on Deadwater Pass at 1920 × 1080, High, 35° and 300% zoom. They are controlled drills on the road. The shutter starts one tick before the first event. Subsequent times are measured from the event. Each panel contains an unscaled crop of the rendered frame. The print script reopens the sheet and compares every pixel of each crop with the frame.

### The posts

The test buys Ratchet, Pitch pot, Long sight and Cloudburst and takes all four to level three on the first branch. The other crews use their first issue. Transfers and purchase budget are staged. Between the photographed frames the crew dispatchers, sight checks, delayed events and cooldowns advance at sixty ticks per second. A durable Bowser holds on the scale, except where the Road comb takes its last crossing. The Glider holds on its flight path until Cloudburst brings it down. These drills isolate the joints from normal traffic.

* [Stroke](Stroke.png) catches the Ratchet between bursts, Stovepipe returning from its arc, Long sight recovering its line and Bottle rack waiting after the second stroke. The rack is still waiting in the last frame.
* [Return](Return.png) shows the short sweep of Pitch pot, Standpipe holding under pressure, Night watch moving across its mark and Tow hook tightening. The three sustained traces follow the working joints.
* [Reel](Reel.png) follows the last segment of Road comb back to the verge and shows Cloudburst lifting to a Glider. The actual strip state controls the drum.

### The convoy

[Contact](Contact.png) uses three simultaneous arrivals on the second visit to the crossing. Each post has a clear line to its assigned target. One Buggy takes a hit, one Bowser has one hit left, and the Toll collector carries three plates. The poses and loose material come from the game’s own hit, kill, plate and wreck events.

The springs compress over the axle while the wheels keep their road contact. The near panel catches the light first. An overturned Bowser keeps its donor body. The side of the cage takes the weight and rocks once. The support follows the hull profile right through the roll and a restored wreck starts settled. Loose pieces travel in road coordinates, skip once and slide. Panning and changing quality no longer reshuffle the debris fan.

Night watch’s small search movement and the secondary reel are easier to see in motion than in stills. The sequences show the timing at a close camera. They do not establish how much of it a player sees at Fit in a full wave.

### Checks

| Suite | Checks | What the suite covers |
|---|---:|---|
| Crew stroke | 76 | Live pivots, two-stage action, real cooldown, pause and restore |
| Load motion | 561 | Directional response, combined spring travel on Runner and Picker, tip support, contact times and camera motion |
| Rig motion | 104 | Commissioning, braking and landing on the correct tick |
| Line vehicles | 1,288 | Poses and clearances on the campaign fleet |
| Road effects | 166 | Projection, visibility and budgets |

All five passed on Linux. These counts refer to assertions inside controlled tests.

### Repeat

Use an imported project, a display, Python and Pillow. The scripts use a temporary profile and leave campaign progress untouched.

```sh
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/work_cycle.gd -- /tmp/action
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/load_cycle.gd -- /tmp/action
python3 tools/motion/print.py /tmp/action review/feel/motion
```

Run the same two Godot scripts headless without the output path for staging checks. Run `test/stroke_test.gd`, `test/load_motion_test.gd`, `test/rig_motion_test.gd`, `test/line_fleet_test.gd` and `test/fx_test.gd` headless for pose, timing, wheel clearance, projection and budget checks.
