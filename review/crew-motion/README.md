# First shift, Deadwater Pass

[Six native frames](Return.png) follow the first discharge from the Stovepipe on the inside of the western approach. Read left to right, then down. The camera stays at Standard 35°, Medium, 300%. Each rectangle is 804 × 456 pixels from the same area of a 1920 × 1080 frame. The game runs with the starting purse, the installed gate crew and normal traffic. The interface is hidden.

| Seconds after release | Visible event |
|---|---|
| 0.000 | The post takes the impulse. |
| 0.200 | The load is in flight. |
| 0.467 | The ground impact has occurred and the head has lowered. |
| 0.717 | Recovery continues. |
| 1.067 | The head returns to aim. |
| 1.350 | Ready before the next discharge. |

The angle follows the remaining cooldown. Obstructed sight lines and refits that change the delay also change the duration of the dip. Shot cadence, targets and damage are untouched.

The [rig checks](../../test/rig_motion_test.gd) distinguish tracking, a departing lob and a blocked spray from a real hit. They check for a still lamp on marking, a turning reel during salvage, paused joints and a return to aim on four heavier posts. Previously the lamp recoiled, the target flashed on launch or marking and the salvage reel could stay still while a cable was winding. The [capture test](../../test/return_frames.gd) checks the first launch, recovery, return to rest and every rectangle against the native frame before saving it.

## Traffic    /    stop and release

[Queue motion comparison](QueueStop.png) shows the original suspension and the revised response on the south bank of the Pass. The two cabs are a controlled braking drill at 35° and 300%, captured from the game at 3840-pixel density. The movement is only a few pixels. Follow the loaded body's height relative to its front tyre as it brakes. The tyre should stay in contact as the body settles.

The chassis used to bob with the wheels. The new model takes its speed from distance actually travelled. It steers the leading wheels into the curve, compensates tyre position for pitch and roll, and lets heavier loads settle more slowly. A driver stuck in traffic can still want to go fast, but the animation now sees a stopped vehicle. The [fleet tests](../../test/fleet_test.gd) check real tread vertices through bends, stops and the change in bridge grade. The seven pending designs are still confined to the review tools.

## The crossing    /    installation

![Twelve Play frames of the same post](Assembly.png)

Each row shows the same four instants, 35, 122, 209 and 346 ms. First the foot, braces and carriage seat in order. On the second row the crew refits the same deck. The third shows the sale and scrap receipt. These are native Play crops from the [rig checks](../../test/rig_motion_test.gd). The first real shot can interrupt the assembly. Reloaded posts appear fully installed. Pausing holds the model and its cast shadow together.
