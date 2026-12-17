# Working shifts

Both cameras stay on one deployed post in a real Campaign order, at 265%, High, 35° and 1920 × 1080. Each film lasts nine seconds, sampled at 12 frames per second with the game mixer. The operator makes the same purchases as GOOD. No training, spell or spawned target is involved.

| Crew | Study | In play | Watch |
|---|---|---|---|
| Wrecking ball | [Refits](../../1.8.0/kit/ball-refits.png) | [First draw · wave 16](draw.mp4) | From 27.0 seconds into the wave. Watch the change of bearing and the recovery after the single swing. |
| Quay runner | [Refits](../../1.8.0/kit/ferry-refits.png) | [Chain ferry · wave 15](ferry.mp4) | From 6.4 seconds into the wave. Watch the powered cradle between the two landings. One release occurs during this cut. The crossing costs time. |

[Measured kit clearances](../Art.md) · [The full minute at Play](../Films.md)

To repeat, use the checkout in a temporary Godot project with a new application name and remove its main scene setting. Use a 1920 × 1080 window. Run `godot --write-movie draw.avi --fixed-fps 12 --resolution 1920x1080 -s test/season/crew_reel.gd -- draw` or substitute `ferry`. Keep the final 108 frames. The reader checks that a release occurs and that the cut never leaves the selected wave.
