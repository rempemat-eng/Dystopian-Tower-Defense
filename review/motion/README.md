# Fitting a post

![Three transaction sequences on Deadwater Pass](Installation.png)

Each row is one live order at 35, 122, 209 and 346 ms. Read left to right at 100%. The first order sets the feet, raises the frame and seats the equipment. The second keeps the lower structure while the new fittings go on. The third releases the post immediately and returns 87 scrap on the 135 spent. These are 308 × 246 pixel crops from the same 1920 × 1080 High view at 165%. The four-pixel gutters are outside the crops.

The commissioning material and footprint share a height limit tied to the current post. Each order gets its own material until the mechanism seats or fires. Loading a save skips construction. A second crew sharing the same stock stays complete. A braking vehicle takes a short set towards its front axle, with a longer return on a loaded frame. Holding a queue still lets the springs settle.

Use `godot --headless -s test/rig_motion_test.gd` for ordering, stock isolation, resume, firing, pause, braking and recovery. To recapture on a display use `godot --audio-driver Dummy --resolution 1920x1080 -s test/rig_motion_test.gd -- /absolute/output.png`. The windows are real transactions on the first shift. No map inspection uses this sequence.
