# Dustline · 1.2 RC1

The water main runs through every stop. Its flanges, two-tone valve seals, enamel numbers and replacement panels now turn up on the crews’ machinery too. A Runner wears a reflective work coat. The same cream tank with a worn water band travels the road, lies overturned at a jam and hangs from the yard crane.

**Gameplay is unchanged.** The candidate keeps the 1.1 checkpoint, wave schedules, targeting, damage, upgrade choices, economy and map geometry. All 12 matched Linux scene and preset combinations had lower mean and 95th-percentile frame times. **No physical Mac has been tested.**

![Dustline, convoy 01-47 beside the water main](review/menu12.png)

[Controls and Mac checklist](README.md) · [Previous balance report](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.1-rc1/REVIEW.md) · [Check counts](review/Checks12.csv) · [1.1 frames](review/Frames.csv) · [1.2 frames](review/Frames12.csv)

## The first proof

[The first push](https://github.com/rempemat-eng/Dystopian-Tower-Defense/commit/cae6645) was confined to a style study at Deadwater Pass. The two upper crops use the same staged traffic, four tower positions and camera at the crossing. The racks below them show the original pilot models. The production sheets further down include the subsequent wear, moving parts and clearance fixes.

![Deadwater crossing, five Ratchet variants and three vehicles](review/Style.png)

## Four stops in play

These are 1920 × 1080 High captures at the same points in four Standard replays. The left frame in each pair comes from the tagged 1.1 review. The right frame comes from the rebuilt 1.2 export. The gameplay camera is at fit. Open either image to inspect the full frame.

### Deadwater Pass

Tow, wave 8, Breaker yard. The low western light throws the pump and towers across the sand. On the crossing, look for repairs over the old asphalt, tar seams across the wheel paths and dust collecting against the paint. The pale tank band helps pick Bowsers out of the queue.

| 1.1 · Before | 1.2 · After |
|---|---|
| ![Old Deadwater Pass](review/Pass.png) | ![Deadwater Pass at the crossing](review/Pass12.png) |

### Limekiln Cut

Lift, wave 9, Night freight. Blue-hour chalk has a green-grey cast. Kiln mouths, work lamps and rust carry the warmth. The tipper’s trail stays close to the bend so its lock-breaking stretch can be read against the road.

| 1.1 · Before | 1.2 · After |
|---|---|
| ![Old Limekiln Cut](review/Cut.png) | ![Limekiln Cut at the scales](review/Cut12.png) |

### Salt Exchange

Points, wave 10, No free track. The brightest stop keeps the pale morning salt and dusty rose pans. The gate lamps, yellow pad numbers and crane stand out against stained sleepers, washed steel and longitudinal scuffs at the crossings.

| 1.1 · Before | 1.2 · After |
|---|---|
| ![Old Salt Exchange](review/Exchange.png) | ![Salt Exchange at the freight line](review/Exchange12.png) |

### Low Tide Works

Lock, wave 9, Green water. The quay and the water use different greens. The dry upper deck has a continuous warm rim. Below it, silt, corroded supports and broken foam lines mark the flood boundary. Moving work lights pick out the edge of the pump halls.

| 1.1 · Before | 1.2 · After |
|---|---|
| ![Old Low Tide Works](review/Works.png) | ![Low Tide Works near the flyover](review/Works12.png) |

## Sharpness at 100 percent

Left is 1.1 and right is 1.2 throughout. Each half is a direct 540 × 360 pixel crop at identical coordinates. The dock samples are 540 × 118. View the original image at actual size to avoid browser scaling.

The colour pass takes saturation out of the surface, darkens the midtones and keeps cool iron in shadow. The ink pass on Medium and High catches smaller changes on the dark side of edges. It uses the adjacent physical texel, with a finer 40-step paint ramp. Low skips the two neighbour samples. All presets keep native world and UI resolution, nearest sampling and a whole-pixel grain cell. Dust and rain are local, with no screen-wide fog, bloom or depth blur.

**Deadwater Pass** · centre crossing

![Pass before and after](review/Pixel-Pass.png)

**Limekiln Cut** · clay shoulder and weighbridge

![Cut before and after](review/Pixel-Cut.png)

**Salt Exchange** · rail gate and pad edges

![Exchange before and after](review/Pixel-Exchange.png)

**Low Tide Works** · road above the flood

![Works before and after](review/Pixel-Works.png)

**Dock** · Ratchet and Spark gap

![Dock before and after](review/Pixel-HUD.png)

## The depot

The five columns show stock, the first branch at levels two and three, then the second branch at levels two and three. The two sheets use the game’s own 3D assemblies under a fixed inspection light. The game also uses those meshes for placement and guide portraits.

![All six towers, each with stock, two branches and two capstones](review/Depot.png)

| Tower | What to look for |
|---|---|
| Ratchet | A belt box, a patched mount and a ring of ballast sacks. Redline adds a rotary drum that coasts after a shot. Double clutch gets paired side wheels. The sky branch carries salvaged listening dishes. |
| Spark gap | A louvred generator and porcelain insulators. One path bridges the terminals with a bus bar. The other builds up a heavier bank of coils and cabling. |
| Stovepipe | A short pipe on a braced foot. A widening collar and wheel distinguish the blast branch from the long sight and survey fittings on the other side. |
| Tow hook | A wheeled recovery chassis with a winch and a suspended hook. One branch gains scrap bins and a sorting rack. The other carries a red hydraulic arm and shear. |
| Burning glass | A searchlight cradle on uneven steel legs. One branch gathers mirror offcuts around the housing. The other adds a shutter and two auxiliary lamps. |
| Axle counter | A signal head on sleepers with track contacts. A mechanical dial marks the weighing branch. Insulated return cable loops around the other capstone. |

## The convoy

![All thirteen vehicles, including the four final machines](review/Convoy.png)

The Runner’s panniers, the Buggy’s repaired pickup body and the Bowser’s banded tank set the shared scale. The Picker has an open recovery boom, the Glider a patched fabric wing and the Auger a tracked drill chassis. The next row shows the tipper, flatbed and amphibious tender. The last row carries the Pass pump truck, the kiln’s rake, the yard lifting gear and the tug’s cable drums.

The mobile parts share eight baked poses where a separate wheel or propeller draw would be expensive. Their pose follows distance or motor time. A stationary neighbour and the guide retain their own pose. More detailed machines keep their working hinges, beds, signal arms and gates.

## Impacts and sound

Short tracers, brass, soot, contact sparks, shutter glints, road grit and vented steam replace the long luminous trails. The winch line takes up slack and recoils. Arc discharges briefly connect the targets. The pool still limits secondary effects in crowds. Hooked loads, warnings and the actual traffic stay in front of the incidental effects.

The two 12-second mono reels play the game’s isolated samples in the same order. Listen for the case landing after the first Ratchet shot, the rotary clutch immediately after the upgrade, and the winch catching under load. The music is unchanged.

- [1.1 sound reel](review/Yard-11.wav)
- [1.2 sound reel](review/Yard.wav)

Build → Ratchet → upgrade → rotary → Spark gap → Stovepipe → Tow hook → Burning glass → Axle counter → shunt → crush → kill → salvage → Spillway.

## Interface and legibility

Barlow Condensed stays in place. Dark painted steel, enamel edges, stamped numerals and short hazard-yellow controls tie the screens together. The warm harbour ending stays intact. The field guide now draws an inspected model through a dedicated native camera only when the entry or its physical size changes.

| Placement and HUD | The water main |
|---|---|
| ![Onboarding at the Pass](review/hud12.png) | ![Campaign route](review/route12.png) |

| Workshop | Settings |
|---|---|
| ![Workshop and fittings](review/shop12.png) | ![Graphics and controls](review/settings12.png) |

| Vehicle guide | Branch detail |
|---|---|
| ![Bowser field guide entry](review/guide12.png) | ![Ratchet branch guide, both upgrade levels](review/redline12.png) |

Colour-blind markers keep the labels and the direction arrows. A solid flag identifies a boss or leak. Unaffordable prices have a slash. Range boundaries use an additional stroke. Health bars keep a dark backing and cues use shapes as well as hue. The checks cover contrast pairs, camera extremes, crowding and placement. The pictures below show the actual alternative markers at 3×.

| Exchange | Works |
|---|---|
| ![Alternative indicators on Salt Exchange](review/Exchange-Safe12.png) | ![Lead and Glider flags on the Works](review/Works-Safe12.png) |

**Low at fit** keeps the road and tower boundaries readable through contact shadows and local contrast. It omits the directional shadow map and the fine ink outlines.

| Pass and Exchange | Cut and Works |
|---|---|
| ![Pass on Low](review/Pass12-Low.png) | ![Cut on Low](review/Cut12-Low.png) |
| ![Exchange on Low](review/Exchange12-Low.png) | ![Works on Low](review/Works12-Low.png) |

## Performance

On the same Linux software renderer the mean across the four stops fell from **124.62 to 113.78 ms** on High, **42.50 to 36.67 ms** on Medium and **41.27 to 35.88 ms** on Low. Every scene had a lower mean and 95th percentile in this sample. The smallest difference, Medium at the Works, could fall within normal run-to-run variation.

Each timing cell shows **mean / 95th percentile in ms**. Calls and primitives are per-frame averages from Godot. Lower is better. The first column includes wave number and peak simultaneous vehicles.

| Stop · wave · peak | Preset | 1.1 ms | 1.2 ms | Mean change | Calls | Triangles & other primitives |
|---|---|---:|---:|---:|---:|---:|
| Deadwater Pass · 8 · 32 | High | 123.54 / 140.5 | 112.51 / 128.6 | -8.9% | 449 → 383 | 263.8k → 252.5k |
| Limekiln Cut · 9 · 25 | High | 129.14 / 145.3 | 120.16 / 136.3 | -7.0% | 422 → 381 | 271.9k → 240.2k |
| Salt Exchange · 10 · 22 | High | 133.76 / 152.7 | 127.32 / 144.7 | -4.8% | 408 → 370 | 268.8k → 253.1k |
| Low Tide Works · 9 · 24 | High | 112.04 / 136.3 | 95.14 / 107.5 | -15.1% | 437 → 380 | 250.5k → 239.0k |
| Deadwater Pass · 8 · 32 | Medium | 46.87 / 57.4 | 34.93 / 41.7 | -25.5% | 354 → 274 | 83.4k → 46.8k |
| Limekiln Cut · 9 · 25 | Medium | 42.53 / 54.3 | 37.49 / 44.3 | -11.9% | 341 → 301 | 53.8k → 46.3k |
| Salt Exchange · 10 · 22 | Medium | 40.80 / 50.2 | 35.98 / 46.8 | -11.8% | 339 → 301 | 49.4k → 41.9k |
| Low Tide Works · 9 · 24 | Medium | 39.79 / 44.9 | 38.26 / 44.4 | -3.8% | 362 → 306 | 53.6k → 43.5k |
| Deadwater Pass · 8 · 32 | Low | 43.19 / 50.1 | 32.45 / 36.4 | -24.9% | 352 → 272 | 82.8k → 46.2k |
| Limekiln Cut · 9 · 25 | Low | 41.46 / 50.6 | 39.27 / 46.6 | -5.3% | 340 → 300 | 53.2k → 45.7k |
| Salt Exchange · 10 · 22 | Low | 37.40 / 43.3 | 34.79 / 39.4 | -7.0% | 339 → 301 | 48.6k → 41.1k |
| Low Tide Works · 9 · 24 | Low | 43.03 / 57.5 | 37.02 / 44.0 | -14.0% | 360 → 305 | 53.0k → 42.9k |

**Method.** Godot 4.7.2 Compatibility, Linux, AMD EPYC 9V74, Mesa 25.0.7 llvmpipe, LLVM 19.1.7, 1280 × 720 at fit. Automatic reduction was off. The [live profiler](test/performance.gd) recorded 120 F3 intervals per map and preset with three simulation ticks per frame. For this comparison the export harness reused 1.1’s peak tick and wave selections and replayed the defence up to each window. Every one of the 1,440 ticks and vehicle counts matched the [1.1 baseline](review/Frames.csv) in the [new trace](review/Frames12.csv). The only subsequent game edit moved the rider clear of the title prompt. The timing pass covers gameplay.

**Where work came out.** Indexed joints share vertices within each painted face. A full set of thirty tower states fell from 38,202 to 30,397 triangles. Each vehicle fits its own previous geometry and surface budgets. The static terrain batches fell from 64,061 to 57,053 triangles on the Pass, 94,204 to 78,115 at the Cut, 98,200 to 88,822 at the Exchange and 85,546 to 80,318 at the Works. On shadowless presets, fixed Pass props share the terrain’s colour and depth captures. Moving mechanisms and water stay live. Moving the camera restores live geometry. High retains full directional shadows. The renderer’s shadow-call counter always reported zero and was excluded from the comparisons.

## Verification and limits

- **12,926 checks across 64 headless suites passed**, followed by clean startup. The [standard runner](test/check.sh) suites were distributed over four workers. [Counts by suite](review/Checks12.csv) include the new vehicle envelopes, pose sharing, rotary animation, audio transients, cable timing, readability and guide rendering checks.
- **98 graphical stage checks and 12 adaptive display checks passed.** The sampled live and cached images at 1280 × 720, 1920 × 1080 and 2560 × 1440 differed by over 10% at most eight sampled pixels per view. The 2× playback test stepped down after 3.61 s and 3.19 s while retaining native resolution and the same run.
- **Corrections during review.** Disabling specular response across the scene hid repairs on dark asphalt. Restoring the matte surface response brought back the road patches. The carrier’s reversed fleet number now reads 01-47. The Glider’s rear stay ends at its fabric seam. The title prompt clears the Runner at 90%, 100% and 115%. The final equipment plate includes the entire tallest mirror assembly.
- **Scope.** The simulation, traffic rules, save handling and defence scripts match the 1.1 tag. Three map definitions changed only in their palette lines. The standard balance, transfer and hostile-input suites ran. The optional 120-run matrix and long checkpoint races remain the [1.1 results](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.1-rc1/REVIEW.md).
- **Mac.** Both universal binary slices, signed pages, Retina flag, licenses and pack passed the exporter’s checks. The packed game completed 90 headless frames under Linux. The test ZIP is ad hoc signed and lacks Apple notarization. Gatekeeper, Mac frame pacing, real speakers, trackpad behaviour and Retina presentation still require the [five-minute hardware check](README.md).

The main visual compromise remains scale. At fit, the Picker and the rear of a Buggy can blend into a bumper-to-bumper train at the Cut. Small repairs read best at 1.75× or closer. The common road markings and soft-ground stripes still look very similar across the four sites. The branch silhouettes are strongest on Ratchet and Burning glass. The difference between the two level-two Tow hooks is subtler. The audio reels isolate timing, so they cannot establish how a busy fight sounds on laptop speakers. Even Low exceeded 20 ms per frame on this CPU renderer, and sustained zoomed performance was outside this measurement.
