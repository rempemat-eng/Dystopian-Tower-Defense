# Dry Road · first size trial

**Historical measurements.** These bounds predate the longer, narrower [rail shunter](stance/) and the separately gated [moving trial](../dry/). The trial measures the current packed meshes, applies bend clearance on both lanes and restricts the shoulder pass to three reaches. The earlier close-queue collisions below describe the reason for that change.

The six rigid vehicles fit the fixed roadside openings at the [proposed Play sizes](README.md). Leave the new models out of dispatches pending review. A straight queue fits too, but two Runners taking the inside of a tight turn would need more room.

| Study model | Length × width × height, m | Straight gap, m | Salt stop line to arm, spare m | Tightest bend, projected gap, m |
|---|---:|---:|---:|---:|
| Runner | 1.20 × .487 × .608 | .12 | .840 | −.500 |
| Breaker | 1.51 × .801 × .476 | .06 | .685 | −.060 |
| Picker | 1.47 × .459 × .770 | .05 | .705 | .001 |
| Auger | 2.05 × .857 × .686 | .07 | .415 | −.049 |
| Bowser | 2.05 × .813 × 1.469 | .07 | .415 | −.075 |
| Road boss | 1.80 × .719 × .707 | .12 | .540 | −.024 |

Measurements include the entire model, from buffer to rear fitting. Straight gaps use two identical vehicles and the game's centre spacing. The Breaker borrows the Buggy slot. The Road boss has a trial slot of 1.80 m. The Salt figure measures the distance remaining from the vehicle nose to the centre of the lowered arm when stopped.

**Static survey.** All 98,496 vehicle poses cleared the fixed obstacles. Follow the exact bearings through Deadwater Pass, both Limekiln Cut approaches and Salt Exchange at intervals of at most 4 cm, including both tangents at every join. Check each vehicle box with 3 cm of additional room on every side against the built scenery triangles. Sweep the Runner through the full .98 m shoulder, folding in over two metres approaching the Cut scale. Include the Auger's full roof even where it normally goes underground. Exclude surface detail below .12 m, light and weather effects and moving freight. This survey covers individual vehicles and fixed obstacles. It leaves moving loads, mixed queues and the articulated Last Draw to separate checks.

**Queue stress test.** A negative number shows where two vehicles' plan silhouettes overlap when projected along their line of centres. That flags a risk, even when parts pass at different heights. A second probe allowed an extra .10 m between identical trucks and .80 m between shoulder riders. That cleared all four sampled routes. Before a live swap, adapt spacing to the actual path through a turn, especially on the short inside shoulder. Keep the existing straight gaps. No game traffic was changed.

Run `python3 test/dry_road/clearance.py` from the project root with Godot, NumPy and SciPy installed. It rebuilds the six prototypes and scenery in a temporary folder. The check fails on an obstruction, a straight gap under .04 m or an unsuccessful second probe.
