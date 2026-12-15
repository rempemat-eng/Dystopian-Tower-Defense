# Hidden faces on fixed scenery

[Builder at 23a6675](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/23a6675/src/quarry_mesh.gd) · [Geometry and sightline checks](../../test/fixed_caps_test.gd)

Every camera and directional light looks down onto the site. On a closed upright pipe or post, any ray from above to the lower end already intersects the top or a side. The fixed scenery builder can leave that lower end out, even on a suspended pipe above open water. This proof works independently of ground level, bank shape, bridge height and zoom.

The two endpoints must have exactly the same horizontal coordinates. Leaning members, horizontal members, open shapes, separate lamps and moving assemblies retain their original geometry. A view or light below the horizon would require another review.

## Godot triangle counts

The counts reflect the repaired scenery batches at [19b8abd](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/19b8abd). The subsequent ladder repair is in a separate assembly. The control used the same checkout and seeds with the upright check disabled in a separate copy. These counts cover the affected opaque scenery batches. Low Tide Works includes its separate pier edge mesh. The counts exclude the remaining meshes and say nothing directly about frame rate.

| Stop | Closed ends | Upper end only on uprights | Removed |
|---|---:|---:|---:|
| Deadwater Pass | 282,289 | 280,883 | 1,406 |
| Limekiln Cut | 176,883 | 176,029 | 854 |
| Salt Exchange | 180,040 | 177,978 | 2,062 |
| Low Tide Works | 143,713 | 141,738 | 1,975 |
| Ropewalk | 95,422 | 93,061 | 2,361 |
| Rag mill | 66,266 | 64,858 | 1,408 |
| Dry Dock 12 | 93,192 | 89,300 | 3,892 |
| The thaw line | 123,753 | 121,582 | 2,171 |
| **Across eight stops** | **1,161,558** | **1,145,429** | **16,129** |

I compared the vertex, normal and colour arrays from both versions in triangle order. Every retained value matched. Every omitted triangle had all three vertices at the same elevation and faced down. The repeatable check below also samples all three camera tilts, a directional light, a vertical view and a grazing ray just above the horizon. It covers both endpoint orders, tapered pipe, a rectangular member and near-vertical counterexamples.

```sh
godot --headless -s test/fixed_caps_test.gd
```

## Render comparison

I reran the [four campaign views](overlap/Current/) with the lower ends restored in a control build. The comparison used the 165% and 300% views of the four stops, with the same lighting, camera and geometry. Both builds include the final Pass ladder. Godot 4.7.2 rendered each frame at 1920 × 1080 on Medium with software OpenGL.

Five PNGs were byte-identical. Across the eight image pairs, five of 16,588,800 pixels changed. The Pass at 165% differed by one channel step in one pixel. At 300% the Pass had three differing pixels and the Works had one, with maximum channel deltas of 12 and 17 out of 255. Those isolated samples are visible surface shading differences. I found no missing silhouettes or open ends. This is a pixel comparison of the campaign captures only. The geometry check above covers all eight stops.
