# Dustline · 1.0 RC1

**Candidate for Mac testing.** The four stops and forty waves are intact. The biggest improvement is on shadowless presets. The biggest unknown is how a Mac actually presents frames, particularly on a Retina display. This build has had no physical Mac run or first-time player session.

![The Works at peak traffic, Low at 100% UI](review/Works-Low.png)

## Performance

I replayed the same four Standard orders on the same Linux host with the same 1280 × 720 output, 60 FPS limit, dummy audio, Godot 4.7.2 Standard, Compatibility and Mesa 25.0.7 llvmpipe on an AMD EPYC 9V74. Each column uses 120 consecutive presentation intervals from the F3 clock per stop. The numbers are **mean / 95th percentile, in milliseconds**, lower is better. These are software-rendered frame intervals. They include presentation and simulation work, with no claim to predict Apple hardware.

| Stop | 0.8 | High | Medium | Low |
|---|---|---|---|---|
| Deadwater Pass | 135.4 / 155.5 | 130.3 / 165.5 | 45.4 / 66.4 | 35.8 / 47.6 |
| Limekiln Cut | 153.3 / 207.2 | 119.7 / 131.3 | 46.5 / 59.8 | 40.9 / 64.4 |
| Salt Exchange | 119.8 / 141.5 | 110.8 / 124.4 | 32.7 / 41.8 | 26.9 / 32.4 |
| Low Tide Works | 108.4 / 142.3 | 103.2 / 123.2 | 40.8 / 47.7 | 40.8 / 53.4 |

Mean draw calls and thousands of primitives per frame

| Stop | 0.8 | High | Medium | Low |
|---|---|---|---|---|
| Deadwater Pass | 716 / 240.9k | 350 / 240.6k | 291 / 63.0k | 290 / 62.5k |
| Limekiln Cut | 1308 / 225.6k | 418 / 225.3k | 344 / 52.6k | 339 / 52.0k |
| Salt Exchange | 651 / 177.6k | 332 / 177.4k | 287 / 31.6k | 286 / 30.8k |
| Low Tide Works | 788 / 193.6k | 449 / 193.0k | 367 / 49.1k | 366 / 48.5k |

[All 1,920 intervals and rendering counters](review/Frames.csv) · [Profiler](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.0-rc1/test/performance.gd)

**Reproduction.** The before pack is 2b06f5a, the after pack is 5b63cf9. That is the last build with all the rendering and HUD work and the original waves. Using those two versions keeps the content fixed. The balance pass later changed the Pass and Salt finales. The release screenshots below use the revised waves. The profiler uses the same script for both packs, with the test driver outside the exported bundle. Run the new profiler with `--matched`, auto disabled and tier 2, 1 or 0. Each presentation advances three simulation ticks, six simulated seconds per window. The scanner looks at every tick in all ten waves, preferring the later wave in a tie. It chose wave ten on all four roads. The order, wave endpoints, peak, simulation tick and live vehicle count matched across every row of the four captures. This isolates scene cost. A fixed-step sample cannot measure missed inputs or actual real-time play at 2×.

| Stop | Order | Simulation window | Peak vehicles |
|---|---|---|---|
| Pass | Tow | 70.15–76.10 s | 16 |
| Cut | Lift | 73.35–79.30 s | 16 |
| Exchange | Points | 75.50–81.45 s | 13 |
| Works | Lock | 80.00–85.95 s | 21 |

Across equally weighted scenes, the mean interval fell from **129.3 ms to 116.0 ms on High, 41.3 ms on Medium and 36.1 ms on Low**. The average draw count at the Cut dropped from 1308 to 418 on High. The largest practical saving came from switching off live shadows and caching terrain. Even Low misses the 20 ms target on this software renderer. High still carries most of the original geometry.

There were regressions in the tails. On High, the Pass's 95th percentile rose from 155.5 to 165.5 ms. Low and Medium tied to one decimal place at the Works and Low had a worse 95th percentile there and at the Cut. Dropping resolution cannot remove the fixed cost of live traffic, the HUD or weather. Low is a fallback, with no guarantee of a speedup on every board.

### What actually changed

- High renders 1280 × 720 with optional live directional shadows, ink edges and heat shimmer. Medium renders 960 × 540 with ink edges. Low uses 768 × 432 and a single scene sample. All use the same 1280 × 720 canvas for HUD, indicators and hit testing.
- Shadowless worlds capture the static opaque colour and depth once per map and resolution. Dynamic traffic, wet banks, cranes and weather keep rendering. Contact shadows share one instanced draw. High with live shadows still renders the moving shadows against live terrain.
- The first pass on the Cut still averaged **991 calls on High**. Its fan was drawing three polygons for every chalk puff. The revised fan submits the cloud geometry together. In a separate 18-deposit comparison, the fan layer fell from 810 calls to 19 with zero differing pixels. The full terrain-cache comparison sampled 196,704 pixels across twelve map and resolution pairs. Seventeen differed by over 10% in a colour channel.
- The HUD retains plate meshes, compares changed values and caches dispatch counts. Stationary range previews reuse their canvas drawings. Effect storage, receipt positions and spill geometry are reused. Per-frame budgets are **16 / 32 / 56** active effects and **32 / 88 / 180** optional particles from Low to High. Gameplay warnings come directly from live state. Short-lived cosmetic effects can be displaced.
- Automatic mode reduces one level after three consecutive one-second windows averaging above 20 ms during live waves. Pauses, practice, build time and suspension do not build up a reduction. Clicking a preset retries it and restarting restores the saved ceiling. The graphical [fallback test](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.0-rc1/test/adaptive_test.gd) deliberately delayed frames on a live 2× Works run. Medium engaged after 3.375 s and Low 3.191 s later. A Settings click restored High. Those induced delays are excluded from the timing table.

**Limits of the counters.** The Compatibility shadow draw counter returned zero even for a shadowed board. The CSV preserves that reading. I verified the light and viewport settings directly and used aggregate draw and primitive counts. Static memory is a snapshot. It cannot establish an allocation rate. The pool and buffer tests check reuse and bounds. One capture per tier is poor evidence for tiny differences or rare hitches.

### Mac renderer decision

Keep **Compatibility** for RC1. This orthographic scene needs one directional light, vertex colours, a simple post-process and reliable viewport depth. Godot's OpenGL path covers a wide range of Intel Macs and runs on Apple silicon. macOS OpenGL is deprecated. The Apple driver and older Intel integrated graphics are both risks, especially for the cached depth texture.

**Mobile** is the most promising alternative on Apple silicon. It can use Godot's RenderingDevice and Metal on supported hardware. A switch needs tests of attachment formats, colour conversion, reverse depth and canvas blending on both Mac families. **Forward+** brings more demanding lighting and compute features that this game barely uses. No cross-renderer Mac timing exists. The choice keeps the tested path and limits this release's risk. A hardware comparison should start with Compatibility and Mobile on the same late convoy.

## Controls and readability

Equipment stays below the depot counters. Crew and the local fan, crane or pump show their keys and state. Water repair joins that row in wave seven. The centre deadline shows the boss first, then the nearest hook or rebuild, then the surge or next bank. Inspect or aim at a numbered bank for local timing. The Spillway keeps its position beside dispatch. Pause shows the star or challenge objective and an explicit description of what Continue restores.

The Pass lesson explains a jam bonus. The Works now teaches a second Ratchet covering two approaches. That opening held full water in all three modes. The crew is available from setup. Manual salvage progress occupies its slot on the Pass challenge. The route, workshop, guide, ending and title carry their own navigation hints.

## Difficulty and replay evidence

The Stovepipe can still lob over solid scenery. Its blast radius and both capstones' area halve on blocked shots, keeping the direct hit. A 2.4 m radius becomes 1.2 m, or 3.6 m becomes 1.8 m with Bell mouth. Stripes mark cover. Chalk is a separate targeting rule.

The Pass eases wave nine and puts a longer tail behind the Toll collector. Salt sends extra escorts in the final train. Quarry Relief retains 61% of local Standard health for six waves, then rises through 70%, 79%, 88% and 97%. It previously gave four passive wins with full water. It now gives three wins and one loss. The active orders spend water even when a spill may be unnecessary.

| Stop | Mode | Active /6 | Passive /4 | Water¹ | Median scrap¹ | Max scrap¹ |
|---|---|---|---|---|---|---|
| Deadwater Pass | Relief | 6 | 2 | 19.3 | 101.5 | 128 |
| Deadwater Pass | Standard | 6 | 0 | 9.8 | 87.5 | 123 |
| Deadwater Pass | Drought | 5 | 0 | 5.8 | 34 | 106 |
| Limekiln Cut | Relief | 6 | 3 | 15.5 | 104.5 | 137 |
| Limekiln Cut | Standard | 6 | 0 | 10.5 | 60.5 | 118 |
| Limekiln Cut | Drought | 5 | 0 | 5.4 | 102 | 147 |
| Salt Exchange | Relief | 6 | 2 | 17.7 | 68.0 | 123 |
| Salt Exchange | Standard | 6 | 0 | 9.7 | 68.0 | 86 |
| Salt Exchange | Drought | 5 | 0 | 6.8 | 107 | 142 |
| Low Tide Works | Relief | 6 | 1 | 16.8 | 73.0 | 155 |
| Low Tide Works | Standard | 6 | 0 | 8.7 | 96.0 | 162 |
| Low Tide Works | Drought | 4 | 0 | 6 | 96.0 | 123 |

¹ Mean water and scrap statistics use winning active runs. Median Standard water falls **11.5 → 10.5 → 9 → 8.5** along the route. The mean Pass-to-Cut gap shrank from 2.17 to 0.67 water. The Sun order at the Pass still ends on three. Relief and Drought means do not fall consistently. The six orders differ by stop and cannot stand in for the same human playing the campaign.

Each increase in wave number now raises total incoming health in every mode. The meaningful check is how often the same Standard defences actually leak. Of 18 opportunities per three-wave group, the number with a leak rose from **0 to 12** at the Pass, **3 to 6** at the Cut, **4 to 7** at Salt and **1 to 11** at the Works from waves 5–7 to 8–10.

**The curve is still uneven within the last three waves.** The table counts vehicles, so a single fatal boss can matter more than several riders. The last column replays the same orders with only the final Spillway withheld. All 24 pairs match through wave nine and at the opening bank of wave ten. To reproduce the control, use the Standard active orders in [the matrix](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.0-rc1/test/matrix_test.gd) and set the [driver](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.0-rc1/test/defense.gd) flag `use_spills` to false only for wave ten.

| Stop | Wave 9 leaks | Wave 10 leaks | Standard wins without final spill |
|---|---:|---:|---:|
| Pass | 20, down from 29 | 1 | 0/6 |
| Cut | 8 | 1 | 6/6 |
| Exchange | 7 | 9 | 5/6 |
| Works | 11 | 6 | 6/6 |

The Toll collector escaped in all six no-spill controls. At the Cut a well-aimed fan still removes much of the finale's pressure. At the Works **all six builds actually kept more water** without the scripted final spill. It is possible to waste a spill or break a useful jam. This test isolates the decision to spend at the driver's chosen time, without proving which interaction caused each leak. I kept this limitation visible instead of rating every final train as harder.

[Per-build outcomes](review/Runs.csv) · [1,089 wave records](review/Waves.csv) · [Drought controls](review/Controls.csv) · [24 paired finals](review/FinalSpill.csv) · [2× challenge outcomes](review/Speed.csv)

## Quality checks

The [default command](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.0-rc1/test/check.sh) passed **9,889 assertions in 58 suites**, then startup. Additional checks passed across 120 regular campaigns (396 assertions), 72 Drought comparisons (188), four Standard challenge clears (8), twelve speed comparisons (268), live and cached terrain (80 graphical assertions, including the 68 in the default run) and adaptive presentation (12). No destructive player-save tests were run against a real profile.

The speed suite reloaded from disk 108 times. All 120 wave states matched the 1× controls. Eleven challenge runs won. Salt's Ballast line lost Drought wave ten at both speeds. The Pass challenge finished Standard with 33 hand collections and 12 water.

### Hostile play and save recovery

The supported resume point is the last build phase. Pausing preserves a live wave, while leaving for the title and choosing Continue rolls back to dispatch. The tests use a disposable JSON file in Godot's user folder and send mouse and keyboard events to the same scene used for play.

| Reproduction | Cause and correction |
| --- | --- |
| Hold a Ratchet card, switch to Stovepipe with 3 and release on a valid site. | The drag flag survived the change of purchase. Cancelling or replacing the selection now ends the drag. |
| Drag a tower over Skip in the first lesson. | The release went through the ordinary click handler and recorded completion. A placement release no longer activates Skip or purchases through a HUD button. |
| Double-click a refit before redraw. | The first branch and its capstone occupy the same space and use the same action. The dock now verifies the level actually shown before accepting a price. |
| Double-click depot repairs with several water missing. | Each purchase immediately increased the charge even while the old price remained visible. A second pointer purchase waits for the new offer to be drawn. |
| Arm a tower and spend its scrap on water with J. | The preview checked geometry, then reported a spacing error when the purchase failed. An unaffordable selection now clears on a successful repair. |
| Press Enter on a migrated player's title. | Older profiles have stars and no intro flag. The keyboard and title now use the same test for first launch, so both enter Campaign. |
| Remove run fields from a current JSON file. | Old migration defaults could change a mode, restore a used free spill, reset a fan bearing, drop a reel order or move a load between grades. Current saves require those fields. Damaged Continue data is isolated from preferences and records. |
| Record one escaped Tender with only one lost water. | The loader compared a vehicle count to a water total. It now uses the Tender's actual two-water damage and accounts for repairs. |

The short suite covers launch and sell spam, rebuilding during combat, focus loss mid-drag, pauses and preference saves mid-hook, mid-tow, on the first flooded tick, during a Drought telegraph and at every map's practice decision. These checks visit Campaign from the title and directly from Pause, change the selected stop and mode, then restore the original run through Continue. All twelve combinations of challenge and difficulty run the opening at 2× against a 1× control.

The longer speed check runs each challenge plan in each mode, reloads the checkpoint from disk between waves, and compares saved state and the run summary after every wave against an uninterrupted 1× simulation with the same orders. Godot's JSON round trip changed a braking total by seven quadrillionths of a second. Braking time is compared to the nearest nanosecond, while awards, water, damage, scrap and all other counters must match exactly. Run it using `godot --headless -s test/speed_test.gd` or set `FULL_SPEED=1` with `bash test/check.sh`. Both suites use synthetic frame intervals. They exercise the game and save path and do not measure rendering speed or physical trackpad behavior.

### Further faults and regression coverage

| Fault | Cause and correction | Check |
|---|---|---|
| Some wreck value marks did not match payment | Four equal increments were drawn after the economy changed to six diminishing steps. The marks now follow 24, 30, 33, 36, 39 and 42. | Effect pool |
| Free Spillway feedback was missing | A generic filter dropped zero-value receipts before it could draw FREE. Spills now bypass it. | Effect pool on all tiers |
| Drought help omitted the opening penalty on three machines | Local hints returned first. The opening equipment check now takes priority. | HUD warnings |
| The flatbed drill claimed all salvage was blocked | Its text described a global lock where only one load is reserved. Guide and drill name the affected load. | Recovery and field guide |
| A cached manifest counted the wrong board during practice | A lesson replaced the live game between redraws. Counts now consult the current board and exclude the drill actor. | Shell and HUD cache |
| A pause immediately after launch could leave a live viewport drawing | The previous visibility flag could still describe the title. Title and new-run transitions now synchronise it explicitly. | Graphics |
| A first depth-cache prototype occluded objects incorrectly | Colour conversion disturbed encoded depth. The final shader reserves rounding room in each channel. | World cache across all twelve pairs |

Test maintenance also caught two stale assumptions. The pre-award save fixture must identify itself as version 1, while the current format rejects a missing reel field. The revised Pass has 470 vehicles instead of 468. The stress check still counts all distinct vehicles, checks spacing, reconciles income and enforces 12–15 minutes.

## Cold review

The [independent desk review and RC response](AUDIT.md) retain all 89 incoming scores and ten ranked concerns. Overall **3/5**. The strongest work is the harbour, connected infrastructure and readable rescue choices. The most conspicuous weaknesses are the shared Glider schedule, repeated Drought opener, wave-nine spikes and hand-pickup quota. Short labels and effects still crowd the tightest groups. No fresh human playtest, listening session or Mac run justifies revising those scores upward.

## Release

The universal ZIP contains ad hoc signed x86_64 and arm64 binaries. The verifier checked 21,117 Intel and 20,084 ARM code pages, bundle hashes, metadata, Retina support, licenses and game data. The extracted pack completed 90 headless frames and rendered the captures below on Linux. The app has a numeric 1.0.0 bundle version. The title, source version and tag identify RC1. No Developer ID or Apple notarization. See the [Mac test checklist](README.md).

`Dustline-1.0-rc1-macOS.zip` SHA-256
`5619a5877a72f3abec0223d2b9256acf8abf479b3f5778df3b8d465f08467dc8`

## Screenshots

These are in-engine 1280 × 720 captures from the release pack. Each triplet shows the same instant with **Low at 100% UI, Medium at 115%, High at 90%**. The three Settings captures keep 100% UI. Try the small vehicle badges, road edges, tower bases and bank numbers when judging Low.

### Settings

![Settings · High](review/Settings-High.png)

![Settings · Medium](review/Settings-Medium.png)

![Settings · Low](review/Settings-Low.png)

### Deadwater Pass

![Pass · Low](review/Pass-Low.png)

![Pass · Medium](review/Pass-Medium.png)

![Pass · High](review/Pass-High.png)

### Limekiln Cut

![Cut · Low](review/Cut-Low.png)

![Cut · Medium](review/Cut-Medium.png)

![Cut · High](review/Cut-High.png)

### Salt Exchange

![Exchange · Low](review/Exchange-Low.png)

![Exchange · Medium](review/Exchange-Medium.png)

![Exchange · High](review/Exchange-High.png)

### Low Tide Works

The Low view opens this report.

![Works · Medium](review/Works-Medium.png)

![Works · High](review/Works-High.png)

### Pause and navigation

![Pause](review/Pause.png)

![Title](review/Title.png)

![Survey](review/Survey.png)

## All campaign orders

Each cell gives remaining water / scrap. P marks the passive orders. A dash follows a defeat. Active drivers issue orders at quarter-second intervals. The recorded bank includes that wave's income before the next purchases.

### Deadwater Pass

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/140 | 20/141 | 20/180 | 20/226 | 20/243 | 20/264 | 20/316 | 20/174 | 20/128 |
| Air | 20/100 | 20/169 | 20/195 | 20/166 | 20/161 | 20/287 | 20/306 | 20/272 | 20/213 | 20/86 |
| Glass | 20/130 | 20/150 | 20/226 | 20/275 | 20/224 | 20/230 | 20/113 | 20/48 | 19/145 | 19/94 |
| Yard | 20/120 | 20/207 | 20/223 | 20/155 | 20/308 | 20/166 | 20/287 | 20/302 | 19/193 | 19/64 |
| Sun | 20/65 | 20/211 | 20/141 | 20/182 | 20/207 | 20/279 | 20/351 | 19/317 | 18/80 | 19/109 |
| Plate | 20/145 | 20/150 | 20/188 | 20/224 | 20/219 | 20/222 | 20/214 | 20/143 | 19/226 | 19/117 |
| Legacy · P | 20/120 | 20/140 | 20/208 | 20/204 | 20/209 | 20/279 | 20/256 | 19/271 | 19/230 | 19/242 |
| Foundry · P | 20/155 | 20/169 | 20/195 | 20/188 | 20/231 | 20/245 | 20/333 | 14/223 | 2/241 | 0/113 |
| Twin · P | 20/155 | 20/169 | 20/195 | 20/188 | 20/161 | 20/230 | 20/340 | 20/294 | 18/274 | 18/243 |
| Broker · P | 20/120 | 20/147 | 20/227 | 20/263 | 20/268 | 20/237 | 20/335 | 14/315 | 2/213 | 0/70 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/125 | 20/198 | 20/174 | 20/228 | 20/257 | 19/302 | 17/257 | 12/93 | 12/92 |
| Air | 20/100 | 20/175 | 20/201 | 20/178 | 20/167 | 20/272 | 19/288 | 17/264 | 12/161 | 12/52 |
| Glass | 20/130 | 20/132 | 20/202 | 20/245 | 20/182 | 20/176 | 19/59 | 15/93 | 8/72 | 8/118 |
| Yard | 20/120 | 20/216 | 20/234 | 20/169 | 20/152 | 20/193 | 19/303 | 15/333 | 11/67 | 11/123 |
| Sun | 20/65 | 20/214 | 20/144 | 20/185 | 19/198 | 18/276 | 17/312 | 13/298 | 2/66 | 3/83 |
| Plate | 20/145 | 20/132 | 20/158 | 20/200 | 20/183 | 20/353 | 19/178 | 14/97 | 13/198 | 13/35 |
| Legacy · P | 20/120 | 20/71 | 20/85 | 19/178 | 16/143 | 13/145 | 0/80 | – | – | – |
| Foundry · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 18/204 | 8/211 | 0/116 | – | – |
| Twin · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 18/204 | 13/143 | 0/104 | – | – |
| Broker · P | 20/120 | 20/99 | 20/121 | 20/99 | 4/205 | 1/207 | 0/84 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 15/120 | 15/126 | 15/200 | 15/177 | 14/238 | 14/173 | 13/278 | 8/369 | 3/128 | 4/106 |
| Air | 15/100 | 15/175 | 15/201 | 15/190 | 15/197 | 15/200 | 14/336 | 12/342 | 7/72 | 8/11 |
| Glass | 15/130 | 15/150 | 15/226 | 15/269 | 15/218 | 15/230 | 14/143 | 12/100 | 6/88 | 4/11 |
| Yard | 15/120 | 15/208 | 15/227 | 15/163 | 14/336 | 14/206 | 13/347 | 7/298 | 5/148 | 6/34 |
| Sun | 15/65 | 13/203 | 13/253 | 13/174 | 12/169 | 11/241 | 9/293 | 3/290 | 0/47 | – |
| Plate | 15/145 | 15/132 | 15/164 | 15/248 | 15/255 | 15/234 | 14/67 | 10/72 | 9/110 | 7/37 |
| Legacy · P | 15/120 | 15/72 | 15/87 | 15/183 | 12/150 | 9/154 | 0/87 | – | – | – |
| Foundry · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 14/205 | 5/213 | 0/113 | – | – |
| Twin · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 14/205 | 6/144 | 0/97 | – | – |
| Broker · P | 15/120 | 13/99 | 13/123 | 13/103 | 0/155 | – | – | – | – | – |

### Limekiln Cut

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 20/132 | 20/148 | 20/257 | 20/223 | 20/279 | 19/292 | 18/279 | 17/238 | 16/87 | 17/51 |
| Pier | 20/102 | 19/225 | 19/219 | 19/220 | 19/276 | 18/357 | 17/327 | 16/299 | 12/162 | 11/121 |
| Latch | 20/102 | 20/161 | 20/220 | 20/191 | 20/202 | 19/273 | 18/105 | 17/212 | 14/89 | 15/29 |
| High | 20/152 | 20/162 | 20/206 | 20/257 | 20/268 | 19/275 | 18/274 | 17/246 | 16/191 | 16/108 |
| Bus | 20/67 | 20/191 | 20/274 | 20/215 | 20/256 | 19/330 | 18/256 | 17/241 | 16/77 | 17/101 |
| Prism | 20/147 | 20/136 | 20/201 | 20/257 | 20/268 | 19/285 | 18/101 | 17/112 | 16/82 | 17/137 |
| Needle · P | 20/157 | 20/167 | 20/208 | 20/197 | 20/268 | 20/181 | 20/160 | 20/214 | 20/306 | 20/273 |
| Brake · P | 20/102 | 20/136 | 20/236 | 20/269 | 20/195 | 20/183 | 20/193 | 20/280 | 20/155 | 14/253 |
| Blast · P | 20/102 | 20/232 | 20/208 | 20/191 | 20/253 | 20/280 | 20/178 | 20/268 | 17/343 | 17/274 |
| Chain · P | 20/132 | 20/148 | 20/233 | 20/181 | 20/243 | 20/220 | 20/286 | 20/231 | 20/195 | 0/176 |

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
| Fuse | 20/107 | 20/169 | 20/245 | 20/239 | 20/346 | 20/302 | 20/324 | 19/321 | 18/90 | 18/123 |
| Cargo | 20/62 | 20/213 | 20/201 | 20/257 | 20/224 | 20/240 | 20/288 | 19/299 | 18/202 | 19/80 |
| Ballast | 20/97 | 20/183 | 20/273 | 20/164 | 20/241 | 19/247 | 18/279 | 17/332 | 16/193 | 17/91 |
| Points | 20/97 | 20/177 | 20/237 | 20/215 | 20/218 | 20/332 | 18/312 | 17/348 | 16/175 | 17/11 |
| Press | 20/97 | 20/177 | 20/237 | 20/215 | 20/218 | 20/332 | 19/313 | 18/351 | 17/59 | 18/56 |
| Ray | 20/127 | 20/272 | 20/226 | 20/277 | 20/304 | 19/254 | 18/268 | 17/279 | 16/151 | 17/53 |
| Mirror · P | 20/62 | 20/189 | 20/255 | 20/167 | 20/208 | 20/272 | 20/270 | 20/271 | 12/186 | 12/291 |
| Turnout · P | 20/97 | 20/153 | 20/153 | 20/278 | 20/202 | 20/233 | 20/317 | 20/258 | 18/199 | 0/206 |
| Siding · P | 20/97 | 20/159 | 20/201 | 20/185 | 20/180 | 20/175 | 20/171 | 20/259 | 20/199 | 0/179 |
| Flint · P | 20/127 | 20/248 | 20/166 | 20/205 | 20/178 | 20/337 | 20/227 | 20/188 | 6/182 | 6/286 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 19/106 | 19/186 | 19/274 | 19/187 | 19/270 | 18/373 | 17/281 | 16/227 | 8/190 | 8/12 |
| Cargo | 20/62 | 20/207 | 20/195 | 20/251 | 20/224 | 20/240 | 19/258 | 18/331 | 17/187 | 6/67 |
| Ballast | 20/97 | 20/177 | 20/255 | 20/257 | 19/229 | 18/241 | 17/249 | 16/296 | 11/171 | 9/69 |
| Points | 20/97 | 20/183 | 20/243 | 20/227 | 20/224 | 20/320 | 16/293 | 15/331 | 14/57 | 15/86 |
| Press | 20/97 | 20/183 | 20/243 | 20/227 | 20/224 | 17/317 | 14/268 | 11/304 | 10/145 | 11/29 |
| Ray | 20/127 | 20/272 | 20/220 | 20/277 | 19/310 | 18/236 | 16/243 | 13/362 | 9/76 | 9/85 |
| Mirror · P | 20/62 | 20/129 | 20/123 | 20/86 | 17/184 | 0/137 | – | – | – | – |
| Turnout · P | 20/97 | 20/99 | 20/178 | 20/146 | 14/239 | 11/175 | 1/170 | 0/79 | – | – |
| Siding · P | 20/97 | 20/99 | 20/178 | 20/146 | 9/236 | 9/176 | 0/41 | – | – | – |
| Flint · P | 20/127 | 20/194 | 20/138 | 20/111 | 20/99 | 6/190 | 5/115 | 0/138 | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 14/106 | 14/210 | 13/333 | 13/216 | 13/299 | 12/229 | 11/340 | 10/316 | 8/82 | 8/107 |
| Cargo | 15/62 | 15/225 | 15/231 | 15/311 | 14/302 | 14/248 | 13/259 | 12/283 | 6/137 | 1/79 |
| Ballast | 15/97 | 15/195 | 15/291 | 15/206 | 14/301 | 13/246 | 12/235 | 11/398 | 10/100 | 0/154 |
| Points | 15/97 | 15/201 | 15/285 | 15/188 | 15/320 | 11/300 | 9/355 | 8/373 | 7/150 | 8/142 |
| Press | 15/97 | 15/201 | 15/285 | 15/188 | 15/320 | 12/283 | 11/335 | 10/365 | 9/132 | 10/110 |
| Ray | 15/127 | 12/272 | 12/244 | 12/325 | 11/382 | 10/247 | 8/375 | 7/428 | 6/148 | 7/72 |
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
