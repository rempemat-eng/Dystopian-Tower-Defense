# Dustline 0.8 · The water reaches the sea

**Four playable stops, forty waves, four local finales.** Low Tide Works is the first stop where keeping the road dry can help the wrong vehicle. A tender loses its passing lane, but a Runner gets its sprint back. Watch the centre bank in the pump sequence below.

![Storm surge at Low Tide Works, with tenders afloat beside the convoy](review/coast-high.png)

[Controls and Mac test](README.md) · [Campaign design](PLAN.md) · [Whole-game design audit](AUDIT.md) · [120 results](review/Runs.csv) · [1,089 wave records](review/Waves.csv) · [Drought controls](review/Controls.csv) · [F3 samples](review/Frames.csv)

## The last shift

At low tide three numbered boards mark the channels. The intake, pump hall, beacon, storm gate and depot block ground sight lines. Squalls pass across the intake screens and the work lamps turn over the wet deck. **Slack Water** and **Breakers** share a clock, so the wave can take over from the build theme in time.

![The last gate, 2.75 seconds after dispatch with all three banks dry](review/coast-low.png)

At **6, 18 and 30 seconds** after each dispatch, banks 1, 2 and 3 rise. Each repeats after 36 seconds. Sixteen wet seconds give four seconds of overlap. The boards warn three seconds before an unprotected bank rises. The plates count through a surge that overlaps the next tide.

The amphibious tender needs a slower vehicle and a flooded shoulder. It unfolds its floats, moves out over 0.2 seconds, passes at 5.25 m/s and looks for a safe gap. Empty water gives it no boost. In **Green water** two tenders are afloat 22.25 seconds into the wave.

![Two tenders afloat in wave nine](review/tender.png)

**C** arms the sump pump. Click the number or the bank itself to keep one pocket dry for 16 seconds, once per wave. Pre-draining works. The pump never removes a road spill. The lesson before wave two lets one tender pass, freezes for the pump choice and shows the second one queue.

![Choosing pocket two during a three-bank surge](review/pump-aim.png)

One second later the centre lane is dry. The other two are wet. Twenty vehicles are still on screen. A stranded tender waits beside traffic until there is enough space for its body and the trailer of any passing tow.

![Pump running on bank two with the other pockets still wet](review/pump.png)

The ten trains introduce waterborne passing, salvage, a tow blocking a merge, air coverage, buried traffic, Runner sprints, heavy queues, the high flight path, a mixed rush and the last gate. An early version of the final group included two Bowsers. Their wrecks pushed the Standard median above 100 scrap. The second Bowser gave way to a buried Auger, so the last push now tests both the channel and the exit from soft ground.

## Four closing threats

All four have separate geometry, portraits, warning art and effects. The following pictures come from live Standard runs with the player deliberately letting the machines start their work.

**Deadwater Pass · Toll collector.** Over a sunlit canyon bend a two-second warning buys time to clear the road. The collector rams for three seconds. Crushing a load brings its armor back up to at least four plates.

![The collector signalling a ram by the reservoir](review/toll-collector.png)

**Limekiln Cut · Kiln rake.** The double stack warns for 2.5 seconds before sending chalk to five outlets across both grades and the scale. Aim the fan at the merge during construction or soak the cab before the release. A poor bearing can blind one grade while the other is clear.

![Chalk warning at the two blue-hour quarry approaches](review/kiln-rake.png)

**Salt Exchange · Rail jack.** The lifting frame selects the nearest loose load 1.5–14 m ahead. Its cable points to the exact wreck. You have 2.5 seconds to click, crane or interrupt. A completed lift adds eight plates. A claimed load cannot pay twice.

![Rail jack reaching for a 30-scrap load on the causeway](review/rail-jack.png)

**Low Tide Works · Gate tug.** Twin winches give 2.5 seconds of notice. A completed pull opens every storm gate for ten seconds. A spill interrupts the pull and a pumped bank stays dry through it. Letting this warning finish produced the three-bank surge in the opening picture.

![Gate tug signalling the coming surge](review/gate-tug.png)

On **Drought**, every boss first gives a separate two-second warning after 19.5 m. Missing it adds 36 plates and an eight-second rush. A late spill stops the rush but leaves those plates. That shared opening still makes holding water predictable. The four local attacks follow their own rules after it.

## Following the main

![The first launch with a direct route to Deadwater](review/Title.png)

Clicking **Begin at Deadwater** or pressing Space puts a new player directly at the Pass with a Ratchet, a marked bend and enough scrap for a second tower. The safe second-wave drill lets the player free an actual tow. Returning players can resume their last build or choose a new departure.

![The first placement prompt](review/First.png)

All four stops are available for direct play. The numbered line gives the intended order. A normal win at the Works plays the ending even if you came straight to the coast. This keeps individual maps easy to test. The chart below uses a temporary completed profile to show the twelve-star state.

![All four stops and stars on the water main](review/Route.png)

![Restricted run selected after clearing the Works](review/Challenge.png)

The workshop offers one fitting per run. Six stars unlock **Backflush**, twice the duration for twice the water. Eight unlock **Quick winch**, a one-second automatic pull capped at 18 scrap. Manual collection still pays in full. Ten unlock **Reserve tank**, a single 40-scrap patch in place of the three regular repairs. Stock, Wide spill and Safety cable remain available at their original thresholds.

![The six workshop fittings and their trade-offs](review/Workshop.png)

**H** opens the current road’s quick help. **L** opens the field guide. It records 13 vehicles, six towers, twelve branches and six equipment entries. Unseen entries have no name or selectable portrait. A branch page shows the two levels of that fork. The other fork stays hidden until fitted. Discoveries survive losing a run. The guide quotes base specifications, with the live HUD showing the current fitting and cost.

![Gate tug in the completed field guide](review/Guide.png)

![Axle counter branch at both fitted levels](review/Branches.png)

![Sump pump operation and its equipment key](review/Guide-pump.png)

Each cleared stop unlocks a restricted return job. These wins are separate from campaign stars. The following Standard runs cleared all ten waves under the restrictions.

| Stop | Restriction | Build | Water | Scrap |
|---|---|---|---:|---:|
| Pass | 32 manual pickups required, 34 achieved | Air | 11 | 31 |
| Cut | Fixed fan | Latch | 8 | 82 |
| Exchange | Pad 02 closed | Ballast | 9 | 62 |
| Works | No sump pump | Cable | 8 | 77 |

## Economy and difficulty

**Median closing scrap was 75.5 on Standard and 80 across all 67 active wins.** Eighteen of the 24 Standard wins ended below 100. The largest active bank was 162. Higher balances still occur when the last useful upgrade or repair is unaffordable. Across all 76 wins, including passives, the median was **89**. All nine passive Relief clears finished with at least 200, topping out at 308. Those drivers never buy repairs.

- A wreck now rises through **18, 24, 30, 33, 36, 39, 42**. Early crossings matter most. Sorting tray prepays two, so a freshly sorted load is worth 30. A successful flatbed conversion has a separate rebuild count. The loss total counts each wreck once.
- Stovepipe was collecting full jam damage and a full second of stagger on every secondary heavy. Those jam hits now get +15% and Rumble strip holds those heavies for 0.4 s. Direct impact keeps +35% in a jam and the full second. The tower still dominates a few blind bends. **Sun, Bus, Cargo and Jetty** each win Standard without it. No tower appears in all six Standard winners on any stop.
- From wave seven, **J** restores one missing water for 80, 125 and then 180 scrap. Spending before a wave can cost a refit. Holding off risks dying before the next repair. There is no post-result spending or automatic conversion. The active benchmark chooses to wait until 55 seconds into wave ten before trying repairs.
- Salvage accounted for **44.1%** of earned Standard income in these active runs, excluding starting scrap and resale. That share is high. The driver watches every wreck. A slower response can change the income mix substantially.

### Reading the results

| Stop | Mode | Active /6 | Passive /4 | Water¹ | Median scrap¹ | Max scrap¹ |
|---|---|---|---|---|---|---|
| Deadwater Pass | Relief | 6 | 2 | 19.3 | 86.0 | 125 |
| Deadwater Pass | Standard | 6 | 0 | 8.3 | 72.0 | 146 |
| Deadwater Pass | Drought | 5 | 0 | 5.4 | 52 | 103 |
| Limekiln Cut | Relief | 6 | 4 | 16.7 | 104.5 | 152 |
| Limekiln Cut | Standard | 6 | 0 | 10.5 | 60.5 | 118 |
| Limekiln Cut | Drought | 5 | 0 | 5.4 | 102 | 147 |
| Salt Exchange | Relief | 6 | 2 | 17.5 | 78.5 | 127 |
| Salt Exchange | Standard | 6 | 0 | 9.7 | 70.0 | 90 |
| Salt Exchange | Drought | 5 | 0 | 7 | 100 | 133 |
| Low Tide Works | Relief | 6 | 1 | 16.8 | 73.0 | 155 |
| Low Tide Works | Standard | 6 | 0 | 8.7 | 96.0 | 162 |
| Low Tide Works | Drought | 4 | 0 | 6 | 96.0 | 123 |

¹ Active wins only. Water is the arithmetic mean. Scrap is left in the bank after paid repairs. The win columns count clears out of six active and four passive purchase orders.

**Salt Drought now has five clears.** The shared Points and Press openings still win. Cargo opens with Spark gap and Burning glass, fits a Tow hook on pad 04 and never buys a Stovepipe. It spends all three repairs and gets out with one water. Ray sells the starter Ratchet, opens two Burning glasses and adds an Axle counter, with neither a Tow hook nor a Stovepipe. It finishes with eight. Fuse begins with an Axle counter and finishes with eight. Ballast still fails in wave ten. There are four distinct openings among the five wins.

**The difficulty curve has a bump.** Assistance on Relief tapers from 53% of local health through 61% and 75% to 90%. On every mode the water goals rise from 10 to 13 and the route adds a new placement or timing problem at each stop. Standard keeps the depot at 20 water and Drought at 15. The last Salt train splits ground, air and buried coverage. Extending the last Works group reduced the Standard mean there from 10.7 to 8.7 water. The Works is the only stop with two failed active Drought runs and only one successful passive Relief run.

Raw finishing water **does not decline at every stop**. The Pass still has the sharpest Standard air check and the quarry is generous to passive Relief orders. Precise salvage timing also gives the Salt drivers an advantage. I kept the old Pass orders and tested new formations against their original constraints. The figures measure rehearsed lines with different sites and spending. They do not establish first-time human difficulty.

**Drought controls.** In 72 Drought runs the same 24 active policies produced 19 wins, then zero without the Spillway and zero without salvage. A blocked collection transaction also prevents the crane or an automatic pickup substituting for the missing income. In the main matrix, every passive Standard and Drought run ended by wave eight. Relief’s road crew can still collect without player input.

## Checks and corrections

- **7,877 assertions across 51 default suites**, plus startup, 391 matrix checks, 188 Drought checks and eight challenge checks. Re-ran affected suites and whole-stop replays after the last formation change. [Orders](../../test/defense.gd) · [Tidal tests](../../test/tide_test.gd) · [Campaign flow](../../test/complete_test.gd) · [Final threats](../../test/finale_test.gd)
- **Queues and water.** Tested exact rise and drain boundaries, overlaps and forced surges. A pump does not free a tow, collect a wreck, change a tower or cancel a Spillway pool. Footings respect the highest waterline. The tender can pass a real jam, yields to a trailer and keeps the time it already lost to slowing. The channel has a finite end. No repeat entry in the same pocket.
- **Controls and copy.** Found a Backflush button that could light at two water and a practice pump that accepted the water but missed the sign. Both now use the same checks as play. Tested the late HUD across four stops, six fittings and three scales. Corrected H versus L, the salt Runner speed, the coastal flight path and Drought opening guidance. The locked pump and fixed fan no longer invite the forbidden action in quick help.
- **Continue.** Restoring a challenge could silently change a different stop’s departure. Saved play and chart selection are now independent. Quick winch is disabled during manual-only salvage. Loading that challenge cannot reopen the crew or put a reel back on.
- **Sound.** A boss warning takes precedence over a live hook, which takes precedence over welding. Lower-priority handoffs leave 120 ms before resuming at the correct point. The boss can interrupt immediately. Horns yield to alerts. Music keeps its tempo at 2×. Automated tests check timing and priority. I did not judge the mix through laptop speakers.

## Linux frame times

The [F3 replay](../../test/performance.gd) scans all ten waves of one winning Standard order per stop at 60 simulation ticks per second. It chooses the most simultaneous live vehicles, breaking ties toward the later wave. Wave ten was busiest on all four, including a tie with wave eight at the Cut. The sample is 120 consecutive F3 intervals spanning that peak, after warm-up, at 1×. Each shadow setting uses an independent pass with the same orders. “Peak” below is the simulated vehicle count. A vehicle can enter and leave the peak between rendered frames.

Linux Godot 4.7.2 ran the exported game pack at 1280 × 720 with the Compatibility renderer, OpenGL 4.5, Mesa 25.0.7 llvmpipe, an AMD EPYC 9V74 host and a four-CPU quota. V-sync control was unavailable. Audio used the dummy driver. This is a **software rasterizer**. The default configuration feels sluggish here. Timing includes scene updates and rendering and excludes the scanner and loading screens.

| Stop | Build | Peak | Shadows | FPS | Mean ms | Median ms | P95 ms | Max ms |
|---|---|---:|---|---:|---:|---:|---:|---:|
| Deadwater Pass | Tow | 16 | On | 7.33 | 136.40 | 132.12 | 161.46 | 194.55 |
| Deadwater Pass | Tow | 16 | Off | 9.74 | 102.62 | 100.77 | 119.95 | 166.77 |
| Limekiln Cut | Lift | 16 | On | 7.21 | 138.76 | 133.91 | 177.94 | 227.69 |
| Limekiln Cut | Lift | 16 | Off | 8.81 | 113.55 | 111.15 | 146.61 | 156.74 |
| Salt Exchange | Points | 13 | On | 8.57 | 116.71 | 116.08 | 128.94 | 135.78 |
| Salt Exchange | Points | 13 | Off | 11.12 | 89.97 | 88.20 | 106.18 | 119.21 |
| Low Tide Works | Lock | 21 | On | 9.56 | 104.56 | 103.75 | 119.52 | 130.83 |
| Low Tide Works | Lock | 21 | Off | 12.71 | 78.67 | 77.86 | 89.61 | 102.70 |

Disabling shadows reduced mean time by 18–25% on this machine. Even the best case remained below 13 FPS. The coastal simulation briefly reached 21 vehicles between frames, with 20 in the busiest displayed frame. The game clamps long updates to 150 ms, so the slowest frames can also slow the action. These numbers cannot predict Apple silicon performance.

## What still feels weak

The [design audit](AUDIT.md) scores 174 items. Of 30 rough drafts and inherited issues rated 3 or 4, 24 finished at 2 and six at 1 after rework. It is a developer assessment. There was no external player panel.

1. The 2.5D work lights, shadows and weather look cohesive. Performance on the CPU renderer is poor. A real Mac check is still the priority for frame pacing, Gatekeeper, Retina input and sound.
2. Several rehearsed tower combinations can make the train after the pass feel easier. Stovepipe remains a particularly forgiving first choice behind scenery. Relief on the Cut is still the least demanding passive defence.
3. A tender stranded beside a tow looks stopped until a gap opens. At 2× the bank clocks compete with the boss countdown, and the reason a Runner suddenly got faster after pumping can be hard to read.
4. The four stops share a late air check and Drought’s opening boss warning. The Pass hand-collection challenge is deliberately demanding on the pointer. It is the return job I would watch most closely in playtests.

## Mac build and image provenance

Dustline.app **0.8.0** is a universal, ad hoc signed test build. Both Mach-O slices, signing hashes, Retina flag, game pack, license contents and ZIP integrity passed verification. The exported pack completed a 90-frame startup test. The app has no Apple notarization and has not run on physical Mac hardware here. Gatekeeper can block it. See the [five-minute test](README.md).

`Dustline-0.8-macOS.zip` SHA-256

`f1f442e30b9b7afb70632e3cd889c955e9eede8c1cb3e52e553813c9308fa9ab`

All gameplay images came from the release pack at 1280 × 720. The screenshot driver fast-forwarded normal fixed ticks from wave one, saved the pump for the surge and left loads out for the jack. These examples use different choices from the balance matrix. The menu and book use an in-memory review profile. The following comparison sheet is a separate render of the production models.

![Comparison of all four final machines and the tender in transport and active states](review/Machines.png)

## Ending and credits · spoilers

The last three pictures play to **Outfall**. A radio call returns to the first stop, the outfall turns the wheel and the harbour responds. Space or a click advances each scene. Esc goes to the credits. The result has already been recorded when the first frame appears.

![The valve at the head of the main](review/Valve.png)

![The outfall turning the paddlewheel](review/Wheel.png)

![The lit harbour answering the Pass](review/Ending.png)

![Credits and the complete score](review/Credits.png)

## Per-wave balance matrices

Every cell shows **water / scrap** at the close of the wave, before the next build. Zero water is defeat. A dash means the run ended. **P** means purchases between waves only. Active orders issue choices at quarter-second intervals using the ordinary transaction functions. They can set priority, purchase in late waves, collect wrecks, reel, use local equipment, spill and repair. All orders use stock workshop settings. The same orders repeat in each mode. The replays are deterministic. Repeating one checks for regressions.

Build names identify the [purchase orders](../../test/defense.gd). In the order strings, r, m, w, a, f and x buy a Ratchet, Stovepipe, Tow hook, Spark gap, Burning glass and Axle counter respectively. A number after a purchase identifies a zero-based site in that map’s definition. U and V use the tower ID to choose a branch, S sells it. For example, Salt’s Ray starts with `s1 f2 f1`, selling the starting tower and placing glass on pads 03 and 02. The order strings are test notation. Use the [player controls](README.md) in game.

### Deadwater Pass

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/140 | 20/141 | 20/180 | 20/226 | 20/243 | 20/264 | 20/316 | 20/176 | 20/125 |
| Air | 20/100 | 20/169 | 20/195 | 20/166 | 20/161 | 20/287 | 20/306 | 20/272 | 20/195 | 20/44 |
| Glass | 20/130 | 20/150 | 20/226 | 20/275 | 20/224 | 20/230 | 20/113 | 20/48 | 19/151 | 19/94 |
| Yard | 20/120 | 20/207 | 20/223 | 20/155 | 20/308 | 20/166 | 20/287 | 20/302 | 19/200 | 19/46 |
| Sun | 20/65 | 20/211 | 20/141 | 20/182 | 20/207 | 20/279 | 20/351 | 19/317 | 18/92 | 19/91 |
| Plate | 20/145 | 20/150 | 20/188 | 20/224 | 20/219 | 20/222 | 20/214 | 20/143 | 19/214 | 19/81 |
| Legacy · P | 20/120 | 20/140 | 20/208 | 20/204 | 20/209 | 20/279 | 20/256 | 19/271 | 17/228 | 17/214 |
| Foundry · P | 20/155 | 20/169 | 20/195 | 20/188 | 20/231 | 20/245 | 20/333 | 14/223 | 1/251 | 0/121 |
| Twin · P | 20/155 | 20/169 | 20/195 | 20/188 | 20/161 | 20/230 | 20/340 | 20/294 | 18/280 | 18/243 |
| Broker · P | 20/120 | 20/147 | 20/227 | 20/263 | 20/268 | 20/237 | 20/335 | 14/315 | 1/219 | 0/74 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/125 | 20/198 | 20/174 | 20/228 | 20/257 | 19/302 | 17/257 | 12/77 | 12/146 |
| Air | 20/100 | 20/175 | 20/201 | 20/178 | 20/167 | 20/272 | 19/288 | 17/264 | 10/199 | 11/31 |
| Glass | 20/130 | 20/132 | 20/202 | 20/245 | 20/182 | 20/176 | 19/59 | 15/93 | 6/93 | 6/115 |
| Yard | 20/120 | 20/216 | 20/234 | 20/169 | 20/152 | 20/193 | 19/303 | 15/333 | 9/65 | 9/96 |
| Sun | 20/65 | 20/214 | 20/144 | 20/185 | 19/198 | 18/276 | 17/312 | 13/298 | 5/49 | 6/48 |
| Plate | 20/145 | 20/132 | 20/158 | 20/200 | 20/183 | 20/353 | 19/178 | 14/97 | 5/208 | 6/40 |
| Legacy · P | 20/120 | 20/71 | 20/85 | 19/178 | 16/143 | 13/145 | 0/80 | – | – | – |
| Foundry · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 18/204 | 8/211 | 0/116 | – | – |
| Twin · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 18/204 | 13/143 | 0/104 | – | – |
| Broker · P | 20/120 | 20/99 | 20/121 | 20/99 | 4/205 | 1/207 | 0/84 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 15/120 | 15/126 | 15/200 | 15/177 | 14/238 | 14/173 | 13/278 | 8/369 | 3/124 | 4/52 |
| Air | 15/100 | 15/175 | 15/201 | 15/190 | 15/197 | 15/200 | 14/336 | 12/342 | 6/133 | 6/82 |
| Glass | 15/130 | 15/150 | 15/226 | 15/269 | 15/218 | 15/230 | 14/143 | 12/100 | 5/92 | 6/18 |
| Yard | 15/120 | 15/208 | 15/227 | 15/163 | 14/336 | 14/206 | 13/347 | 7/298 | 4/141 | 4/103 |
| Sun | 15/65 | 13/203 | 13/253 | 13/174 | 12/169 | 11/241 | 9/293 | 3/290 | 0/50 | – |
| Plate | 15/145 | 15/132 | 15/164 | 15/248 | 15/255 | 15/234 | 14/67 | 10/72 | 9/116 | 7/37 |
| Legacy · P | 15/120 | 15/72 | 15/87 | 15/183 | 12/150 | 9/154 | 0/87 | – | – | – |
| Foundry · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 14/205 | 5/213 | 0/113 | – | – |
| Twin · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 14/205 | 6/144 | 0/97 | – | – |
| Broker · P | 15/120 | 13/99 | 13/123 | 13/103 | 0/155 | – | – | – | – | – |

### Limekiln Cut

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 20/132 | 20/148 | 20/257 | 20/223 | 20/279 | 19/292 | 18/297 | 17/265 | 16/114 | 17/120 |
| Pier | 20/102 | 19/225 | 19/219 | 19/220 | 19/276 | 18/357 | 17/309 | 16/281 | 15/150 | 16/69 |
| Latch | 20/102 | 20/161 | 20/220 | 20/191 | 20/202 | 19/273 | 18/105 | 17/223 | 16/101 | 16/123 |
| High | 20/152 | 20/162 | 20/206 | 20/257 | 20/268 | 19/275 | 18/286 | 17/258 | 16/68 | 17/13 |
| Bus | 20/67 | 20/191 | 20/274 | 20/215 | 20/256 | 19/330 | 18/256 | 17/241 | 16/65 | 17/89 |
| Prism | 20/147 | 20/136 | 20/201 | 20/257 | 20/268 | 19/285 | 18/119 | 17/91 | 16/73 | 17/152 |
| Needle · P | 20/157 | 20/167 | 20/208 | 20/197 | 20/268 | 20/181 | 20/160 | 20/214 | 20/282 | 20/231 |
| Brake · P | 20/102 | 20/136 | 20/236 | 20/269 | 20/195 | 20/183 | 20/217 | 20/286 | 20/197 | 20/298 |
| Blast · P | 20/102 | 20/232 | 20/208 | 20/191 | 20/253 | 20/280 | 20/154 | 20/244 | 20/307 | 20/244 |
| Chain · P | 20/132 | 20/148 | 20/233 | 20/181 | 20/243 | 20/220 | 20/304 | 20/261 | 20/201 | 20/308 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 19/131 | 19/135 | 19/265 | 19/243 | 18/299 | 17/192 | 16/317 | 15/285 | 14/146 | 14/45 |
| Pier | 20/102 | 17/223 | 17/223 | 17/224 | 16/286 | 15/184 | 14/295 | 13/279 | 9/148 | 8/95 |
| Latch | 20/102 | 20/167 | 20/232 | 20/215 | 19/232 | 18/203 | 17/91 | 16/46 | 13/94 | 14/16 |
| High | 20/152 | 20/162 | 20/200 | 20/257 | 19/268 | 18/281 | 14/313 | 13/285 | 12/95 | 13/64 |
| Bus | 20/67 | 19/190 | 19/273 | 19/214 | 18/255 | 17/323 | 13/234 | 12/348 | 7/135 | 8/57 |
| Prism | 20/147 | 20/154 | 20/219 | 20/287 | 19/298 | 18/291 | 9/93 | 7/185 | 5/155 | 6/118 |
| Needle · P | 20/157 | 20/107 | 20/185 | 20/164 | 20/268 | 17/224 | 0/143 | – | – | – |
| Brake · P | 20/102 | 20/82 | 20/95 | 17/186 | 14/175 | 14/134 | 0/83 | – | – | – |
| Blast · P | 20/102 | 20/172 | 20/135 | 20/164 | 9/263 | 9/222 | 0/125 | – | – | – |
| Chain · P | 19/131 | 19/81 | 19/94 | 19/103 | 18/206 | 10/207 | 0/97 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 14/131 | 14/153 | 14/171 | 14/264 | 13/338 | 12/249 | 11/356 | 10/219 | 9/94 | 5/112 |
| Pier | 15/102 | 12/247 | 12/247 | 12/248 | 11/195 | 10/226 | 9/199 | 8/291 | 4/172 | 3/38 |
| Latch | 15/102 | 15/161 | 15/226 | 15/198 | 14/215 | 13/209 | 12/122 | 11/108 | 10/108 | 11/147 |
| High | 15/152 | 15/162 | 15/206 | 15/275 | 14/181 | 13/208 | 3/277 | 2/249 | 1/71 | 2/52 |
| Bus | 15/67 | 14/214 | 14/195 | 14/274 | 13/223 | 12/252 | 8/243 | 7/357 | 5/113 | 6/102 |
| Prism | 15/147 | 15/148 | 15/225 | 15/287 | 14/316 | 13/189 | 0/142 | – | – | – |
| Needle · P | 15/157 | 15/107 | 15/185 | 15/164 | 15/268 | 12/224 | 0/129 | – | – | – |
| Brake · P | 15/102 | 15/82 | 15/95 | 3/180 | 0/97 | – | – | – | – | – |
| Blast · P | 15/102 | 15/172 | 15/135 | 15/164 | 0/232 | – | – | – | – | – |
| Chain · P | 14/131 | 14/81 | 14/94 | 14/103 | 3/202 | 0/122 | – | – | – | – |

### Salt Exchange

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 20/107 | 20/169 | 20/245 | 20/239 | 20/346 | 20/302 | 20/324 | 19/321 | 18/90 | 18/116 |
| Cargo | 20/62 | 20/213 | 20/201 | 20/257 | 20/224 | 20/240 | 20/288 | 19/299 | 18/202 | 19/73 |
| Ballast | 20/97 | 20/183 | 20/273 | 20/164 | 20/241 | 19/247 | 18/279 | 17/332 | 16/193 | 17/84 |
| Points | 20/97 | 20/177 | 20/237 | 20/215 | 20/218 | 20/332 | 18/312 | 17/348 | 16/175 | 16/127 |
| Press | 20/97 | 20/177 | 20/237 | 20/215 | 20/218 | 20/332 | 19/313 | 18/351 | 17/59 | 18/47 |
| Ray | 20/127 | 20/272 | 20/226 | 20/277 | 20/304 | 19/254 | 18/268 | 17/279 | 16/151 | 17/46 |
| Mirror · P | 20/62 | 20/189 | 20/255 | 20/167 | 20/208 | 20/272 | 20/270 | 20/271 | 12/186 | 12/284 |
| Turnout · P | 20/97 | 20/153 | 20/153 | 20/278 | 20/202 | 20/233 | 20/317 | 20/258 | 18/199 | 0/206 |
| Siding · P | 20/97 | 20/159 | 20/201 | 20/185 | 20/180 | 20/175 | 20/171 | 20/259 | 20/199 | 0/179 |
| Flint · P | 20/127 | 20/248 | 20/166 | 20/205 | 20/178 | 20/337 | 20/227 | 20/188 | 6/182 | 6/279 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 19/106 | 19/186 | 19/274 | 19/187 | 19/270 | 18/373 | 17/281 | 16/227 | 8/190 | 8/90 |
| Cargo | 20/62 | 20/207 | 20/195 | 20/251 | 20/224 | 20/240 | 19/258 | 18/331 | 17/187 | 6/58 |
| Ballast | 20/97 | 20/177 | 20/255 | 20/257 | 19/229 | 18/241 | 17/249 | 16/296 | 11/171 | 9/62 |
| Points | 20/97 | 20/183 | 20/243 | 20/227 | 20/224 | 20/320 | 16/293 | 15/331 | 14/57 | 15/79 |
| Press | 20/97 | 20/183 | 20/243 | 20/227 | 20/224 | 17/317 | 14/268 | 11/304 | 10/145 | 11/22 |
| Ray | 20/127 | 20/272 | 20/220 | 20/277 | 19/310 | 18/236 | 16/243 | 13/362 | 9/76 | 9/78 |
| Mirror · P | 20/62 | 20/129 | 20/123 | 20/86 | 17/184 | 0/137 | – | – | – | – |
| Turnout · P | 20/97 | 20/99 | 20/178 | 20/146 | 14/239 | 11/175 | 1/170 | 0/79 | – | – |
| Siding · P | 20/97 | 20/99 | 20/178 | 20/146 | 9/236 | 9/176 | 0/41 | – | – | – |
| Flint · P | 20/127 | 20/194 | 20/138 | 20/111 | 20/99 | 6/190 | 5/115 | 0/138 | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 14/106 | 14/210 | 13/333 | 13/216 | 13/299 | 12/229 | 11/340 | 10/316 | 8/82 | 8/100 |
| Cargo | 15/62 | 15/225 | 15/231 | 15/311 | 14/302 | 14/248 | 13/259 | 12/283 | 6/137 | 1/70 |
| Ballast | 15/97 | 15/195 | 15/291 | 15/206 | 14/301 | 13/246 | 12/235 | 11/398 | 10/100 | 0/152 |
| Points | 15/97 | 15/201 | 15/285 | 15/188 | 15/320 | 11/300 | 9/355 | 8/373 | 7/150 | 8/133 |
| Press | 15/97 | 15/201 | 15/285 | 15/188 | 15/320 | 12/283 | 11/335 | 10/365 | 9/132 | 10/101 |
| Ray | 15/127 | 12/272 | 12/244 | 12/325 | 11/382 | 10/247 | 8/375 | 7/428 | 6/148 | 8/66 |
| Mirror · P | 15/62 | 15/129 | 15/123 | 15/86 | 6/181 | 0/83 | – | – | – | – |
| Turnout · P | 15/97 | 15/99 | 15/178 | 15/146 | 6/236 | 0/111 | – | – | – | – |
| Siding · P | 15/97 | 15/99 | 15/178 | 15/146 | 5/237 | 0/140 | – | – | – | – |
| Flint · P | 15/127 | 15/194 | 15/138 | 15/111 | 14/98 | 0/117 | – | – | – | – |

### Low Tide Works

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lock | 20/113 | 20/207 | 20/270 | 20/178 | 20/224 | 20/326 | 20/300 | 19/241 | 18/141 | 19/94 |
| Jetty | 20/78 | 20/249 | 20/222 | 20/283 | 20/219 | 20/247 | 19/248 | 18/306 | 17/134 | 18/68 |
| Cable | 20/133 | 20/252 | 20/236 | 20/247 | 20/262 | 19/233 | 18/367 | 17/259 | 16/126 | 17/78 |
| Sluice | 20/113 | 20/207 | 20/270 | 20/166 | 20/257 | 20/253 | 20/237 | 14/217 | 13/112 | 14/52 |
| Beacon | 20/158 | 20/203 | 20/272 | 20/328 | 20/332 | 20/228 | 20/185 | 19/165 | 15/82 | 16/50 |
| Relay | 20/98 | 20/278 | 20/305 | 20/187 | 20/233 | 20/327 | 20/283 | 18/247 | 16/89 | 17/155 |
| Lee · P | 20/113 | 20/189 | 20/234 | 20/247 | 20/152 | 20/254 | 20/186 | 20/196 | 18/181 | 0/245 |
| Ferry · P | 20/78 | 20/225 | 20/180 | 20/241 | 20/251 | 20/354 | 20/220 | 18/315 | 0/249 | – |
| Quay · P | 20/113 | 20/189 | 20/234 | 20/235 | 20/203 | 20/313 | 20/280 | 15/179 | 10/182 | 10/300 |
| Skiff · P | 20/158 | 20/173 | 20/224 | 20/280 | 20/242 | 20/258 | 20/230 | 20/254 | 0/159 | – |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lock | 20/113 | 20/207 | 20/270 | 20/178 | 20/230 | 20/344 | 19/342 | 17/315 | 10/99 | 8/162 |
| Jetty | 20/78 | 20/252 | 20/231 | 20/292 | 20/240 | 19/274 | 18/266 | 16/316 | 8/143 | 9/80 |
| Cable | 20/133 | 20/246 | 20/224 | 20/229 | 19/244 | 18/221 | 17/382 | 16/268 | 15/135 | 10/73 |
| Sluice | 20/113 | 20/207 | 20/270 | 20/166 | 20/257 | 20/253 | 19/231 | 13/281 | 12/76 | 7/112 |
| Beacon | 20/158 | 20/194 | 20/263 | 20/325 | 20/347 | 20/249 | 19/95 | 13/199 | 12/101 | 13/57 |
| Relay | 20/98 | 20/284 | 20/305 | 20/187 | 20/239 | 19/330 | 15/283 | 11/230 | 4/153 | 5/133 |
| Lee · P | 20/113 | 20/123 | 20/96 | 20/190 | 20/134 | 20/128 | 0/112 | – | – | – |
| Ferry · P | 20/78 | 20/153 | 20/156 | 20/130 | 20/134 | 20/233 | 0/122 | – | – | – |
| Quay · P | 20/113 | 20/123 | 20/96 | 20/190 | 20/134 | 20/128 | 8/144 | 0/86 | – | – |
| Skiff · P | 20/158 | 20/98 | 20/186 | 15/155 | 15/154 | 0/188 | – | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lock | 15/113 | 15/207 | 15/288 | 15/196 | 15/248 | 15/221 | 14/342 | 12/297 | 3/37 | 2/89 |
| Jetty | 15/78 | 15/270 | 15/261 | 15/187 | 15/264 | 14/280 | 7/275 | 3/317 | 0/144 | – |
| Cable | 15/133 | 15/265 | 15/262 | 15/286 | 14/233 | 13/282 | 12/341 | 11/268 | 6/96 | 7/49 |
| Sluice | 15/113 | 15/207 | 15/288 | 15/184 | 15/208 | 15/289 | 12/293 | 6/273 | 3/46 | 4/103 |
| Beacon | 15/158 | 15/191 | 15/260 | 15/316 | 15/356 | 15/258 | 14/98 | 11/235 | 10/161 | 11/123 |
| Relay | 15/98 | 13/270 | 13/297 | 13/179 | 13/225 | 13/316 | 12/272 | 7/276 | 0/133 | – |
| Lee · P | 15/113 | 15/123 | 15/96 | 15/190 | 15/134 | 15/128 | 0/89 | – | – | – |
| Ferry · P | 15/78 | 15/153 | 15/156 | 15/130 | 15/134 | 15/233 | 0/118 | – | – | – |
| Quay · P | 15/113 | 15/123 | 15/96 | 15/190 | 15/134 | 15/128 | 0/66 | – | – | – |
| Skiff · P | 15/158 | 15/98 | 15/186 | 10/155 | 10/154 | 0/174 | – | – | – | – |
