# Last Draw · the return grade

The cab turns first. Watch the pale tank swing on the first pin, followed by the rust tank on the second. These are consecutive poses of the prototype on Deadwater Pass, advancing 2.12 m between frames. The three crops in each strip come straight from the game renderer at 1920 × 1080. The train stays out of live dispatches.

**Play · 165%**

![Three stages of the articulated turn at Play](DrawbarsPlay.png)

**Inspection · 300%**

![The same turn at full zoom](DrawbarsDetail.png)

## What changed

The old twin bars looked hinged but joined both beds rigidly. Each shorter tank chassis now has a triangular drawbar with a single eye between the jaws on the preceding frame. The steering axle, two pins and rear tracking axle follow the same wheel path in order. A bend demands more road between pins than a straight. Solving for the actual straight-line span keeps the joints together. The tracker walks back along the entered road, including through the second visit to the Pass crossing. It continues along the end tangents while a trailer is still entering or departing.

## How much room it needs

At **6.55 m** long, up from 6.20 m, the model measures **0.895 m** across and **1.479 m** high. Every 4 cm of travel, the check sweeps the full plan rectangles enclosing the three model meshes. It uses the narrow inner 0.81 m on each side of the centreline and includes the overhangs. The gap column uses the actual projected convex shells of adjacent bodies, excluding their interlocking couplers. All distances below are in game metres.

| Proving road | Poses | Peak hinge angle | Minimum body gap | Maximum lateral reach | Reach at entry / exit |
|---|---:|---:|---:|---:|---:|
| Deadwater Pass | 3,707 | 40.19° | 0.193 | 0.760 | 0.448 / 0.461 |
| Limekiln Cut · first grade | 2,974 | 49.02° | 0.164 | 0.790 | 0.449 / 0.460 |
| Limekiln Cut · second grade | 2,986 | 44.49° | 0.166 | 0.760 | 0.449 / 0.460 |
| Salt Exchange | 3,059 | 49.13° | 0.164 | 0.782 | 0.448 / 0.448 |
| Test bend · 180°, 2.60 m radius | 402 | 43.93° | 0.200 | 0.737 | — |

I would keep this size. The tightest swept rectangle leaves only **2 cm** inside that conservative line on the first quarry grade. The pin mismatch stayed below 0.000006 m. The test also checks that returning to a saved distance produces the identical pose and that no trailer jumps to another branch.

**Limit of this proof.** [The long siphon](../../EXPANSION.md) is the planned home of this machine. Its road and gates do not exist yet. Allow at least a 2.6 m centreline radius for a steady hairpin, a 1.62 m clear lane and 2.53 m overhead, then rerun the sweep on both actual approaches. This is a road envelope test, including the entry and depot lines. It does not certify individual scenery meshes, suspension, a detached load or traffic alongside the train.

## Repeat

Use the [stock bake](../../test/dry_road/bake.py) for the two strips. The clearance check reads the generated meshes directly.

```sh
godot --headless -s test/dry_road/drawbar_test.gd
mkdir -p /tmp/train
godot --headless -s test/dry_road/cast.gd -- /tmp/train train
blender -b --python test/dry_road/bake.py -- /tmp/train/train.raw
godot --windowed --resolution 1920x1080 -s test/dry_road/drawbar_frames.gd -- /tmp/train train
```
