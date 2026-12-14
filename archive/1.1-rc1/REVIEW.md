# Dustline · 1.1 RC1

**Four larger roads, one water main.** All 24 active Standard runs cleared their stop. All 16 passive defences failed by wave eight. The biggest remaining design weakness is how well a Stovepipe and Sky dish defence carries over from the Pass to the Cut.

The universal Mac app has passed packaging checks. **No Mac hardware has been tested.** The performance numbers below come from Linux software rendering. [Controls and five-minute Mac test](README.md) · [Run ledger](review/Runs.csv) · [Wave ledger](review/Waves.csv) · [Drought controls](review/Controls.csv) · [Checkpoint races](review/Speed.csv) · [Frame samples](review/Frames.csv)

## Four road plans

The sketches show the proposed topology with final landmark positions. White dots mark entrances, D marks the depot and gold marks conflicts. Follow the arrows. Each adjacent image is the actual entire board at fit, followed by a late-wave capture. Open the images at full size to inspect them.

| Stop | RC1 → 1.1 road length | Ratio | RC1 → 1.1 legal building space | Ratio |
|---|---|---|---|---|
| Deadwater Pass | 85.3 → 137.1 m | 1.61× | 192.8 → 370.4 m² | 1.92× |
| Limekiln Cut, high / rail | 71.1 → 118.2 m / 73.0 → 119.8 m | 1.66× / 1.64× | 157.6 → 299.7 m² | 1.90× |
| Salt Exchange | 58.4 → 95.2 m | 1.63× | 7 → 11 numbered pads | 1.57× |
| Low Tide Works | 87.1 → 144.0 m | 1.65× | 156.2 → 258.9 m² | 1.66× |

Road lengths follow the simulation spline, including run-in. The Cut counts the common exit once per route. Free building area counts points accepted by the map on a 0.25 m grid before tower spacing. At Salt the limiting resource is a legal pad. The checks also test the visible road, grates, sample sites and a coarser 0.5 m area survey.

### 01 · Deadwater Pass

| Figure eight | Crossing and reservoir |
|---|---|
| ![Pass plan](review/Plan0.png) | ![Pass at fit](review/Pass-Plan.png) |

The familiar double pass becomes a level crossing between the pump yard and a reservoir circuit. A Bowser wreck in the box can slow the same convoy twice. Both approaches can claim or crush it, so a heavy coming back from the reservoir can spoil a profitable hold.

The crossing lies 45.2 m and 109.6 m along the road. A patch extending 1.06 m on either arm addresses the same load. Stop lines 2.25 m out give the occupied arm priority until the trailer clears. A vehicle keeps its delay budget around the entire circuit. Gliders cut back across the western bank. The early Stovepipe lesson points to the crossing, and towers on the rim have clear views of the shoulder and the marked Auger runs.

![Breaker Yard, 32 vehicles in the peak train](review/Pass.png)

### 02 · Limekiln Cut

| Two entries and a Y merge | Scale and switchbacks |
|---|---|
| ![Quarry plan](review/Plan1.png) | ![Quarry at fit](review/Cut-Plan.png) |

Two opposing approaches feed a single scale above long return benches. This combines a converging entrance with switchbacks. Buy at the throat to catch a shunt, or trade early shots for several passes through one tower’s range lower down.

The fan can clear a grade, protect the merge or cover a return lane. A fixed return bearing left ten clouds across two Kiln rake bursts in the test. Rotating before the last wave with the same earlier orders left two. The grade arrows now point inward from the correct edges. High flights cross the western rim, away from much of the return fire.

![Night freight at the weighbridge and lower benches](review/Cut.png)

### 03 · Salt Exchange

| Rail ladder | Three gate lines and eleven pads |
|---|---|
| ![Exchange plan](review/Plan2.png) | ![Exchange at fit](review/Exchange-Plan.png) |

Three causeways cross the freight line in opposite directions. The timed railway brings a moving bottleneck to a fixed-pad defence. Holding a wreck can extend a queue beyond a red light, while lifting it with the crane keeps it out of a Flatbed’s reach.

The south gate closes first, four seconds into the schedule. The next two follow at 1.75 s intervals. Each normally holds for five seconds on a 19 s cycle. A committed vehicle or trailer can delay the train. If the queue locks across two crossings for five seconds, the locomotive backs out. Ground traffic and shoulder riders obey the gates. Gliders fly over. The Axle counter lesson now uses pad 09.

![No free track at the freight line](review/Exchange.png)

### 04 · Low Tide Works

| Outer loop and rising return | Intake and dry flyover |
|---|---|
| ![Works plan](review/Plan3.png) | ![Works at fit](review/Works-Plan.png) |

A perimeter spiral wraps the storm gates and intake, then climbs over flooded bank 2. Like a grade-separated crossing, the flyover gives one tower two firing opportunities. A pump on the lower lane decides whether a Tender can bypass the queue.

The deck reaches 2.48 m. Towers can cover both levels. Wreck crossings, shunts and tows follow road distance and cannot jump between them. Water reaches the lower road and the foot of the ramps. It cannot wet the upper deck. The first placement drill here covers the approach to the crossing. The pump halls, settling basins, intake screens and penstocks mark the turns.

![Green water on the tidal spiral](review/Works.png)

## Sharpness at 100 percent

The main defect was measurable. On a 2560 × 1440 display, the previous root canvas and High world were 1280 × 720. Lower presets also reduced the 3D buffer. Stretching that image softened lettering and broke fine edges. The ink shader displaced samples over time. Neither bloom nor depth of field was active.

The window now draws text and the HUD directly at display resolution. Every preset allocates the 3D viewport to the physical 16:9 content rectangle. The title view follows it. Pixel artwork uses nearest sampling. The shader reads texel centres, snaps paint grain to whole physical pixels and adds ink only to the dark side of an edge. Stronger contrast, less opaque coastal rain and lighter airborne chalk leave the road visible. There is no world-scale blur pass.

**Left is 1.0 RC1. Right is 1.1 rendering.** These are unscaled pixel samples taken before moving any roads. Both sides use the same original map, display, High preset, camera, tower placement and 4.25 s simulation time. Each world half is 540 × 360 pixels. Each HUD half is 500 × 145. Open the source PNG at actual size if your viewer scales it to fit.

![HUD typography, before and after](review/Crisp-HUD.png)

**Deadwater Pass**

![Pass, before and after](review/Crisp-0.png)

**Limekiln Cut**

![Cut, before and after](review/Crisp-1.png)

**Salt Exchange**

![Exchange, before and after](review/Crisp-2.png)

**Low Tide Works**

![Works, before and after](review/Crisp-3.png)

## One moment at three distances

The camera moves the orthographic view. The HUD stays put. Use pinch or the wheel over the road to zoom towards the pointer. Two-finger scroll, middle drag and arrows pan. Use + or − to zoom from the keyboard. The centre of the zoom control, Home, 0 or a double middle click returns to fit.

At the edges, select a callout to bring a leader, Glider, boss, imminent leak or disputed load into view. Similar calls in the same direction share a count. A DEPOT alert warns about an approaching leak. LEAK confirms that water has already been lost. Clicking a callout moves the camera without spending or collecting.

| Fit · 100% | 175% | 300% |
|---|---|---|
| ![Pass at fit](review/Pass.png) | ![Pass at 175%](review/Pass-175.png) | ![Pass at 300%](review/Pass-300.png) |
| ![Works at fit](review/Works.png) | ![Works at 175%](review/Works-175.png) | ![Works at 300%](review/Works-300.png) |

## Balance and goals

Every stop has ten named trains. The larger routes required new deployment times, approach spacing, air routes, grates, buried sections and build orders. Standard active clears lasted **12:56–14:59** of simulation. Standard median spare scrap was **88**. Recovery supplied **43.5%** of earned Standard income across active wins, excluding the starting grant and sales.

| Stop | Water star | Local star | Challenge after clearing | Standard three-star builds |
|---|---|---|---|---|
| Pass | 10 | Save 33 wrecks, including automatic recovery | Collect 24 by hand, no crew or reels | Tow, Air, Plate |
| Cut | 11 | No leaks in waves 9 and 10 | Fan fixed towards the return | Lift, Pier, High |
| Exchange | 12 | At most two Flatbed rebuilds | Pad 02 closed beside the north gate | Press |
| Works | 13 | No Tender reaches the depot | Sump pump isolated | Lock, Cable, Sluice |

A regular clear always earns the first star. The two optional goals are independent. The Cut’s old final-wave-only goal passed every Standard line, while a perfect rebuild record at Salt passed none. The manual challenge used to fail on Relief with water left. Its smaller quota keeps attention on threatened wrecks. The no-pump challenge retains the Spillway.

### Results by mode

Six active orders and four passive orders were replayed per cell. The passive orders still buy between waves. They issue no combat commands. On Relief the free crew can still collect. Active orders use normal prices, targeting, repairs, equipment and timed pickups. The same orders run in each mode. Water is the mean after purchases among active clears. Both scrap columns also cover active clears only.

| Stop | Mode | Active /6 | Passive /4 | Water | Median scrap | Max scrap |
|---|---|---|---|---|---|---|
| Deadwater Pass | Relief | 6 | 2 | 17 | 83.5 | 161 |
| Deadwater Pass | Standard | 6 | 0 | 11 | 94.5 | 109 |
| Deadwater Pass | Drought | 4 | 0 | 7.5 | 74.5 | 118 |
| Limekiln Cut | Relief | 6 | 3 | 14.7 | 89.5 | 101 |
| Limekiln Cut | Standard | 6 | 0 | 12.3 | 91.0 | 129 |
| Limekiln Cut | Drought | 5 | 0 | 9.6 | 56 | 127 |
| Salt Exchange | Relief | 6 | 2 | 16.8 | 75.0 | 121 |
| Salt Exchange | Standard | 6 | 0 | 11.7 | 51.0 | 102 |
| Salt Exchange | Drought | 4 | 0 | 8.8 | 46.5 | 96 |
| Low Tide Works | Relief | 6 | 4 | 14.8 | 98.0 | 174 |
| Low Tide Works | Standard | 6 | 0 | 12.5 | 87.5 | 162 |
| Low Tide Works | Drought | 5 | 0 | 9.4 | 128 | 171 |

The full matrix contains 120 runs and 1,104 wave results. The Works rows combine two batches. Only Lock and Lee changed, so those two orders were rerun in every mode and checked with the other eight. All 16 passive Standard runs ended by wave eight. Drought produced 18 active wins out of 24. In the paired controls, all 24 runs without the Spillway and all 24 without salvage lost.

## Performance on the larger boards

The exported pack ran on Linux, AMD EPYC 9V74, Mesa 25.0.7 llvmpipe, LLVM 19.1.7, OpenGL Compatibility at 1280 × 720. This is CPU rendering. The Mac app is built for the same renderer. No GPU or Retina performance is inferred from these numbers.

The existing profiler now accepts `--matched --tiers`. It scans all ten waves for each selected Standard defence, then replays the densest interval. Peak is the maximum number of simultaneous vehicles. Each row uses 120 live F3 intervals per preset, three simulation ticks per presentation with automatic switching off. Traffic counts and ticks match across presets. Each cell gives **mean / 95th percentile in milliseconds**. [Raw frame data](review/Frames.csv)

| Stop | Build | Wave | Peak | High | Medium | Low |
|---|---|---|---|---|---|---|
| Deadwater Pass | Tow | 8 | 32 | 123.5 / 140.5 | 46.9 / 57.4 | 43.2 / 50.1 |
| Limekiln Cut | Lift | 9 | 25 | 129.1 / 145.3 | 42.5 / 54.3 | 41.5 / 50.6 |
| Salt Exchange | Points | 10 | 22 | 133.8 / 152.7 | 40.8 / 50.2 | 37.4 / 43.3 |
| Low Tide Works | Lock | 9 | 24 | 112.0 / 136.3 | 39.8 / 44.9 | 43.0 / 57.5 |

Mean draw calls / thousands of primitives

| Stop | High | Medium | Low |
|---|---|---|---|
| Deadwater Pass | 449 / 263.8k | 354 / 83.4k | 352 / 82.8k |
| Limekiln Cut | 422 / 271.9k | 341 / 53.8k | 340 / 53.2k |
| Salt Exchange | 408 / 268.8k | 339 / 49.4k | 339 / 48.6k |
| Low Tide Works | 437 / 250.5k | 362 / 53.6k | 360 / 53.0k |

Low averaged 37.4–43.2 ms here. At the Works it ran slower than Medium on this pass. Neither met a 20 ms frame budget on this software renderer. The shadow-call counter returned zero even with shadows visibly enabled on High. It is retained in the raw file and excluded from the comparison above.

High keeps live directional shadows. Medium uses the ink pass and a cached opaque stage at fit. Low also reduces effects and drops the extra ink samples. Zooming restores live geometry where the cached camera no longer applies. The live automatic test stepped down twice at 2× play speed without reducing resolution or resetting the run. These timings cover fit. Sustained zoomed performance and high-density Mac displays remain unmeasured.

| Pass on Low | Cut on Low |
|---|---|
| ![Pass Low](review/Pass-Low.png) | ![Cut Low](review/Cut-Low.png) |

| Exchange on Low | Works on Low |
|---|---|
| ![Exchange Low](review/Exchange-Low.png) | ![Works Low](review/Works-Low.png) |

## Verification and remaining risk

All **12,458 checks in 61 headless suites** passed, followed by a clean startup. The same suites listed in the project runner were distributed over four processes. The graphical terrain comparison passed 80 checks, and the automatic preset test passed 12. Long challenge, balance, Drought and speed comparisons are additional runs. [Suite counts](review/Checks.csv) · [Test runner](../../test/check.sh)

- **Camera and input.** A second wheel tick could aim at stale ground. A missed middle-button release could trap the pointer. Grabbing the view could inherit an earlier glide. The input handler now uses the visible pose, cancels momentum and recovers on motion or focus loss. Tests cover pinch, two-finger scroll, mouse and keyboard, dragging a card through a zoom and recoil, switching presets under pause and fitting the camera for a drill.
- **Salvage.** A hit radius could reach past the screen or under a control. A badge could survive a restart. A pair of wrecks on different decks could select the wrong load. Hidden centres are excluded, new sessions clear calls and the closest visible badge wins. Exact ties use paint order. Height follows the cab, shadow, load, cable, shot and click point.
- **Traffic.** The crossing tests cover the same vehicle passing twice, one strip credit, both queues, tows, crushes, shared water and the delay ceiling. The Cut checks both grades, merge spacing, dust, shunts and towing around the benches. The Exchange checks red lights, committed trailers, retreat, rebuilds and timetable reset on replay. The Works checks shielding between levels, flood timing, merging Tenders, pump and Spillway. Old pump signs that covered the new lane and a rail arrow pointing out of the quarry were repositioned.
- **Saves.** Profile format 5 preserves valid records, stars, challenge wins, discoveries, settings and the ending. Workshop access still follows stars. Earlier placement checkpoints are cleared with a title message, and the changed lessons reopen. Corrupt data, malformed counters, wrong pads and attempts to bypass challenge restrictions are tested. Continue restores the last build phase.
- **Hostile play.** The run was interrupted during hooks, tows, tide changes, a boss warning and lessons. Rapid builds, selling, pause, scale and profile changes were exercised. The four challenge orders ran in all three modes at 2× with a disk reload between waves. Each of 120 wave-end states matched a separate uninterrupted 1× simulation. Eleven challenges cleared. Ballast lost at Salt on Drought at both speeds. [Speed traces](review/Speed.csv) record balances before between-wave salvage. The regular matrix records them after the pilot collects.
- **Distribution.** Godot 4.7.2 Standard exported a universal 1.1.0 app. The verifier checked both architecture slices, signed pages, resources, Retina flag, game pack and license notices. The pack completed a 90-frame Linux smoke test. The ad hoc signature is for testing. There is no Apple notarization. Pinch and scroll tests injected Godot events. Native gestures, Gatekeeper, Mac audio and hardware timing still need a device run.

### What still feels samey

The Pass and Cut both reward overlapping arcs near the centre. Using Air’s Pass orders on the Cut gave a leak-free win. A pair of Stovepipes and a Sky dish still travels unusually well. Plate cleared the Pass without a leak. Glass failed on the Cut in wave eight, so the transfer advantage is specific to the build.

The Exchange and Works also reuse the same crew, water purchase and spill rhythm. A shunter creates a real queue at Salt, but the pilot still benefits from planting early and spending heavily around the same two middle bends. On the coast, Lock and Sluice open alike and all four passive builds win Relief. I would test those openings with new players before claiming a steadily rising difficulty curve. At fit, small vehicles can still disappear briefly under the bridge or behind a tall tower at a busy crossing.

## All 120 runs

Each cell shows **water / scrap** after the wave. P marks passive input. Zero water ends the run and a dash means the wave was never reached. The [wave ledger](review/Waves.csv) also breaks down leaks by vehicle, tower count, spend and elapsed time.

### Deadwater Pass

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/137 | 20/143 | 20/212 | 20/279 | 19/214 | 18/307 | 17/349 | 16/177 | 17/34 |
| Air | 20/100 | 20/187 | 20/143 | 20/211 | 20/188 | 20/161 | 19/279 | 18/239 | 17/144 | 17/89 |
| Glass | 20/130 | 20/144 | 20/220 | 20/269 | 20/206 | 19/194 | 18/89 | 17/115 | 16/133 | 16/161 |
| Yard | 20/120 | 20/207 | 20/228 | 20/181 | 20/158 | 20/202 | 19/345 | 18/254 | 17/90 | 17/78 |
| Sun | 20/65 | 20/217 | 20/153 | 20/221 | 20/228 | 20/276 | 19/348 | 18/314 | 17/101 | 18/136 |
| Plate | 20/145 | 20/132 | 20/164 | 20/200 | 20/195 | 19/186 | 18/166 | 17/92 | 16/187 | 17/49 |
| Legacy · P | 20/120 | 20/140 | 20/211 | 20/194 | 20/203 | 20/245 | 20/214 | 20/320 | 14/238 | 0/211 |
| Foundry · P | 20/155 | 20/187 | 20/213 | 20/194 | 20/213 | 20/215 | 20/303 | 20/187 | 14/247 | 14/310 |
| Twin · P | 20/155 | 20/187 | 20/213 | 20/194 | 20/143 | 20/200 | 20/280 | 20/186 | 14/176 | 14/278 |
| Broker · P | 20/120 | 20/177 | 20/253 | 20/152 | 20/276 | 20/140 | 20/208 | 20/259 | 17/169 | 0/320 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/125 | 20/210 | 20/174 | 19/245 | 18/274 | 17/273 | 16/297 | 13/121 | 14/109 |
| Air | 20/100 | 20/193 | 20/155 | 20/214 | 19/173 | 18/284 | 17/306 | 15/270 | 10/185 | 11/47 |
| Glass | 20/130 | 20/138 | 20/214 | 20/251 | 19/164 | 18/257 | 17/53 | 16/85 | 11/47 | 12/94 |
| Yard | 20/120 | 20/213 | 20/234 | 20/181 | 19/159 | 18/213 | 17/338 | 15/269 | 8/227 | 9/100 |
| Sun | 20/65 | 20/220 | 20/150 | 20/209 | 19/198 | 18/270 | 17/318 | 9/298 | 4/159 | 4/95 |
| Plate | 20/145 | 20/150 | 20/170 | 20/206 | 19/201 | 18/192 | 17/202 | 16/119 | 15/59 | 16/10 |
| Legacy · P | 20/120 | 20/68 | 20/151 | 20/176 | 20/144 | 20/149 | 0/86 | – | – | – |
| Foundry · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 20/206 | 16/216 | 0/175 | – | – |
| Twin · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 20/206 | 17/147 | 0/134 | – | – |
| Broker · P | 20/120 | 20/99 | 20/121 | 20/95 | 15/216 | 15/221 | 0/99 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 15/120 | 15/126 | 15/200 | 15/165 | 14/238 | 13/275 | 12/264 | 11/278 | 8/158 | 9/106 |
| Air | 15/100 | 15/178 | 15/210 | 15/187 | 14/146 | 13/257 | 12/279 | 10/243 | 4/187 | 5/43 |
| Glass | 15/130 | 15/138 | 15/214 | 15/251 | 14/164 | 13/269 | 12/71 | 11/97 | 6/83 | 0/79 |
| Yard | 15/120 | 15/214 | 15/236 | 15/186 | 14/164 | 13/199 | 12/323 | 11/237 | 4/226 | 5/11 |
| Sun | 15/65 | 15/217 | 15/165 | 15/206 | 14/195 | 13/279 | 12/357 | 0/277 | – | – |
| Plate | 15/145 | 15/150 | 15/176 | 15/212 | 14/231 | 13/258 | 12/85 | 11/75 | 10/137 | 11/118 |
| Legacy · P | 15/120 | 15/68 | 15/152 | 15/178 | 15/146 | 15/153 | 0/83 | – | – | – |
| Foundry · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 15/206 | 12/217 | 0/145 | – | – |
| Twin · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 15/206 | 15/150 | 0/129 | – | – |
| Broker · P | 15/120 | 15/101 | 15/125 | 15/101 | 10/222 | 7/224 | 0/106 | – | – | – |

### Limekiln Cut

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 20/132 | 20/163 | 20/181 | 20/244 | 20/300 | 19/211 | 18/330 | 17/280 | 16/117 | 16/52 |
| Pier | 20/102 | 20/238 | 20/232 | 20/233 | 20/289 | 19/205 | 18/340 | 17/300 | 16/157 | 16/100 |
| Latch | 20/102 | 20/161 | 20/220 | 20/191 | 20/202 | 19/275 | 18/96 | 17/228 | 16/121 | 17/85 |
| High | 20/152 | 20/168 | 20/206 | 20/269 | 20/286 | 19/202 | 18/310 | 17/300 | 16/92 | 17/73 |
| Bus | 20/122 | 20/184 | 20/297 | 20/322 | 20/283 | 19/67 | 18/161 | 17/128 | 8/289 | 9/101 |
| Prism | 20/147 | 20/154 | 20/207 | 20/263 | 20/280 | 19/237 | 17/88 | 14/161 | 12/107 | 13/94 |
| Needle · P | 20/157 | 20/191 | 20/232 | 20/239 | 20/247 | 20/256 | 20/201 | 20/244 | 20/264 | 20/402 |
| Brake · P | 20/102 | 20/148 | 20/233 | 20/266 | 20/192 | 20/162 | 20/283 | 20/259 | 18/279 | 18/245 |
| Blast · P | 20/102 | 20/232 | 20/214 | 20/203 | 20/283 | 20/127 | 20/148 | 20/214 | 18/239 | 18/278 |
| Chain · P | 20/132 | 20/163 | 20/163 | 20/208 | 20/264 | 20/277 | 20/186 | 20/228 | 20/150 | 0/309 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 20/132 | 20/166 | 20/184 | 20/235 | 19/297 | 18/208 | 16/308 | 14/257 | 13/103 | 14/85 |
| Pier | 20/102 | 20/241 | 20/229 | 20/230 | 19/292 | 18/172 | 17/307 | 16/303 | 15/154 | 15/97 |
| Latch | 20/102 | 20/167 | 20/220 | 20/197 | 19/214 | 18/256 | 17/113 | 16/56 | 13/104 | 14/68 |
| High | 20/152 | 20/162 | 20/200 | 20/251 | 19/274 | 18/221 | 17/232 | 16/307 | 15/113 | 15/30 |
| Bus | 20/122 | 20/184 | 20/306 | 20/340 | 19/301 | 18/85 | 17/170 | 16/161 | 7/140 | 8/107 |
| Prism | 20/147 | 20/148 | 20/201 | 20/269 | 19/313 | 18/150 | 11/110 | 9/81 | 7/142 | 8/129 |
| Needle · P | 20/157 | 20/107 | 20/185 | 20/164 | 12/263 | 11/221 | 0/139 | – | – | – |
| Brake · P | 20/102 | 20/82 | 20/95 | 20/189 | 20/178 | 20/137 | 0/101 | – | – | – |
| Blast · P | 20/102 | 20/172 | 20/135 | 20/164 | 18/266 | 18/225 | 0/143 | – | – | – |
| Chain · P | 20/132 | 20/82 | 20/95 | 20/104 | 17/205 | 2/202 | 0/109 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 15/132 | 15/190 | 15/232 | 15/301 | 14/222 | 13/304 | 12/318 | 11/310 | 10/167 | 11/56 |
| Pier | 15/102 | 15/253 | 15/259 | 15/278 | 14/249 | 13/286 | 12/325 | 11/264 | 10/67 | 11/47 |
| Latch | 15/102 | 15/167 | 15/238 | 15/221 | 14/269 | 13/265 | 12/81 | 11/95 | 10/65 | 12/56 |
| High | 15/152 | 15/168 | 15/206 | 15/263 | 14/316 | 13/214 | 12/322 | 11/330 | 10/164 | 11/127 |
| Bus | 15/122 | 15/189 | 15/343 | 15/272 | 14/378 | 13/92 | 12/123 | 11/170 | 1/122 | 0/17 |
| Prism | 15/147 | 15/172 | 15/243 | 15/311 | 14/373 | 13/270 | 4/108 | 3/98 | 2/185 | 3/97 |
| Needle · P | 15/157 | 15/107 | 15/185 | 15/164 | 1/260 | 0/146 | – | – | – | – |
| Brake · P | 15/102 | 15/82 | 15/95 | 15/189 | 15/178 | 15/137 | 0/102 | – | – | – |
| Blast · P | 15/102 | 15/172 | 15/135 | 15/164 | 5/264 | 0/184 | – | – | – | – |
| Chain · P | 15/132 | 15/82 | 15/95 | 15/104 | 8/207 | 0/144 | – | – | – | – |

### Salt Exchange

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 20/107 | 20/187 | 20/275 | 20/176 | 20/253 | 19/362 | 18/288 | 17/264 | 16/67 | 16/104 |
| Cargo | 20/62 | 20/207 | 20/195 | 20/251 | 20/218 | 19/246 | 18/246 | 17/365 | 16/84 | 17/121 |
| Ballast | 20/97 | 20/177 | 20/261 | 20/263 | 20/235 | 19/241 | 18/237 | 17/260 | 16/127 | 17/37 |
| Points | 20/97 | 20/177 | 20/255 | 20/251 | 20/248 | 19/356 | 18/237 | 17/378 | 16/129 | 17/120 |
| Press | 20/97 | 20/177 | 20/255 | 20/251 | 20/248 | 19/362 | 18/237 | 17/378 | 16/51 | 17/18 |
| Ray | 20/142 | 20/158 | 20/236 | 20/293 | 20/310 | 19/228 | 18/330 | 17/260 | 16/62 | 17/46 |
| Mirror · P | 20/62 | 20/183 | 20/267 | 20/179 | 20/214 | 20/209 | 20/177 | 20/266 | 20/290 | 20/254 |
| Turnout · P | 20/97 | 20/153 | 20/189 | 20/173 | 20/238 | 20/146 | 20/293 | 19/202 | 7/257 | 0/297 |
| Siding · P | 20/97 | 20/153 | 20/213 | 20/149 | 20/235 | 20/241 | 20/175 | 20/292 | 20/259 | 20/338 |
| Flint · P | 20/142 | 20/140 | 20/182 | 20/179 | 20/136 | 20/295 | 20/147 | 20/250 | 20/268 | 0/175 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 20/107 | 20/187 | 20/263 | 20/164 | 19/247 | 18/314 | 17/222 | 13/333 | 9/180 | 7/16 |
| Cargo | 20/62 | 20/207 | 20/177 | 20/233 | 19/310 | 18/228 | 17/246 | 13/322 | 12/160 | 13/39 |
| Ballast | 20/97 | 20/177 | 20/255 | 20/257 | 19/211 | 18/205 | 17/213 | 13/311 | 12/67 | 12/102 |
| Points | 20/97 | 20/177 | 20/243 | 20/239 | 19/248 | 18/356 | 17/249 | 14/451 | 11/84 | 12/63 |
| Press | 20/97 | 20/183 | 20/267 | 20/263 | 19/260 | 18/219 | 17/247 | 13/394 | 12/94 | 13/91 |
| Ray | 20/142 | 20/158 | 20/242 | 20/305 | 19/340 | 18/258 | 17/360 | 16/290 | 12/139 | 13/8 |
| Mirror · P | 20/62 | 20/129 | 20/123 | 20/86 | 19/182 | 18/180 | 2/139 | 0/47 | – | – |
| Turnout · P | 20/97 | 20/99 | 20/178 | 20/146 | 18/240 | 17/178 | 16/182 | 0/107 | – | – |
| Siding · P | 20/97 | 20/99 | 20/178 | 20/146 | 20/244 | 20/184 | 16/116 | 0/80 | – | – |
| Flint · P | 20/142 | 20/74 | 20/153 | 14/109 | 4/201 | 0/129 | – | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 15/107 | 15/205 | 15/293 | 15/194 | 14/295 | 13/231 | 12/300 | 8/264 | 7/103 | 5/12 |
| Cargo | 15/62 | 15/225 | 15/231 | 15/293 | 14/242 | 13/294 | 12/350 | 11/427 | 10/140 | 12/96 |
| Ballast | 15/97 | 15/201 | 15/297 | 15/212 | 14/289 | 13/234 | 12/235 | 11/398 | 10/88 | 0/37 |
| Points | 15/97 | 15/195 | 15/285 | 15/194 | 14/326 | 13/297 | 12/335 | 8/402 | 7/207 | 9/41 |
| Press | 15/97 | 15/201 | 15/303 | 15/218 | 14/239 | 13/327 | 12/228 | 9/369 | 8/104 | 9/52 |
| Ray | 15/142 | 15/176 | 15/278 | 15/188 | 14/233 | 13/231 | 12/271 | 6/283 | 0/117 | – |
| Mirror · P | 15/62 | 15/129 | 15/123 | 15/86 | 13/180 | 12/178 | 3/144 | 0/49 | – | – |
| Turnout · P | 15/97 | 15/99 | 15/178 | 15/146 | 13/240 | 12/178 | 10/180 | 0/87 | – | – |
| Siding · P | 15/97 | 15/99 | 15/178 | 15/146 | 8/240 | 3/175 | 0/33 | – | – | – |
| Flint · P | 15/142 | 15/74 | 15/153 | 9/109 | 1/200 | 0/111 | – | – | – | – |

### Low Tide Works

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lock | 20/113 | 20/213 | 20/288 | 20/184 | 20/196 | 20/283 | 20/278 | 17/239 | 16/145 | 17/57 |
| Jetty | 20/78 | 20/252 | 20/225 | 20/286 | 20/222 | 20/244 | 19/316 | 18/262 | 16/71 | 17/93 |
| Cable | 20/133 | 20/258 | 20/218 | 20/229 | 20/244 | 19/248 | 18/266 | 17/287 | 16/101 | 17/141 |
| Sluice | 20/113 | 20/213 | 20/288 | 20/184 | 20/196 | 20/283 | 20/288 | 17/269 | 16/141 | 16/174 |
| Beacon | 17/155 | 17/191 | 17/260 | 17/316 | 17/338 | 17/228 | 16/53 | 15/175 | 14/60 | 14/103 |
| Relay | 20/98 | 19/280 | 19/289 | 19/270 | 19/217 | 19/314 | 15/270 | 8/288 | 7/59 | 8/93 |
| Lee · P | 20/113 | 20/207 | 20/264 | 20/265 | 20/221 | 20/223 | 20/277 | 17/375 | 17/218 | 17/370 |
| Ferry · P | 20/78 | 20/252 | 20/225 | 20/286 | 20/204 | 20/208 | 20/250 | 13/322 | 6/170 | 6/308 |
| Quay · P | 20/113 | 20/207 | 20/264 | 20/265 | 20/221 | 20/223 | 20/298 | 18/228 | 16/279 | 16/335 |
| Skiff · P | 14/152 | 14/176 | 14/251 | 14/307 | 14/293 | 14/309 | 14/263 | 14/345 | 14/251 | 14/305 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lock | 20/113 | 20/207 | 20/276 | 20/178 | 20/172 | 20/265 | 19/233 | 15/256 | 14/110 | 15/34 |
| Jetty | 20/78 | 20/261 | 20/234 | 20/295 | 20/231 | 19/259 | 18/221 | 12/261 | 6/60 | 7/82 |
| Cable | 20/133 | 20/258 | 20/224 | 20/241 | 19/256 | 18/263 | 17/287 | 16/284 | 15/86 | 16/132 |
| Sluice | 20/113 | 20/207 | 20/276 | 20/178 | 20/172 | 20/265 | 19/243 | 15/246 | 14/148 | 15/56 |
| Beacon | 17/155 | 17/185 | 17/254 | 17/310 | 17/332 | 16/240 | 15/50 | 13/159 | 12/44 | 12/93 |
| Relay | 20/98 | 17/272 | 17/281 | 17/262 | 17/209 | 16/300 | 15/259 | 11/277 | 10/119 | 10/162 |
| Lee · P | 20/113 | 20/123 | 20/96 | 20/190 | 20/134 | 20/128 | 13/148 | 0/111 | – | – |
| Ferry · P | 20/78 | 20/153 | 20/156 | 20/130 | 20/134 | 20/233 | 0/133 | – | – | – |
| Quay · P | 20/113 | 20/123 | 20/96 | 20/190 | 20/134 | 20/128 | 13/148 | 0/111 | – | – |
| Skiff · P | 14/152 | 14/92 | 9/175 | 8/152 | 4/147 | 0/173 | – | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lock | 15/113 | 15/207 | 15/276 | 15/196 | 15/208 | 15/307 | 14/323 | 13/217 | 12/102 | 13/154 |
| Jetty | 15/78 | 15/273 | 15/264 | 15/208 | 15/279 | 14/313 | 13/305 | 8/377 | 3/51 | 3/100 |
| Cable | 15/133 | 15/259 | 15/229 | 15/241 | 14/276 | 13/294 | 12/338 | 11/260 | 10/111 | 11/171 |
| Sluice | 15/113 | 15/207 | 15/276 | 15/196 | 15/208 | 15/307 | 14/339 | 13/253 | 12/112 | 13/128 |
| Beacon | 12/155 | 12/197 | 12/266 | 12/322 | 12/344 | 11/264 | 10/110 | 7/75 | 6/65 | 7/114 |
| Relay | 15/98 | 6/251 | 6/266 | 6/247 | 6/188 | 5/291 | 1/277 | 0/94 | – | – |
| Lee · P | 15/113 | 15/123 | 15/96 | 15/190 | 15/134 | 15/128 | 10/153 | 0/116 | – | – |
| Ferry · P | 15/78 | 15/153 | 15/156 | 15/130 | 15/134 | 15/233 | 0/135 | – | – | – |
| Quay · P | 15/113 | 15/123 | 15/96 | 15/190 | 15/134 | 15/128 | 10/153 | 0/116 | – | – |
| Skiff · P | 9/152 | 9/92 | 4/175 | 3/152 | 0/74 | – | – | – | – | – |
