# Hidden faces on fixed scenery

[Builder at 23a6675](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/23a6675/src/quarry_mesh.gd) · [Geometry and sightline checks](../../test/fixed_caps_test.gd)

Every camera and directional light looks down onto the site. On a closed upright pipe or post, any ray from above to the lower end already intersects the top or a side. The fixed scenery builder can leave that lower end out, even on a suspended pipe above open water. This proof works independently of ground level, bank shape, bridge height and zoom.

The two endpoints must have exactly the same horizontal coordinates. Leaning members, horizontal members, open shapes, separate lamps and moving assemblies retain their original geometry. A view or light below the horizon would require another review.

## Godot triangle counts

The control used the same checkout and seeds with the upright check disabled in a separate copy. These counts cover the affected opaque scenery batches. Low Tide Works includes its separate pier edge mesh. The counts exclude the remaining meshes and say nothing directly about frame rate.

| Stop | Closed ends | Upper end only on uprights | Removed |
|---|---:|---:|---:|
| Deadwater Pass | 282,505 | 281,181 | 1,324 |
| Limekiln Cut | 177,024 | 176,164 | 860 |
| Salt Exchange | 179,944 | 177,882 | 2,062 |
| Low Tide Works | 142,990 | 141,155 | 1,835 |
| Ropewalk | 97,509 | 95,154 | 2,355 |
| Rag mill | 66,466 | 65,054 | 1,412 |
| Dry Dock 12 | 94,665 | 90,765 | 3,900 |
| The thaw line | 124,627 | 122,432 | 2,195 |
| **Across eight stops** | **1,165,730** | **1,149,787** | **15,943** |

I compared the vertex, normal and colour arrays from both versions in triangle order. Every retained value matched. Every omitted triangle had all three vertices at the same elevation and faced down. The repeatable check below also samples all three camera tilts, a directional light, a vertical view and a grazing ray just above the horizon. It covers both endpoint orders, tapered pipe, a rectangular member and near-vertical counterexamples.

```sh
godot --headless -s test/fixed_caps_test.gd
```
