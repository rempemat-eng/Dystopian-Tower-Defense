# Dustline · 1.3 STUDY

**Play now opens at 165%.** Look at the two Runners under the crossing on the Pass. At 1080p you can see the lean of the riders, a bright rim at each end, the raised deck of the Ratchet and the sandbags around the Stovepipe. Press **Home** or **0** to fit the board. Click the percentage to switch between Fit and Play.

The closer view costs peripheral vision. On the Works in particular, the two outer approaches no longer fit at once. Use the edge calls, drag with the middle button or scroll with two fingers. Practice runs temporarily show the whole road. Each stop has its own starting centre. Roads, build rules, prices, ranges, vehicle spacing, waves, challenges and saves are unchanged.

The [art bible](review/v1.3/Art-Bible.pdf) and [release checklist](review/v1.3/README.md) now require two separate judgments. Can you read the rig and the load in traffic? Do their materials, edges and markings still hold up beside the scenery at 300%?

This untagged build retains the six existing towers for comparison. Tower design has reopened. The [roster concept](review/v1.3/roster/README.md) is separate from the game.

## The same late waves at Fit

These pairs use identical Standard orders, simulation tick, 100% camera, 100% UI and High preset at **1920 × 1080**. The left images match [1.2.1](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.2.1-rc1/REVIEW.md) byte for byte. The right images come from exported 1.3 game data rendered in Godot on Linux. All 124 records match on class, ID, projected position, tower level and burrow state.

### Deadwater Pass

**Breaker yard · wave 8 · Tow.** The late sun picks out the valve house, cable spans and steel above the crossing. The water main reads best here. The open ground keeps the east return leg clear. The tiny cable, health ticks and diagonal box paint still compete where the roads meet.

| 1.2.1 | 1.3 |
|---|---|
| ![Old Deadwater Pass](review/Pass121.png) | ![Deadwater Pass at fit](review/v1.3/live/Pass.png) |

### Limekiln Cut

**Night freight · wave 9 · Lift.** Blue slate, powdered shoulders, repair sheds and warm kiln mouths frame the scale. The roofs on the queue stand out better than the little bikes on the dark straight. The abandoned ledge beside the settling tank now has loose stone, a dark seam and a broken crest. At Fit the brightest faces still read as broad wedges.

| 1.2.1 | 1.3 |
|---|---|
| ![Old Limekiln Cut](review/Cut121.png) | ![Limekiln Cut at fit](review/v1.3/live/Cut.png) |

### Salt Exchange

**No free track · wave 10 · Points.** Straight rails and squared-off brine pans belong to the works. The salt has grown back over their lips unevenly. The numbered timber docks replace round pads and preserve their build sites. The east loop is the busiest part of this release. Bright roofs help distinguish the occupied docks, but overlapping wings and trucks can still hide a cab.

| 1.2.1 | 1.3 |
|---|---|
| ![Old Salt Exchange](review/Exchange121.png) | ![Salt Exchange at fit](review/v1.3/live/Exchange.png) |

### Low Tide Works

**Green water · wave 9 · Lock.** Wet iron, green water and overcast light make the change from dry country clear. Look for the short pipe connections and the broken edge beside the tidal wall. The road over the intake stays readable, as the queue passes beneath it. The two rigs near the west bend can pass for pump equipment at a glance.

| 1.2.1 | 1.3 |
|---|---|
| ![Old Low Tide Works](review/Works121.png) | ![Low Tide Works at fit](review/v1.3/live/Works.png) |

## The new opening distance

Left is [the 1.3 draft](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/966540a/review/v1.3/live) at the former starting distance. Right is the new default on the same tick, with the same orders and graphics settings. This is a fresh camera projection. A metre of road occupies 65% more screen width. The existing 12% tower and 7% vehicle height allowances now last through Play and taper away by 250%. The Runner alone also gains 32% in all three dimensions. Both wheels, rolling circumference and rider scale together inside its existing lane allowance.

### Deadwater Pass · tick 3,780

Follow the outgoing pair of bikes. The rig on the east side of the junction has its own deck, ladder and repair number. The pumpjack and paired tanks share the same weathered steel as the crew truck.

| Draft · 100% | Study · 165% |
|---|---|
| ![Draft Deadwater Pass](review/v1.3/live/BeforePass.png) | ![Play Deadwater Pass](review/v1.3/live/Pass-Play.png) |

### Limekiln Cut · tick 2,715

The tower to the left of the weighbridge has a different silhouette from the loaded hopper. Follow the riders along the soft shoulder. The dark wheel at the back of a bike is the first detail to go.

| Draft · 100% | Study · 165% |
|---|---|
| ![Draft Limekiln Cut](review/v1.3/live/BeforeCut.png) | ![Play Limekiln Cut](review/v1.3/live/Cut-Play.png) |

### Salt Exchange · tick 4,470

Check the near side of the rail line. The empty numbered timbers and the feet of the occupied rigs separate at this distance. Several Glider wings still cross the roofs of the upper queue.

| Draft · 100% | Study · 165% |
|---|---|
| ![Draft Salt Exchange](review/v1.3/live/BeforeExchange.png) | ![Play Salt Exchange](review/v1.3/live/Exchange-Play.png) |

### Low Tide Works · tick 3,615

Compare the searchlight beside the overpass with the standpipes on the tanks. P04 has vents, glazing and worn roof sheets. The biggest cost of this framing is the west bend, where the alert shares space with the first two rigs.

| Draft · 100% | Study · 165% |
|---|---|
| ![Draft Low Tide Works](review/v1.3/live/BeforeWorks.png) | ![Play Low Tide Works](review/v1.3/live/Works-Play.png) |

## Sharpness at two distances

Each of the next four sheets has four rows. Compare High with Low at the default **165%**, then repeat at **300%**. The left sample is **100% of the captured pixels**. The right is **200%** by exact pixel duplication. Open a sheet at actual size. All 32 rectangles were checked against the originals, including every copy of every source pixel.

| Stop | What survives | What still falls away |
|---|---|---|
| Pass | Brass line, tanker straps and the raised work deck | The winch line can vanish where it crosses the teal pipe or traffic. Rivets resolve as flecks. |
| Cut | Hazard kerb, helmet, long bed and cab | Spokes and rear luggage merge in shade. At Low, chalk has less relief against the bodies. |
| Exchange | Distinct loads, pad numbers and cool shadow under the gantry | Fine wire and the edges of salt and pale paint compete in full glare. Wings can hide a roof. |
| Works | Bridge lip, chassis, tank bands and the pipe returns | The dark wheel against wet asphalt and tiny white fleet numbers are the weak points. |

![Deadwater Pass at 165 and 300 percent, High and Low, original and double pixels](review/v1.3/live/SharpPass.png)

![Limekiln Cut at 165 and 300 percent, High and Low, original and double pixels](review/v1.3/live/SharpCut.png)

![Salt Exchange at 165 and 300 percent, High and Low, original and double pixels](review/v1.3/live/SharpExchange.png)

![Low Tide Works at 165 and 300 percent, High and Low, original and double pixels](review/v1.3/live/SharpWorks.png)

### At the old distance

These four crops hold Fit constant across releases. Every source pixel occupies one image pixel.

![Four matched late waves at native pixels](review/v1.3/live/Crops.png)

### Ground and structures

A missing stone, a slumped lip and a band of damp silt interrupt the reservoir bank. In the yard, separate wheel passes cross, deepen, run out and resume. The cables sag by span. Verges, chipped road edges, patches, vegetation, fencing and pipe repairs vary along their runs. Randomness is seeded so a pause or reload leaves the work site alone. The shoreline is art. The original reservoir boundary still controls placement.

On the Pass, a dark raised rectangle was part of the old depot mesh. I removed the slab and replaced it with individual piers, stairs, a catwalk and a roof over the handover point. The wind pumps have pitched sails and the pumpjack has a moving bridle. The two furnaces and the filter beds have separate traces of soot, runoff and repair.

The Cut has a conveyor, hopper, kiln doors, transfer shed and rail carts. At the Exchange the old silhouettes gave way to a glazed cab, lifting tackle, revised wagons, overhead tanks, sluices and repair stacks. On the Works the pump halls, filter tanks, intake, gate frames and grated walkways carry waterworks numbers. The four boundaries use eroded sandstone, chalk benches, fractured salt and tide-stained stone respectively. The larger strata and repeated shed fittings are still visibly built from related shapes.

![Bank, delivery tracks and the main at 300% zoom, native pixels](review/v1.3/live/Ground.png)

### Indicator choice

The [Deadwater study](review/v1.3/README.md) compares three treatments on **one staged frame**. A leaves space above the cab for the target chevron, and its ground paint disappears behind the legs of the selected structure. The pressure dial (B) repeats the circular pedestal motif. The depth staff (C) is hard to assign to the right vehicle in a tight line. I chose **A, survey corners**.

![Three alternatives on the same Deadwater scene](review/v1.3/Indicators.png)

In the live build the corners sit on the ground. Short dashes track projected range. The priority stencil attaches to a side of the rig with room for it. **1ST, LAST, MAX and MIN** stand for first, last, strongest and weakest. A specialist can show its current job. The Axle counter shows its count. A small chevron marks the selected tower’s target.

Five ticks appear on damage, inspection or targeting. Final threats get ten ticks. In a crowd, the target and hovered vehicle get space first. Routine readings can disappear when no local space is available. The brass delay mark and salvage nut have separate jobs. Colour-blind mode uses heavier strokes and shape cues. Edge calls keep their click targets.

![Selection in the release at fit and at 300%, native pixels](review/v1.3/live/Survey.png)

### Towers

All six rows show the stock rig, then levels two and three down each branch. The Ratchet uses an open watch deck, Spark gap a transformer skid, Stovepipe a sandbagged work area, Tow hook a recovery chassis, Burning glass a braced mast and Axle counter a trackside signal. Railings, supports, ladders, machinery and repair plates carry the changes. The upgrade differences on Spark gap are the first to disappear at fit.

![All thirty tower models, both branches and every capstone](review/v1.3/live/Towers.png)

### Traffic and final threats

The Runner has a rider and daylight around the wheels. The pickup bed, water tank and recovery rig each carry their weight differently. The four large machines at the bottom serve a pipeline, quarry, rail yard and harbour. The Rail jack and Gate tug still have quite square chassis. The Bowser’s worn band stretches slightly where the tank curves.

These two gallery sheets use the live meshes under a common studio light. Each row has its own magnification. Judge size against the road in the four pairs above. The [original close study](review/v1.3/Emplacements.png) used staged Cycles renders. The playable rigs use real-time geometry, surface grain and contact shading. Fine wire mesh and shallow dents lose definition in motion. No commercial model packs were used.

![Nine regular and local vehicles and all four bosses](review/v1.3/live/Vehicles.png)

### Compare the moving models with the sheet

Here are five classes in two real queues each, beside the same model at gallery size. The Bowser’s pale band and the Buggy’s blue bed survive the traffic. The Runner reads best side-on, where light passes between the two tyres. At an angle the rear wheel can merge with its shadow. These stills establish scale and contrast. They cannot establish how quickly a new player will recognise a moving convoy.

![Five vehicle classes in two play views each and in detail](review/v1.3/live/PlayScale.png)

## Screen and effects audit

The split drop, painted water band, works numbers and Barlow Condensed survive the change. The steel HUD, controls and menu layout stay in place. The title convoy and field guide use the new machines. The route retains four bands of distinct light and the ending keeps its warm sky. The guide example uses a temporary partially discovered profile.

| Title | Route | Field guide |
|---|---|---|
| ![Depot convoy](review/v1.3/live/Title.png) | ![Four lights along the main](review/v1.3/live/Route.png) | ![Bowser entry](review/v1.3/live/Guide.png) |

### Seven screens at 3840 × 2160

The guide draws individual 3D portraits at their displayed pixel sizes. The title uses a native multisampled viewport. The route and ending use drawn geometry. Barlow text and the indicators draw in the display canvas. The seven samples below preserve 6,535,840 original pixels. The ending and result follow a Standard victory on the Works. The radio scene deliberately keeps its warmer light. The small distant architecture in the route vignettes is still more graphic than the playable sites.

![Title, guide, route, ending, victory, settings and live HUD at 4K](review/v1.3/live/Interface.png)

| Art bible check | Judgment at play scale |
|---|---|
| Flat primitives and repeated ground | The broken asphalt and mixed wear help. Some large breaks in the limestone and salt crust still show planar edges at 300%. |
| Identical pedestal towers | The scaffolds and recovery chassis read differently. The repeated geometry at Salt is a gameplay constraint. |
| Candy paint and unrelated asset packs | The same surface treatment runs across sites and machines. The kiln lights and hazard paint are still the loudest warm marks. |
| Glossy controls and oversized labels | The steel controls stayed flat. The white collars, target brackets and boxed priority are gone. The time-critical tide warning remains prominent. |
| Stock effects and thick outlines | Sparks, smoke, cables and short contact flashes follow the models. There is no uniform silhouette stroke. The Spillway still has a visible boundary so its area can be judged. |
| Scatter and visual hierarchy | Pipework and tools cluster around service sites. The road is easier to trace than the towers are to count. Deadwater tells the waterworks story most clearly. |

## Presets and performance

I dropped the world pixel dither. It made the fine lines in roofs and wire look like moving grit. Every preset uses one world pixel per display pixel inside the 16:9 play area. Camera zoom changes the orthographic projection. Colour and depth caches are valid only at their exact native pose and resolution. A pan, a zoom or a resize invalidates them. There is no softened reconstruction pass. Low and Medium use 2× geometry multisampling. High uses 4×. The grade samples the native image once.

The original 512-square wear texture is now 2048 square with a full mip chain. Oblique grain uses anisotropic filtering and a −0.125 mip bias on static scenery. Moving parts use neutral bias to reduce crawl. Wires, tyre spokes, mesh and tiny stencils still cover fractional pixels at some angles. Dust, rain and shade can reduce their contrast. Zooming into a captured PNG cannot recover that detail. Zooming the in-game camera redraws the geometry.

Low reads one surface texture and keeps local contact shadows. Medium crosses two scales of wear. High also perturbs surface normals and casts directional shadows. The existing automatic step-down remains available.

![Low, Medium and High at every stop, native pixels](review/v1.3/live/Presets.png)

**Mean milliseconds per frame, 1.2.1 → 1.3.** Lower is faster. [Detailed measurements](review/v1.3/live/Frames.csv) include the median, 95th percentile, worst frame, draw calls and primitive counts. The [frame log](review/v1.3/live/FrameLog.csv) contains all 2,880 intervals.

| Stop | High | Medium | Low |
|---|---:|---:|---:|
| Deadwater Pass | 126.89 → 294.05 | 35.51 → 63.55 | 32.50 → 58.92 |
| Limekiln Cut | 139.15 → 245.80 | 38.58 → 75.51 | 38.68 → 71.72 |
| Salt Exchange | 144.26 → 328.30 | 34.89 → 73.42 | 33.98 → 69.88 |
| Low Tide Works | 105.42 → 300.82 | 36.54 → 83.08 | 37.59 → 78.13 |

**Software rendering got slower at every stop.** The four-map mean rose from 129 to 292 ms on High, from 36 to 74 ms on Medium and from 36 to 70 ms on Low. For example, the Pass at High went from about 254,000 to 468,000 submitted primitives per frame even as the median draw count declined. The added geometry and multisampling carry a real cost here. Low keeps full pixel density and the same geometry coverage as Medium, so the saving between those two is small. None of these software-rendered results reach 60 fps. An actual Mac test remains the most important performance check.

The comparison uses each release’s starting camera, **100% in 1.2.1 and 165% in 1.3**. It measures the experience at launch. Camera coverage, multisampling, materials and geometry all changed together. Both game packs ran alone with Godot 4.7.2 Compatibility, Linux X11 and Mesa 25.0.7 llvmpipe at 1280 × 720. The CPU does the rendering. Adaptive quality was off. The profiler sampled 120 intervals around the peak of each wave above, advancing three 60 Hz simulation ticks per frame. All 1,440 pairs match on tick and live traffic. The original Deadwater High run overlapped another job, so its isolated repeat supplies the baseline. These are crowded steady-state frames. They exclude loading and initial shader setup. Small differences in a single run can be noise.

## Verification and Mac build

[All 14,471 assertions passed](review/v1.3/live/Checks.csv). The 68 standard suites, startup and 2× checkpoint comparisons ran after the new view and models went in. The final quarry change passed the 62 geometry checks and another comparison of live and cached terrain. The preset text check reran with the final HUD. An earlier pass in this round ran all four challenges and 120 active and passive campaigns. Those results cover the same simulation. The only additions to the four route definitions are camera centres.

Two lessons exposed a camera assumption. The fan test reused its old screen coordinate after the drill fitted the whole map. It now aims at the reprojected fan. I moved the reset into the practice-board setup itself so that even a direct entry into the pump rehearsal frames the bank. Both drills now pass, including the larger HUD.

The graphical runs passed 510 native rendering checks and 98 cache checks in addition to the headless totals. The latter use a tolerance at depth edges. At worst, 61 of 102,480 sampled pixels on the Works at High differed by over 10% between the first and settled frames. Thin railings stay in the live pass to reduce these mismatches. These checks cover geometry and image consistency. There was no independent player recognition test.

The six tower families share the previous 38,202-triangle catalogue allowance. Individual limits moved between models. I raised triangle limits for the Runner, Bowser and Picker to retain the rider, axles and recovery frame. These three each keep one draw surface. The tests check for collapsed triangles on the tower meshes.

The Mac bundle contains arm64 and x86_64 executables. Both passed ad hoc signature checks, along with the Retina flag, game pack and licences. The final pack completed a 90-frame headless startup. The source captures came from successive exports. I recaptured the Cut after changing its chalk ledge, then checked live terrain against the cache and measured all 12 combinations. The final export corrects the sampling descriptions on the Settings panel. I captured that panel again at 4K. The closed panel does no drawing in the benchmark. **No Mac hardware was available.** Gatekeeper, Retina frame pacing and trackpad feel still need the [five-minute Mac check](README.md). The ZIP is ad hoc signed and has no Apple notarization.

ZIP SHA-256 `a5424ba359142de7217750fadd293cb7d01209376f7c5491d05118f5d165ace2`
