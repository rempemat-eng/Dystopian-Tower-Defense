# What crossed the lane?

The right half of [the original pair](../../play/Deadwater.png) shows two old screen strokes and one real post. In the recorded ninth wave, post 3 was holding cab 383 and winding wreck 362. The small brass nut at the end of the straight line marked the held cab. The yellow sleeve travelled back along the salvage line. A separate nut accompanied the price beneath the wreck. The **+33** was a receipt, separate from those two destinations.

The post had **Right of way**, the final E refit with two independent drums. A normal Tow hook has to choose. The audit also found a loophole on the intermediate E refit that let it start salvage in the last 0.2 seconds of a hold. That exception has gone.

[Play at 165%](Play.png) · [Close at 300%](Close.png)

The photos isolate the same post and refit on Deadwater Pass with a fresh pair of loads, using the game renderer and simulation. The live cab is south of the overturned tank. The two counts in the capture test come from the mesh batch itself. These are controlled comparisons. They do not replay the exact old traffic order.

The winch pays wire through the rollers. A pinned end fitting sits on the near face of each load. As the line comes under strain the sag reduces and the wreck moves across the ground. Its click point goes with it. The drag stops short of the post and preserves its road position for queue and salvage rules. Hovering gives a priority tag. No permanent screen stroke traces the route.

Picker uses the moving vehicle socket. Away from home, Line gang and Mooring post use short-lived world lines to the moving load. The transfer table and Patch balloon already have physical links independent of the overlay. The balloon lowers its worker on a rope. No extra road-to-basket pointer is drawn.

The small fittings are easiest to see at 300%. Attachment to a load uses its oriented footprint, so an irregular bumper can still leave a small gap. The cable is a tension curve with a road-height floor, without collision simulation around intervening objects. It can pass behind a moving vehicle. Turning on Low substitutes a ground trace for the directional shadow.

Reproduce from the project root with a 1920 × 1080 display.

```
godot --resolution 1920x1080 -s test/survey/lines.gd -- --stop=0 --at=9:3141 --out=/tmp/lines
godot --headless -s test/fx_test.gd
```
