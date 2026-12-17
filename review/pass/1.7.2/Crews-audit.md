# Crew audit · 1.7.2

The checks cover the 19 active crews, each at Issue, II, III, L1–L3 and R1–R3. The folders and older scripts use Q for left and E for right. Stop block and Shift bell stay archived. This report separates measured simulation results, sampled poses and visual evidence.

[Watch both final fittings of each crew](Reels.md) · [Read the High frame samples](Frames.md) · [Compare the plate settings](README.md) · [Inspect the purchase ledger](Ledger.md)

## Scope

* **171 field configurations** through live installation, both branches and sale. Card arithmetic was repeated for the untrained crew, each rank and both perk choices. [Cards](../../../test/frontier/line/field_cards_test.gd) and [transactions](../../../test/frontier/line/crew_lifecycle_test.gd).
* **1,197 target trials** cover seven target states per fitting. Separate probes check obstructions, thresholds, upcoming hits, spells and special cases. These include adversarial states which ordinary waves may avoid.
* **48 reference runs** pair each stop's two campaign players and challenge order at 1× and 2×. Reserve, spend, work, pressure, salvage and outcome match across clock speeds. [Raw campaign rows](Shifts.json), [other orders](Orders.json) and [trained reruns](Trained.json).

## Reading a post from the road

The tab beside each department shield shows the fitting in use this shift. I, II and III are shared, then the left path runs L1 to L3 and the right path R1 to R3. A rubbed brass rim marks a finished post. The stripes beneath the shield still show permanent training. In Settings, **Post stage tags** offers Always, On hover and Off.

The Deadwater check bought all nine fittings at legal sites with a test budget. It went straight to wave 18 and let the campaign convoy run for 21.28 seconds. The six native 1920 × 1080 captures freeze the same exchange of fire with 14 vehicles on the road. Only zoom and tag visibility change.

| Zoom | Always | Hover on the L3 mortar | Off |
|---|---|---|---|
| 100% | [All nine](Tags/Busy100-Always.png) | [One](Tags/Busy100-Hover.png) | [None](Tags/Busy100-Off.png) |
| 165% | [All nine](Tags/Busy165-Always.png) | [One](Tags/Busy165-Hover.png) | [None](Tags/Busy165-Off.png) |

[The same posts before dispatch](Tags/Plate165-Always.png) show the lettering against the sill without smoke. The black edging brings the 18-pixel face to 20 pixels at 1080p. The zoom and the number of letters no longer change the dimensions. All nine anchors cleared on leaving the stop.

### Why the numbers moved

The early version followed two different corners of the model. Road comb could also turn that corner away from the player. A second fallback dropped the plate below the base if its preferred edge was busy. These combined to make the same fitting appear in different places.

All 19 jobs now carry the same bolted foot with a forward-facing department casting. The metal tab touches the right seam. Its size follows screen density only. The shutter, the road direction and the aim of the working part cannot move the tag. A higher-priority receipt can temporarily suppress a tab instead of moving it. On Dry Dock 12, a moving deck can hide the shield itself. The paired glyph and stage then rise together to the visible edge of the lift.

The [shield check](../../../test/frontier/line/shield_test.gd) exercised 171 mounted stages in 7,290 projection cases, including 12 Road comb headings, three camera tilts, three zooms and three pixel densities. Checks include facing, the mount footprint, one rank strip per trained post and seam alignment within half a native pixel. A valid projection does not guarantee a clear view through every passing truck.

[Early Fit](Tags/Prior100.png) · [Revised Fit](Tags/Busy100-Always.png) · [Early Play](Tags/Prior165.png) · [Revised Play](Tags/Busy165-Always.png)

Subtracting each Off frame from the corresponding Always frame gives nine distinct 26 × 20 pixel regions at 100% and the same nine sizes at 165%. On hover only one region changes in each pair. All the captures use 1920 × 1080. The plate follows the display's pixel density on a higher-resolution screen.

[Dry Dock before](Tags/BeforeLift.png) · [Seven finished posts after](Tags/Maxed.png). This is Oilskins, wave 21, 43.1 seconds in. The setup uses a test budget for five actual purchases per post and three, two and one permanent ranks on Checkweigher, Mooring post and Long sight. Initially the R3 looked like a number on the lift. Projecting the bounds of the entire lift moved it too far, over the dial. The final projection follows the far steel lip. The dial and seven numbers are clear. The fixed rail still masks part of the physical Mooring post stencil beside L3 at this angle.

## All crew mounts

Read each row from Issue to III, then L1 through L3 and R1 through R3. The [sheet renderer](../../../test/frontier/line/shield_gallery.gd) places the fitted game models on an inspection floor. Blade crew faces up the sheet to keep the long bar in its column. Training varies from zero to three stripes for comparison. Each image uses the live projection and tag drawing code at 1920 × 1080. Use the Deadwater and Dry Dock frames above to judge them in traffic.

| Posts | Fit | Play |
|---|---|---|
| Ratchet, Gun nest, Long sight | [100%](Mounts/Mount-01-100.png) | [165%](Mounts/Mount-01-165.png) |
| Stovepipe, Cloudburst, Bottle rack, Pitch pot | [100%](Mounts/Mount-02-100.png) | [165%](Mounts/Mount-02-165.png) |
| Road comb, Tow hook, Standpipe | [100%](Mounts/Mount-03-100.png) | [165%](Mounts/Mount-03-165.png) |
| Blade crew, Line gang, Gritter | [100%](Mounts/Mount-04-100.png) | [165%](Mounts/Mount-04-165.png) |
| Rag picker, Checkweigher, Stand scale | [100%](Mounts/Mount-05-100.png) | [165%](Mounts/Mount-05-165.png) |
| Mooring post, Night watch, Condenser | [100%](Mounts/Mount-06-100.png) | [165%](Mounts/Mount-06-165.png) |

### What the workshop now quotes

The letter is the side of the fitted mechanism. I, II and III are shared. LEFT · Q leads to L1, L2 and L3. RIGHT · E leads to R1, R2 and R3. U fits another part on the same path. The refit, selected post, receipt and Victory leader use the same fitting name. The Victory ledger previously lost the exact step when it copied a post, even if the post was sold. It now carries the step separately from crew training.

A preview uses the same trained terms the purchase installs. It gives base hit, cycles per second and range, followed by a measure of the mechanism. Gun nest lists gun count × hit and the cycle of each gun. A support job without an opening hit shows its working rate and reach. The signed comparison is a rounded change from the installed equipment. Rates show up to three decimal places, reach up to four.

| Cards checked | Detail or condition |
| --- | --- |
| Ratchet, Gun nest, Long sight | Rounds per burst, number of independent gunners, first three hits while holding a target. Burst breaks and switches can reduce throughput. |
| Stovepipe, Pitch pot, Cloudburst, Bottle rack | Blast radius and cover, spray and burn time, flock size and radius, plates per hit. The mortar's untrained radius halves over cover. |
| Road comb, Tow hook, Standpipe | Passes per strip, heavy and light brake time, trained winch duration and braking, push distance and splash. A blocked road can prevent a push. |
| Line gang, Gritter, Checkweigher, Stand scale, Mooring post | Ordinary brake sizes and times, including the extra half second when trained. Local objectives can replace the ordinary action, for example cutting a Ropewalk cart. |
| Blade crew, Rag picker, Night watch, Condenser | Plate count and wind-up, mark time, lamp bonus and duration, rinse and brake times. Felt and drays receive a stronger lamp bonus. |

The test bought each crew on its home stop at each of nine states with no training, each of three ranks and both trained perk choices. It compared the quote with the installed post, receipt, best-crew ledger, sale and narrowest card widths. **1,026 combinations, 31,241 checks, no failures** in the local Godot export template. The first layout run exposed overflow in long fitted names and weighted Road comb text. Enlarged controls now give the name the full line, and the strip uses a compact pass count.

This checks the purchased terms and display. It does not promise a fixed damage rate against moving targets. Armour, jams, marked targets, cover, gaps, escorts and reloads still matter. Timing is sampled on the simulation clock. The short card describes the main effect, with conditional bonuses on hover. It does not enumerate every possible combination of simultaneous effects.

## Ground, air and the gate

The later four boards used a plain radius even where buildings stopped a shot. The first four also clipped ground and aircraft reach indiscriminately. Both use one [survey](../../../src/field_radius.gd). The ground arc stops at cover, with a second broken section for air when a crew has both kinds of reach. Stovepipe retains an over-wall lob, a smaller blast in cover and a blind centre. The hatch marks the penalty. Road comb surveys strip deployment distance. A vehicle still has to pass over the strip.

The [survey test](../../../test/frontier/line/field_radius_test.gd) inverted 191,520 projected rays for placement and installed fittings at Fit, Play and close, cycling through the three tilts. Across 513 stage and training combinations, 27,534 rays met ground cover and 5,631 also checked an aircraft extension. All 235,008 assertions passed. The line joins 120 directions per circle. It is an aid to geometry. A rolling dray, active gate or truck under a deck still has to pass its individual visibility test.

The eastern settings previously waited for a return to the line, and the western stop's temporary profile could not persist the choice on direct quit. Both send the change straight to the host. [Saved preferences](../../../test/frontier/line/tag_mode_test.gd) checks 43 conditions including invalid options. A legacy save without this preference starts on Always.


## Fire orders and coverage

[Live fire test](../../../test/frontier/line/crew_fire_test.gd) · [Target selection](../../../src/combat.gd) · [Flight estimates](../../../src/dispatch_aim.gd)

The public campaign issued **19 crews × 9 purchased configurations** at their debut stops. Each post faced a Bowser, a Runner, a Glider, a Patch balloon, a floating Tender, a drilling Auger and a nearby Covered dray. Of 1,197 trials, 747 warranted a hit or service and 450 warranted holding fire. All matched. The count includes traps crossing a strip. A utility crew passed only when it applied the service. A damage crew had to remove health and account for it.

The columns count configurations that acted, out of nine. No vehicle had a breakaway plate. The Runner was in the lane, the aircraft in flight, the dray inside sentry reach and the road dry. A zero can reflect a job restriction rather than immunity. For example Cloudburst E3 can hit a shoulder rider, but never a Runner in the centre of the lane.

| Crew | Bowser | Runner | Glider | Balloon | Afloat | Digging | Dray | Important distinction |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| Ratchet | 9 | 9 | 9 | 9 | 9 | 9 | 9 | A second barrel needs its own valid target. |
| Stovepipe | 9 | 9 | 0 | 0 | 9 | 9 | 9 | Can lob over cover. E bypasses the drill shield. |
| Tow hook | 9 | 9 | 0 | 0 | 9 | 9 | 9 | Keeps a cable on a visible cab. |
| Road comb | 9 | 8 | 0 | 0 | 0 | 0 | 8 | E3 saves its teeth for one heavy vehicle. |
| Pitch pot | 9 | 9 | 0 | 0 | 9 | 9 | 9 | Direct damage and sustained burning are separate. |
| Cloudburst | 0 | 0 | 9 | 9 | 0 | 0 | 0 | E3 still picks aircraft before shoulder riders. |
| Gun nest | 9 | 9 | 1 | 1 | 9 | 9 | 9 | Only Q3 covers aircraft. |
| Long sight | 9 | 9 | 0 | 0 | 9 | 9 | 9 | A second, aligned cab must still be worth hitting. |
| Bottle rack | 9 | 9 | 0 | 0 | 9 | 9 | 9 | The saved shot also checks for an incoming kill. |
| Night watch | 9 | 9 | 9 | 9 | 9 | 9 | 9 | A lamp can reveal a distant dray, never through a wall. |
| Standpipe | 9 | 9 | 0 | 0 | 9 | 9 | 9 | A jet may hit a cab it cannot push. |
| Line gang | 9 | 0 | 0 | 0 | 9 | 9 | 9 | Needs a line, cart or substantial load. |
| Stand scale | 9 | 0 | 0 | 0 | 9 | 9 | 9 | Never reduces a load below one. |
| Blade crew | 9 | 9 | 0 | 0 | 0 | 9 | 9 | Cannot reach a raised deck or a boat. |
| Rag picker | 9 | 9 | 0 | 0 | 9 | 9 | 9 | An unarmoured cab can be exposed once. |
| Checkweigher | 9 | 0 | 0 | 0 | 9 | 9 | 9 | Brakes loads, with separate lift rules in the harbour. |
| Mooring post | 0 | 9 | 0 | 0 | 9 | 0 | 0 | Needs a rider, exposed shoulder or floats. |
| Condenser | 9 | 9 | 0 | 0 | 9 | 9 | 9 | Its cooling reaches actual gunner reload timers. |
| Gritter | 0 | 9 | 0 | 0 | 0 | 0 | 0 | Needs a fast or weaving cab on the road. |

### Corrections

- A stale vehicle, departed cab or sold post could still pass a direct call into a firing loop. Those calls now stop before consuming a shot, tooth or service. These were forced invalid states in the test. Normal traffic usually removes them first.
- A legal Tow hook hold on a drilling or floating cab was dropped on the next tick. Keeping and starting a hold now follow the same visibility and reach rules.
- Cloudburst could catch a second aircraft outside the advertised circle, including one entering a waiting burst. Both now respect the limit. Air fire clears ground cover. Low pass against a rider still needs a clear ground line.
- Pending lethal hits could still draw a second assignment. Long sight, Bottle rack, Blade crew and second service strokes now use the same commitment check. A saw rechecks the original cab at contact and does not chase another. Physical strip contacts and shell splash still apply.
- A new fitting bought in flight could change an earlier shell's shield penetration or braking. Those use the rig at launch. The forecast includes marks lasting until impact, the actual order of simultaneous hits against a plate and applicable training modifiers. The original post keeps its kill and support credit.
- A Condenser could visibly speed up a Gun nest reload indicator without moving the hands' actual clocks. Cooling now advances reloading hands and preserves the stagger before their first shots. The thaw line's automatic valve interruption also checks for a clear path.

### Verification and limits

Run `godot --headless -s test/frontier/line/crew_fire_test.gd`. All 5,825 assertions passed, including repeated purchases, exact range and just beyond, separate air and ground lines through an obstruction, the Works deck, sentry and lamp boundaries, committed shell kills, the cable, Thaw valve, and a paid Spillway extinguishing fire on the road without soaking aircraft or a drill. Seven companion tests for combat, air, jackets, sight, field perks, visiting crews and specialist watches passed another 4,461 assertions.

The matrix places each live post on legal ground, removes the free Ratchet, then controls vehicle positions and sight blockers to isolate a rule. The deck probe uses the real Works shielding function with fixed upper and lower heights. These are stationary firing tests, separate from campaign playthroughs and animation checks. A shell still lands at its committed point. A shove, late brake, new plate, crosswind, mark change or a moving target can invalidate an earlier estimate. This test does not exhaust every spatial arrangement or prove that an entire moving convoy always receives optimal fire.

## Buying, firing, selling and retrying

The lifecycle check takes all 19 active crews back to Deadwater Pass on a cleared route. It uses a legal site beside the road, an isolated target and a large test purse to make every refit affordable. The test covers Issue, II, III and both paths from the fork to the final refit. That makes 171 distinct posts. Each case runs once for a sale and replacement and again for a live upgrade or a refused sixth purchase. A second pass through III exercises the other choice at the fork.

| Fault reproduced | Cause | Change |
| --- | --- | --- |
| A Gun nest switched from III to E1 kept the old firing interval until its first heavier burst. | The post changed its displayed cooldown but all three gunner reloads and recoil clocks still counted in the old seconds. | Carry the completed fraction into each firing gunner's new cycle. An unused chair keeps its original stagger. |
| A Road comb bought during a gap could reset early on Q1 → Q2 and Q2 → Q3. | The strip counts elapsed recovery time separately from the main timer. | Rescale the elapsed reset clock on purchase. Do not add fresh teeth mid-wave. |

E3 on Road comb showed a potential mismatch. The five stored teeth are one rig. A single heavy crossing empties it and prevents the shove, and the HUD says “Heavy next”. The regression verifies the single use.

Each transaction runs with a trained crew and all three fitted spells ticking. The checks include branch exclusivity, a single 65% refund rounded down, replacement at the same site, no repeated refund, release of a sold winch, and cancellation of pending actions from a sold post. The linked pause menu blocks purchases, sales, spells and clock changes. Retry restores the exact pre-wave crew, scrap ledger, resource, actor IDs and spell availability.

A private signed route book tests training, switching a capstone, stamp refunds and reloading. A prior-edition order offers both benched crews. Migration preserves their records and blocks fresh purchases and training. The Regional Line saves orders and progression to disk. Retry holds the current wave's start in memory.

Reproduce with `godot --headless -s test/frontier/line/crew_lifecycle_test.gd`.

Godot 4.7.2 on Linux passed all 6,932 lifecycle checks across the 171 active field states. The separate field refit ledger passed all 18,275 checks on 189 poses, including the two archived crews. The signed training migration suite also passed.

## Release and contact

[Release checks](../../../test/frontier/line/origin_test.gd) · [Crew fire checks](../../../test/frontier/line/crew_fire_test.gd) · [Working wires](../../../src/haul_lines.gd)

The 19 active crews fired or worked at all nine paid stages on their actual debut maps. The test keeps the legal installation and uses one controlled target, offset slightly toward the verge. It checks that a shell lands at its plotted point and that a direct shot or mechanism names the right post and reaches the displayed vehicle. The 171 releases use 95 distinct mechanical assemblies, since the first three purchases share a carrier. The tests use the game's own effects records and rig transforms. A passing coordinate check alone does not prove that every effect is clear in a crowded frame.

| Crew | What the release follows | Finding and change |
|---|---|---|
| Ratchet | Raised receiver and rotating insert | A second shot from Side deck followed the first barrel. The other carriage now traverses toward its own assigned cab and supplies its own origin. |
| Long sight | Moving bipod and muzzle | A follow-through started at the centre of the road when a cab had shifted aside. It now follows that cab. The west wind sock and armour could block the bore. They now turn on the rear canopy support and side rails, with the stationary spotting glass and screens below the shot. |
| Stovepipe | Recoiling tube, committed ground point | At 20 fps the trail jumped from the recoiling tube to its rest pose after one frame. Projectiles now retain the measured launch offset until they land. A follow-up shell also keeps its plotted road point. |
| Cloudburst | One open barrel in each fan | The old centreline crossed empty air on the wide fan. All three muzzle positions now follow an actual outlet. Secondary flashes follow the first aircraft. |
| Bottle rack | Raised or paired launch rails | The old shared tip sat between the two long racks. Changed to a bottle exit on one rail. |
| Pitch pot | Moving burner | The stream follows the nozzle throughout its sweep. |
| Standpipe | One outlet of the rotating monitor | The twin tip came from between both outlets. Moved it to the lower nozzle. Spray reflected to riders follows both cabs' lateral offsets. |
| Night watch | Lamp glass and mirrored head | Re-measured the optical axes and gave the crossing pair two target directions. |
| Gun nest | Each hand's actual gun and flare | Removed the estimate of recoil at release in favour of that hand's posed muzzle. |
| Road comb | Wheel on the installed strip | Ground contact at the crossed strip, no airborne shot. |
| Tow hook | Cable between fairlead and load | Retained the two distinct drum exits on the twin refit. |
| Line gang | Sheave and near coupling | The live dispatch skipped the cable even though it was shown on the test stand. Reconnected it in both controllers, restored the second line on a twin pull and kept the transfer table responsible for a detached cart. |
| Mooring post | Head of the bollard and near coupling | Same missing action dispatch. The cable recovers after the stroke and releases a vanished load. |
| Blade crew | Cutting head at the selected cab | The sparks refer to the displaced vehicle surface. |
| Stand scale, Checkweigher, Rag picker, Gritter | Marks, stock and grit on the affected cab or tyre | Contact feedback now uses the lateral offset shown on the road. |
| Condenser | Vent to vehicle | Steam follows the cab's displayed position. |

Run `godot --headless -s test/frontier/line/origin_test.gd`. **4,542 checks passed**. The geometry test measures the primary outlets against the full and reduced mesh rims. It includes the gun seats, home and visiting wire releases, a two-load pull, a second-frame zoom and recoil, and an offset spray between two cabs. For Long sight the test additionally checks the field fittings' bounding boxes at all 360 integer bearings for each of nine stages, at Play and maximum zoom, with the target low on a level lane. That test does not sample every road slope, every camera projection or a mid-shot change of target. A tether uses a near-side envelope, not a deformable steel line colliding independently with every visual prop.

Long sight received a separate motion rerun after the vane and cheek changes. The first test found four fastener contacts with the existing canopy and canvas rails. The new brackets and studs meet the outside faces with a small fitting allowance. All 1,322 motion samples, 20,760 fitting pair checks and 56,144 operator pair checks then passed across all nine purchases. The focused field kit test passed 89 checks.

### What a player can see

- On the first Stovepipe recording the trail snapped back to the resting tube on the second frame. The projectile now saves its launch point on release, in local units, so the barrel can recoil and the view can zoom independently.
- Pitch pot initially drew equally spaced straight spokes and ignored wider training and jam bonuses. The release carries the real half-angle and the spray breaks into droplets out to the first obstruction. Standpipe has a pressure arc, white aerated water and splashes. The two ends stay on the outlet and the contact point. [Physical effects tests](../../../test/physical_fx_test.gd) passed 630 checks.
- A held target can still move after release. Traces can outlast a vehicle by the remaining fraction of a burst. The frozen point is the impact at release for a direct hit or the plotted landing point for a delayed shell. A cable under load follows its target.

### Release comparisons

These are crops of corresponding video frames at native size. Each page pairs the initial recording with its replacement.

| Subject | Correction |
|---|---|
| [Long sight](Release/sight.png) | The vane travels with the prone platform. The right shield clears the rifle at every measured bearing. |
| [Gun nest](Release/nest.png) | Each burst starts at the corresponding gunner’s current muzzle. |
| [Stovepipe](Release/mortar.png) | The shell tail remembers the mouth of the tube during recoil. |
| [Pitch pot](Release/pitch.png) | Ignition starts at the tip and the spray follows the trained sweep. |
| [Standpipe](Release/standpipe.png) | The arc meets the target with a splash. |
| [Line gang](Release/gang.png) | The line pays out from the working end. |
| [Mooring post](Release/capstan.png) | The cable joins the bollard and the load. The replacement dispatch uses tankers in front of the riders, so the traffic differs here. |

### Visual check of the final crew clips

I checked both refits for each of the 19 posts. L3 and R3 correspond to Q3 and E3 on the video slates. Frame numbers start at zero at 20 fps. I compared the release and follow-through at **14 → 20** and **94 → 100** (Cloudburst **6 → 12** and **86 → 92**). I also checked native crops where the flash, grip or launch point was hard to see. The first flash often appears one frame earlier.

| Crew | What the final recordings show |
|---|---|
| Ratchet | Both mounts turn towards the tanker. The right-hand gun flashes at 93. The rotary barrels move more clearly than their brief flash. |
| Gun nest | The flashes now follow the carried guns. Five gunners turn on L3 and three fire on R3. At 94 the rear flash projects close to the forward gunner's head. |
| Long sight | The windsock is behind the rifle on L3 and the R3 shield runs alongside it. Both muzzles now fire clear to the left at 13 and 93. The net still hides the grips. |
| Stovepipe | The shell starts at the tube at 13 and 93. The trail now follows the launch as the tube moves. The R3 arc still crosses the instruments in this view. |
| Pitch pot | The wide and narrow sprays start at the burner. The orange streams still look like straight spokes when paused. |
| Cloudburst | Both guns aim up and left at the Glider. The L3 flash is clear, while the R3 sight partly hides the barrels. |
| Bottle rack | Both rail banks point towards the tanker. A small flash is visible at a loaded rail at 13 and 93. The projectile is hard to follow against the dirt. |
| Road comb | The L3 strip stays across the lane as the bike passes. The R3 Bowser hides most of the contact point. |
| Tow hook | Both cables stay attached at the Bowser's nose. The high and low pulls are easy to tell apart. |
| Standpipe | Both jets start at visible outlets. At 93–94 the R3 stream clears the neighbouring nozzle. On L3 spray briefly outlasts the bike. |
| Line gang | Both hooks now fly out and tighten against the cab by 20 and 100. The cable passes in front of the operator in this view. The near hand appears slightly beyond the lever at release. |
| Gritter | Both operators lean towards the yellow control. Grit on the road is difficult to distinguish from the road surface. |
| Blade crew | Both heads reach the tanker, then lift clear by 20 and 100. The R3 boom hides most of the operator during the cut. |
| Rag picker | The operator leans towards the working rollers on both paths. The R3 scrap receipt is clearer than the stripping action. |
| Stand scale | Both operators lean towards the handles. The R3 receipt is clear, while the L3 effect on the tanker is subtle. |
| Checkweigher | The front dial and overhead gear distinguish the refits. Neither sample shows the precise instant the cab brakes. |
| Mooring post | Both hooks leave the raised mount and the lines tighten towards the rider. A passing Bowser obscures the L3 attachment at 20. |
| Night watch | The operator works below the lamp on L3 and dish on R3. The small mark on the cab reads more clearly than the beam in daylight. |
| Condenser | Both outlets send a faint row of steam puffs towards the cab at 15–17 and 95–97. The effect fades against the pale verge. |

These are sampled desert practice shots. They cannot establish clearance at every bearing, continuous finger contact or the regional interactions with carts, water and ice.

## Crew clearance and motion

All 19 active crews were exercised at Issue, II, III, Q1–Q3 and E1–E3. The post shield labels these paths L and R. Each post acquired a valid target, acted and completed recovery. The test drives the campaign's own attack and animation controllers against a stationary Bowser, bike or Glider. Road comb receives a truck crossing its strip. The Gun nest check waits for every gunner to complete a burst. Automatic controls must wait for a trigger and return to rest. The cuff, glove and operating lever must meet throughout the action.

## Findings and fixes

- **Pitch pot, Q3.** At 140° the turning burner touched the pourer's jacket. Moved the entire walkboard, supports and controls outward together so the pourer keeps both hands on the controls.
- **Blade crew.** Moving chain links caught the saddle tank at 340°. A second sweep with the arm retracted caught the tank on III and Q1–Q3 and the stored blades on E1–E3. The first lower tank cleared the mechanism but extended 1.312 road units from the base, past the 1.07 limit. Replaced it with a slim tank between the turning step and the outer edge of the pad, supported on two saddle legs. The spare discs sit lower in smaller cradles.
- **Gun nest, Q3.** After all five seats settled, a leaning gunner reached into the left work lamp at 190°. Both task lamps now sit higher on their conduit.

## Recorded checks

The live recorder sampled **21,807** poses across 171 builds. Each cycle includes rest, acquisition, release and recovery at 60 simulation ticks per second. For rotating heads, the separate traverse check sampled release every 5°. Gun nest was checked every 10° with its first three tracking frames and another frame after all seats acquired. Fixed stations have no independent gun traverse.

| Crew | Builds | Cycle poses | Traverse poses |
|---|---:|---:|---:|
| Ratchet | 9 | 295 | 648 |
| Road comb | 9 | 599 | 0 |
| Stovepipe | 9 | 852 | 648 |
| Tow hook | 9 | 484 | 0 |
| Pitch pot | 9 | 460 | 648 |
| Cloudburst | 9 | 471 | 648 |
| Long sight | 9 | 674 | 648 |
| Bottle rack | 9 | 1,360 | 648 |
| Night watch | 9 | 386 | 648 |
| Standpipe | 9 | 627 | 648 |
| Line gang | 9 | 988 | 0 |
| Stand scale | 9 | 882 | 0 |
| Rag picker | 9 | 904 | 0 |
| Checkweigher | 9 | 871 | 0 |
| Mooring post | 9 | 1,004 | 0 |
| Condenser | 9 | 730 | 0 |
| Gritter | 9 | 774 | 0 |
| Blade crew | 9 | 1,182 | 1,296 |
| Gun nest | 9 | 488 | 1,296 |

The interim mesh check used re-recorded poses for all 18 Blade crew and Gun nest builds alongside the 153 unchanged builds. It compared **415,499** fitting pairs and **2,394,476** operator pairs. No piercing contacts remained in this sample. As a negative control, a pre-fix five-gunner fixture reproduced its three known contacts.

After the footprint fix, all **1,587 field equipment checks** passed across 19 active and two archived crews, with the original 1.07 limit. A fresh Blade crew recording passed all nine configurations and 2,478 poses, including 130,489 fitting and 566,320 operator comparisons.

Run `godot --headless -s test/frontier/line/field_kit_test.gd` for the footprint and `bash test/survey/check.sh --all-stages` from the project root with Godot 4.7.2 and a C++17 compiler. To retest the three affected crews alone, append `pitch blade nest`. A failure lists crew, stage, local frame index, operator number, both parts and their intersection in post coordinates.

The test compares visible rigid triangles. It allows contact at mounting feet below 0.24 road units for fittings, matching hand grips on controls and coplanar contact. Operator checks cover the full height. Numbers count pairs per pose. The test samples discrete angles and time steps, so a clean run cannot rule out every intermediate contact, a part fully enclosed by another mesh or an overlap that only appears in camera projection.

### Final shield clearance

The first common casting cleared the desk and camera tests but ran into the Gritter and Mooring post operators’ boots. A shorter replacement still touched Gritter at 0.214 above the base. Tilting the plate towards the player keeps the stencil visible and the upper edge below 0.21. The new test enforces this limit and the original 1.07 footprint. This change applies to all 19 jobs.

The [last hosted sweep](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50097004650) recorded the whole set again after the Long sight and shield changes. **21,807 poses, 444,280 fitting pairs, 2,579,148 operator pairs, zero reported intersections.** The operator count includes comparisons with the separately mounted castings.
