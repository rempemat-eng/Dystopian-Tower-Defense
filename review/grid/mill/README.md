# Rag mill · west drying yard

Use **F** to switch between the two return blinds and the short court. At Play zoom, watch the ochre slides beside the lettering. Each travels with the weighted bar at the foot of the linen. A high slide means that row is open. The drying frames screen traffic on the other side. Opening the row in time gives the porter a chance to register a dray.

| [SORT and TURN open](WestBuild.png) | [COURT open](WestSwitch.png) |
|---|---|
| ![Open return rows](WestBuild.png) | ![Court open and return rows covered](WestSwitch.png) |

Both PNGs are full native 1920 × 1080 captures in the first build period at 165% zoom and Standard tilt. The only order between them was the blind change. See the [original busy view](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/0931985/review/logic/mill/NW-Clear.png) and the [current inspection set](../../logic/mill/).

| Grid reference | What changed |
|---|---|
| A1–A16 | The freight road follows an eroded sandstone exposure with the same bedding, joints and shader as the Pass. Loose stone thins out before the road. |
| B5–B6, C1, E6–F6 | Removed scattered studs with trailing bright marks. Folded paper scraps gather by the roll stacks. |
| B7–B8 | The red and white semaphore could project across the road. A guided indicator now runs vertically against the drive housing. |
| E2–F5 | The broad sawtooth roofs have taller glazed faces, hinged fanlights, patched panes and extractor hoods. Work lights and approach markings identify the loading bays. |
| G3–H4 | The wash tank and supply moved west of the pulper door. The foundation and loading lane are reserved during placement. |
| SORT and TURN | Weighted linen extends from bearing-mounted drums. The guides and bottom weights stay full size while the cloth winds up. |

The marker reports the position of the moving fabric. Switching during a wave changes the sight rule immediately. The cloth takes about 0.23 s to settle and the controls take 4.2 s to reset. At some angles a closed blind covers the feet of the adjacent posts. The grid review can judge sight lines in traffic.

Reproduce from a Godot 4.7.2 project after import.

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/mill/blinds.gd -- /tmp/west
godot --headless -s test/frontier/mill/check.gd
```

## Same dispatch at all tilts

| [Low · 29°](Low.png) | [Standard · 35°](../../logic/mill/NW-Clear.png) | [Overhead · 48°](Overhead.png) |
|---|---|---|
| ![Low](Low.png) | ![Standard](../../logic/mill/NW-Clear.png) | ![Overhead](Overhead.png) |

These are native 1920 × 1080 frames from the northwest Play camera, with no simulation step between them. The 35° check after cycling camera positions matches the grid PNG byte for byte. The original and revised grid runs reached the same tick, cash, water, actors and firing crew. The edge of a hanging blind can still cover the bottom of a nearby post.

Run `godot --windowed --resolution 1920x1080 -s test/frontier/mill/play.gd -- /tmp/grid/mill --grid 3 10 2712 --angles`. The two additional views and a repeat of Standard appear in `/tmp/grid/mill-tilts`.
