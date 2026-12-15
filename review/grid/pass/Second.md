# Deadwater Pass · second grid check

[NE clear](NE-Clear.png) · [NE HUD](NE-HUD.png) · [SW clear](SW-Clear.png) · [SW HUD](SW-HUD.png) · [Original views](../../logic/deadwater/)

The left half of each pair comes from the 12:43 inspection archive. The right half shows the same wave 9 replay at tick 3804, Standard 35°, 165% Play. The archived state and the new state have the same SHA-256, starting with `7bbcd39684e4`. Each cell measures 120 pixels on each side. The pairs preserve the source pixels.

| Cells | Finding and change |
|---|---|
| [NE B14–C14](NE-B13-C15.png) | The two black uprights were freestanding props. The old booms had already gone. Removed the uprights. |
| [SW F6–F7 and G7](SW-F5-H8.png) | Two pairs of short orange rails lined a shallow dry wash. The wash has no drop here. Removed the pairs and kept the wash open. |
| [NE H9](NE-H7-I10.png) | The pump motor cast a circular shadow onto bare ground. A slatted hood now ties its shadow to the pump frame and shades the motor. |
| [NE A10–A11](NE-A9-B12.png) | The meter van stood beside a nearly invisible access path. It now sits parallel to the cliff on a gravel apron with worn entrances. |
| [SW H1](SW-G1-I3.png) | The chevrons belong to the Glider landing mat. The compacted landing strip meets the stop, with a Glider stencil, edge lines and threshold marks. |

![Glider approach, before and after](SW-G1-I3.png)

![Pump bank, before and after](NE-H7-I10.png)

## The landing strip also needed a placement fix

The original reservation stopped short of the touchdown area. The new boundary includes 0.92 m for a scaffold footing. On the quarter-metre survey the accepted area drops by 3.5625 m² to 289.125 m². That is 0.09375 m² below the earlier 1.5× target. The [area regression](../../../test/crossing_test.gd) records that change and checks all 18 authored plots. The convoy road, tower ranges, crew prices and original orders stay the same.

Version 10 validates the complete old checkpoint before moving any displaced crew to the nearest legal combination of sites along the depot road. Positions change only on the new strip. Cost, upgrade, statistics and order stay intact. A Road comb gets a new connection. The title shows a notice. If both verges are full, the original checkpoint is backed up and a specific warning explains why it cannot resume. [Migration tests](../../../test/profile_rules_test.gd)

```sh
godot --headless -s test/grid_pairs.gd -- deadwater pass NE:B13-C15 SW:F5-H8 NE:H7-I10 NE:A9-B12 SW:G1-I3
```
