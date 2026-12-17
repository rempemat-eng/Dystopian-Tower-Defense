# The upper line · Play view

The working detail follows each route's problem. The roads, shortcuts and lines of sight keep their surveyed positions. The crew's step plate and the lane stay readable over the additions.

| Stop | What looked wrong at Play | Changes |
|---|---|---|
| 09 · The long siphon | The header was often outside the camera. The status announced a valve without saying where the effect would be. Sheds, the pump base and racks looked pasted onto the sand. | The counter locates the flood on the west bend. The opening tip explains the slowdown, with the closed-header Challenge using its own instruction. The pump bed, tank ring, tool stands and foundations darken the soil. Small rust fans sit under the pipe's actual timber saddles. |
| 10 · First draw | The eastern ward had a bare margin, the roof planes lacked depth and the barrows looked weightless. | Exhaust louvres sit on the garage and arches. Linked medical oxygen tanks, docked bottles, loading apron and drains serve the ward. Axle shadows move out with the barrows when a crew takes the ground. |
| 11 · Wind registry | Two rows of upright rocks read as a fence. The nearer tips hid the Stovepipe shield and part of Long sight. The probe decking appeared stranded. | Broken seams taper toward the crew sites. Low fractured pieces gather against their feet. A sleeper, sloping stringers and pinned boards lead from the salt bank to the sampling deck. The pier has its own placement refusal. |
| 12 · Chain ferry | The sheds lacked working kit and the cargo by the slips repeated. | Hanging rescue rings, varied barrel and pallet loads, part-wound reels and visible pawls distinguish the two sheds. Loading tracks and drains mark the ferry approaches. |

The new details share the fixed scenery or existing movable skids. No extra light or full-screen effect was added. The siphon bakes its contact tones into the existing floor colour. Wind registry keeps the same two sight footprints under the broken rock seams.

## Checks on the revised scenery

| Stop | Godot test in `test/season/` | Evidence |
|---|---|---|
| 09 | `siphon_motion.gd` | 15,367 raised sample cells. Minimum distance from fixed plant to crew centres was 1.379 m. All plant stayed at least 1.341 m from lane centres. The crank pin, piston, spray, valve and wash timer moved together. |
| 10 | `draw_visual_test.gd` | 7,727 checks passed on the clinic yard and street equipment. |
| 11 | `registry_motion.gd` | Fifteen movable skids kept 2.26 m from the nearest road centre and 1.48 m from surveyed starts. Rotor, shoulder closure, plough clearance and removal on placement passed. |
| 12 | `ferry_motion.gd` | 4,425 poses. The swept hull measured 0.9498 m against 0.958 m clearance. The shortest tow was 0.291 m. This is the tightest margin in the set. |

These are scene and motion checks. They do not measure graphics performance on a Mac.

[Play comparisons at the first dispatch](Opening.md)

## Travelling crew clearance

The chain touched the brake cheeks on Wrecking ball L3. The wider cheek spacing also frees the turning pulley from the R3 guy. The Quay runner ejected a case into its own receiver and the first shot started inside its end cap. The case now exits sideways and the shot starts just clear of the muzzle. A second pass found the old firing line grazed a rear support at 140° on Issue and crossed the brake hand at 150° on the two-person punt. The gunner now stands forward on Issue and atop a braced firing step on the punt.

The two crews completed **2,941 live poses** across all 18 fittings, including transit to the other slip. The triangle check found zero piercings in 73,284 fitting pairs and 591,574 operator pairs. It permits fixed anchoring welds and contact between each lever and its own hand. The flash cone is light. Actual pellets, moving tackle and spent cases are included. The separate ten-configuration sweep every 10° passed 97,560 operator pairs. These samples check the exercised shots and clearances, not every imaginable line through a crowd.

```
bash test/survey/check.sh --all-stages ball ferry_hand
bash test/survey/check.sh --azimuth ball ferry_hand
```
