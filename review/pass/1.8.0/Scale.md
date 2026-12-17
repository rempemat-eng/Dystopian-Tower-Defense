# Recognising the convoy

[All 38 measured models](Scale.csv) · [Colour keys](../../next/plans/light-and-livery.png) · [Eight lighting tests](Livery.png)

## Read at road scale

The Picker, Bowser and Breaker keep their heading, spacing, geometry and camera in eight passes. Follow the tank bands and cab roofs through the rows. The mineral deposit and the donor enamel change independently. The scorched steel, glass, rubber and chalk tally marks still belong to the same convoy. Wind registry gets glare from a salt lake. Filter beds has a green reflection under cloud. At Kilometre zero a low dawn key catches the sunward rims. A warmer rim against cool slate separates the silhouettes at Tap street.

![The same three vehicles in eight site finishes](Livery.png)

These are colour studies on a common test strip. The location surveys show the actual plans. Full production scenery and weather still require testing on those roads. At Play the finish on a small cab can be harder to distinguish than the change in light on the tank and road.

## Size against the existing machines

The 35° close portraits fit each subject to its own frame. Use the 165% strip for a direct comparison. The standing crew member represents 1.75 m. These measurements use engine units along the road, before framing or zoom. The final column is the rectangle enclosing the parked model, including projecting kit. For example, the Manifold truck with both hoses down has a larger working width than its cab. These figures describe the artwork. Collision and turning clearance need separate checks.

| Machine | Length | Width | Height | Plan area |
|---|---:|---:|---:|---:|
| Bowser | 2.012 | 0.848 | 1.453 | 1.707 |
| Toll collector | 2.698 | 1.088 | 1.544 | 2.935 |
| Last Draw | 6.566 | 0.948 | 1.765 | 6.227 |
| Ward breaker | 3.592 | 1.326 | 1.847 | 4.763 |
| Ballast king | 5.190 | 1.620 | 1.980 | 8.406 |
| Cornice | 3.173 | 1.156 | 2.192 | 3.667 |
| Head of line | 8.551 | 1.902 | 2.321 | 16.267 |

Head of line is 30% longer than Last Draw and occupies 2.61 times the plan area. It exceeds all 37 other models on both measures. The Patch balloon is taller and deployed side gear on some machines is wider. The former Head of line was only 5% longer than Last Draw.

Reproduce the two checks in an imported Godot 4.7.2 project.

```sh
godot --headless -s test/concepts/scale_check.gd -- /tmp/Scale.csv
godot --windowed --resolution 1920x1080 -s test/concepts/palette_line.gd -- /tmp/Livery.png
```

The stills harness used to create two players for audio it never played. It now opens the mixer only for a film. The second render matched the sheet pixel for pixel and the four orphaned audio objects were gone on exit.
