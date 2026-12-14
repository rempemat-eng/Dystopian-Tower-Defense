# Dustline 0.4 · Deadwater Pass

**Review verdict · 3/5.** The strongest moment is a truck pushing a queue out of a blast zone just as a bike slips past. The weakest is watching the same six towers solve the entire road. That layout won with 20 water and 319 scrap despite ignoring every salvage and spill opportunity. I would keep testing this map before starting another.

[Full design audit](AUDIT.md) · [Campaign proposal](PLAN.md) · [One-page PDF](review/Plan.pdf) · [Controls](README.md)

![A tight queue around the first bend in wave eight](review/Convoy.png)

*Breaker yard, wave eight. Two purple Pickers are pinned between the tankers on the first bend. Look for the red brake lights. Each jammed vehicle takes 35% extra Stovepipe damage.*

## A · Three decisions on the road

**When should I take the scrap?** A Bowser wreck starts at 6 and gains 4 for each light ground vehicle that crosses it, up to 22. The next Bowser, Auger or Toll collector to run over an unclaimed wreck wipes out its value. Waiting earns more and slows some traffic, so reading the next few vehicles matters more than chasing a countdown.

**Where do I want a queue?** Riders slip onto the shoulder and a heavy can shove a slower queue through a bend. A jam increases blast damage, so a tight pack in the right place can pay off just before a truck pushes it out of range. After twelve seconds of lost progress a vehicle resists further slowing, though it still has to queue behind other traffic.

**Is the load worth a life?** Overdrive is gone. Once a wave, press B and choose a stretch of road to spend one water on a five-second spill, cutting tow lines, interrupting a ram and slowing ground traffic by 70% within four metres. You must keep your last water, and the interesting bet is whether one deliberate loss prevents a larger one.

### A theft you can interrupt

A Picker can only reach forward. It stops within 1.7 metres of a free wreck, sounds the winch and spends two simulated seconds attaching the line. Click the wreck while the bar fills to collect it. The same Picker only gets one attempt.

![Wave three with a Picker stopped at the six-scrap wreck, midway through attaching the winch](review/Picker.png)

Once the cable holds, the Picker tows at 45% of normal speed under ordinary conditions. The wreck is locked to the truck until the Picker dies, Cable shear severs the line or a spill washes it loose. All three preserve the payout. Escape loses the load. Intact wrecks settle at full value when the wave clears.

![The same Picker has attached its cable. The six-scrap badge is locked during towing](review/Tow.png)

*The captures are 0.8 simulated seconds apart, starting partway through the hook. At 2× speed even a full hook lasts just one real second.*

![An impact destroys an unclaimed wreck at the lake during Breaker yard](review/Salvage.png)

*The other risk. A heavy just crushed the wreck beside the pump. The smaller numbers came from kills and marks.*

### A truck that feeds on wrecks

The Toll collector has 540 base health against the Bowser’s 160. A jam or loose wreck up to seven metres ahead triggers a two-second warning, then a three-second rush. Each wreck it crushes restores four plates. Each plate absorbs a whole hit. Cashing out ahead of the truck denies armor, while holding the spill gives you a way to stop the rush.

![One second left on the Toll collector warning, with two wrecks ahead and the spillway ready](review/Boss.png)

*The toll road, wave ten. There is one second left to interrupt this ram. Both loose wrecks ahead are still worth six.*

### Five towers, ten commitments

Select a tower and press **T** to cycle first, last, strongest and weakest. Strength uses current health. Sky dish favors Gliders, Tow hook favors eligible marks, Cable shear favors working Pickers and Burning glass holds a lock. Priorities apply within these preferences. Changing priority clears the lock. Only Stovepipe misses Gliders. Augers now dive at three striped stretches of soft ground instead of on a timer.

| Tower | Path A and its level three | Path B and its level three |
|---|---|---|
| Ratchet | Redline cycles 25% faster. Double clutch repeats every fourth shot if the target survives. | Sky dish reaches farther and doubles damage against Gliders. Downwash hits surface traffic below a Glider kill. |
| Spark gap | Twin posts trades slow strength for a second hit. Bus bar jumps to a third distinct target. | Cold start holds a single vehicle longer. Black ice spreads a slow from a jammed target. |
| Stovepipe | Bell mouth widens the blast. Rumble strip slows survivors across the blast area. | Peep sight doubles direct damage and halves splash. Core drill exposes buried Augers to all towers for 1.5 seconds. |
| Tow hook | Parts bin doubles mark income on eligible kills. Sorting tray marks a second vehicle. | Vice grip holds ground traffic. Cable shear seeks out and cuts hook and tow lines. |
| Burning glass | Petal array climbs from 1× to 3.5×. At full heat Split lens forks a half-strength ray. | First light opens at 3× once per tower per vehicle, then deals 1.5×. Flashbulb slows a ground target on that first hit. |

At equal level, four uninterrupted hits from Petal array total 7× base damage against First light’s 7.5×. At five hits the totals are 10× and 9×. A short sight line and a long bend now favor different lenses.

![All five towers from stock through both second and third levels](review/Towers.png)

*Staged Godot comparison using the exported models. Each row shows the stock tower, levels two and three of path A, then levels two and three of path B. The sheet is a review aid outside the playable interface.*

## B · Art and feedback

Ratchet sits low on red tracks, Spark gap stands on blue legs, Stovepipe has a broad pale collar, Tow hook carries a yellow industrial arm and Burning glass opens into a violet and gold reflector. The refits grow new fittings. A shared placement clearance keeps those changes from invalidating an existing build.

Tyre wear, different sand tones, grounded shadows, dust, heat shimmer and broken cliff profiles give the fixed road more depth. Braking, horns and shunt dust signal queues. Recoil, debris and a short camera kick give Stovepipe impacts weight without moving the controls. Scrap flies to the counter and the displayed balance ticks toward the transaction total.

![The opening HUD on Deadwater Pass with wave composition, controls and build prices](review/HUD.png)

*The dock shrank from 88 to 70 pixels at 1280 × 720. Worn plates and Barlow Condensed carry the labels. Speed, sound, guide and pause sit at the top right.*

![A selected level two Burning glass with its range and Split lens upgrade on the bottom plate](review/Upgrade.png)

*The refit view shows the actual model, target order, cost, damage range, firing rate and reach. The capstone text is still dense at this size.*

![Dustline main menu](review/Menu.png)

## C · What the replays exposed

**The [full audit](AUDIT.md) rates 150 items** plus a separate comparison of the seven disputed ratings. On a scale from 1 for exceptional craft to 5 for filler, two entries scored 1, 73 scored 2, 72 scored 3 and three scored 4. The weakest three are the Buggy, Sorting tray and the win/loss panels. I would rework these before adding content.

- A single Downwash and three Core drills initially cleared the entire game unattended. Peep sight now gives up half its splash and Dust ceiling sends its 21 Gliders in three flights of seven. With exactly 1,370 scrap spent, that build now leaks three Gliders and loses to the boss with 90 HP left. Spending one water at the first warning wins with 16 water. The [paired replay](test/balance_test.gd) checks both outcomes.
- A queue outside the map could consume the boss warning. The countdown now waits for the truck to enter view. It can still start near the left edge.
- A quarter-second auto-collect script earned 759 in salvage in an early pass. Cutting the starting payout from 12 to 6 and increasing the gain per crossing from 3 to 4 brought that down to 382. That script still beat the game with 547 scrap left after it stopped buying at four towers. Immediate clicking remains too effective.
- The earlier theft from ahead, timed wreck expiry, timed burrows and generic fire-rate boost have been removed. Tests also cover overlapping slows, reacquisition of a beam target, repeated marks, range limits, refunds and end-of-wave settlement.

### Pace and money

Ten formations send **468 vehicles**. First shift introduces riders, Water carriers teaches salvage and Hook and haul introduces theft. Crosswinds and Loose ground split attention between the air and soft shoulders. Shoulder run, Tailback and Breaker yard test passing, pushing and crushing. Dust ceiling concentrates the air threat before The toll road.

| Scripted run | Time at 1× | Spent | Scrap left | Water left |
|---|---|---|---|---|
| [Mixed defense with manual actions](test/stress_test.gd) | 12m 43s | 1,990 | 125 | 19 |
| Mixed defense, purchases only between waves | 12m 34.5s | 1,730 | 319 | 20 |

Times exclude build breaks. The active run took 160 starting scrap, 1,159 bounties, 381 in marks, 190 salvage and nine 25-scrap clear bonuses. It collected threatened wrecks, interrupted the boss and bought extra defenses during wave ten. The other run followed the same purchase order between waves. It began waves four through seven with 64, 42, 13 and 104 scrap after shopping. Those tight shops coexist with an overly forgiving finish.

**What still feels weak.** An efficient first bend lets the player ignore too much of the road. Marks can outpay salvage two to one. Pickers often die before towing far, the final truck can become a long health drain, and some wave gaps feel like waiting. In a crowded fight the slow limit and specialist targeting rules are hard to see. The next test should watch fresh players explain a loss and compare a build without a Tow hook.

## D · Build and verification

Run `bash test/check.sh` with Godot 4.7.2 Standard. **1,183 checks across ten suites passed**, followed by a startup smoke test. Coverage includes traffic, combat, shop and input, the HUD, effects, model variants, terrain, audio events, full runs and paired balance tests. These are deterministic checks. No human playtest panel took part.

The universal macOS ZIP contains Intel and Apple Silicon slices. Archive checks, page and resource hashes, Retina configuration, game pack and notices passed verification. The pack also completed a 90-frame smoke test. See the [build instructions](tools/README.md).

All gameplay captures above came from a scripted run of the exported game pack at 1280 × 720 on Linux using Godot’s Compatibility renderer. I checked sound cues programmatically. Native macOS launch, frame pacing, Retina presentation, trackpad input and the sound mix on speakers still need hardware testing. The app is ad hoc signed and unnotarized, so Gatekeeper may block it.

**Scope stays on Deadwater Pass.** The [one-page campaign proposal](PLAN.md) covers three possible stops, equipment, enemies, progression and difficulty. No second map or campaign system was implemented.
