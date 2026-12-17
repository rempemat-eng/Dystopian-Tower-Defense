# Full gallery · checking the crossing

**Gun nest.** On the fixed ring the shortest shot could cross the back of the next seat. A shallow staggered line now turns on a steel carriage. Each gunner sights from their own shoulder to the assigned cab or aircraft, with the muzzle and hands on the same moving gun. The second flash keeps the aim of the burst even if the next cab has entered range. The raised walk clears the parapet. One bearer moved clear of the stencil.

The first geometry check caught shots through the shelf and lamps. Moving the lamps outward cleared the loaders but brought a service rack into contact. Moving both back introduced three more intersections on one burst. The right lamp now sits lower. [The sightline test](../../../test/survey/gallery.gd) checks target identity, where the tracer starts, hand position and an actual triangle trace from the forward barrel through the target. It tests four traffic arrangements at all nine fittings. It covers 2,076 releases and 5,784 flash poses.

A second test replays the two four-second exercises at 20 Hz and traces 31 L3 and 22 R3 live firing poses. This caught a brush against a neighbour’s gun and a close shot through the rack. The carriage now changes heading by at most 8.16° per frame in those exercises. The separate swept motion check covered 1,784 poses, 99,086 fitting pairs and 1,219,632 operator pairs.

![2.35, 2.40 and 2.45 seconds](Compare/At240.png)

The actual clip shows two flashes at 2.35 s, recoil in the middle at 2.40 s and a follow-up at 2.45 s. The [controller samples](Flash.csv) put the two guns on targets 1 and 2. The 45.49° difference in bearing follows the road. Each row records a physical seat and the target at release. The [exporter](../../../test/survey/gallery_log.gd) follows the running scene at the film clock and traces the line through the meshes of the other crew members, their guns and the parapet.

A separate ready-pose test caught the carrying handle intersecting boots in three of the earlier poses. The walk now aligns before the first shot. Wave 9 also exposed seven contacts in crowded volleys. The controller checks the shoulders, grip and weapon, moves the walk slightly or assigns the shot to a clear seat. These changes leave shot timing, target and damage alone.

| Test | Samples | Result |
|---|---:|---|
| Ready poses, five Gun nest configurations | 160,352 operator pairs | 0 contacts |
| Wave 9, one L3 on the Pass, 20 Hz | 672 flash poses | 0 obstructions, 12.92° largest walk step |
| Same dispatch at 60 Hz | 2,046 flash poses | 0 obstructions, 8.28° largest walk step |

Run `godot --headless -s test/survey/gallery.gd -- --stress` for all 30,508 assertions including the two campaign runs. The game uses a fast approximation to choose a safe shot. The test checks the triangles from the rendered objects.

## Repeat the checks

Run these commands from an imported Godot 4.7.2 project. The CSV reports frames when the controller flags a muzzle flash. It is a simulation log. The visible flash in the movie can fall one frame either side of that clock. A follow-through can still point toward the last release as the crew acquires the next cab. The release ID follows the original shot.

```sh
godot --headless -s test/survey/gallery.gd -- --stress
godot --headless -s test/survey/gallery_log.gd -- /tmp/Flash.csv
bash test/survey/check.sh nest
bash test/survey/check.sh --all-stages nest
```

Sampling does not establish clearance for every intermediate instant, placement or target mix. The largest turntable step measures only the walk. Shoulders can still pivot sharply on a sudden change of target.
