# Machinery in motion

The pairs show wave one in the running game. Each left frame starts at 0.12 s. The right frame keeps the same camera and advances the shift clock. All four use Medium at 35° Standard tilt, 300% inspection zoom and a native 1920 × 1080 viewport. Each half copies an 880 × 500 crop pixel for pixel. Only a four-pixel gutter separates them.

| Stop | Right frame | Where to look |
| --- | --- | --- |
| [Deadwater Pass](Pass.png) | 0.73 s | Steam curls above the east boiler’s tall stack. Sparks rise from the slag tray. Both origins follow the building’s angle. |
| [Limekiln Cut](Cut.png) | 0.55 s | Follow the uneven limestone fragments uphill. Their lower edges sit against the belt face along its incline. |
| [Salt Exchange](Exchange.png) | 4.33 s | The loaded spreader travels to the other end of the west gantry. Its shoes ride on top of the rails, with the splice plates along the sides. |
| [Low Tide Works](Works.png) | 0.35 s | The middle sump starts immediately after the first exposure. Its blades accelerate from the parked angle while the other pumps stay still. |

The isolated terrain, quarry, salt and coast checks passed 440 assertions. They test the vent origins and fixed particle budget, the belt and rail contact points, and continuity when the sump changes banks. The conveyor still feeds its fragments at even intervals. The flyover hides the lower part of the middle sump in this view. These stills cannot establish frame pacing.

Run from the project root with a display available. Append `-- Exchange` to repeat just the gantry pair.

```sh
godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/yard_frames.gd
```
