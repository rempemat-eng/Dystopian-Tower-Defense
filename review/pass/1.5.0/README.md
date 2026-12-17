# Dustline 1.5.0 · Last resorts

[Download for Mac](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.5.0/Dustline-1.5.0-macOS.zip) · [Watch Ropewalk with sound](Spells.mp4) · [Eight stops, three difficulties and both drills](Difficulty.md) · [Design notes for Matt](../../next/Maps.md)

## Three decisions on the road

A full crew refit lasts the rest of the shift. These orders buy a few seconds. Hover over a button to see its current price, timing and training. Choose a key or click the button, then click a road. Esc cancels without spending anything. Every spell has its own clock, which stops on pause and clears at the next dispatch.

| First available | Key and order | Scrap | Cooldown | When it earns the cost |
|---|---|---:|---:|---|
| Deadwater Pass | B · Spillway | 60 | 28 s | Flood a 4.5 m radius for 6 s. Slow a convoy or cut a Picker’s tow. During a ram warning B goes straight to the cab. |
| Salt Exchange | A · Blasting charge | 80 | 32 s | The quarry crew throws a charge ahead of the queue. The 1.2 s fuse gives traffic time to move into or out of its 2.7 m blast. It deals 215 damage to ground targets. |
| Ropewalk | Z · Roadblock | 70 | 30 s | Drag a wreck across a lane for up to 5 s. A heavy breaks the frame in about two seconds of contact, a light cab in four. Place it past the bend so traffic waits in reach of the crews. |

These are the base prices and sizes. Earlier workshop choices still apply. For example, Backflush costs 120 scrap for a twelve-second flood. Nothing on the road changes the size, cost or duration. Spells work with one unit of reserve left and never take water, diesel or oil. Standpipe’s separate surge still takes one. A dry challenge disables the Spillway. A successful defence can rely on crews alone, including shooting the Toll collector during its windup or breaking a tow by destroying the Picker.

The [clip](Spells.mp4) follows wave 8 at Ropewalk. For this demonstration the watch stopped buying refits after wave 5. It reached the shot with 462 scrap. The flood leaves 402, the chassis leaves 332 and the charge leaves 252. The clip uses the actual campaign dispatch and the keyboard and road click handlers. No scrap was added for the recording. The movie predates the extra floating cost receipt at the eastern stops. The linked still shows that receipt. The recording process reported four resources still held on exit. The normal export launch check closed cleanly.

## Stamps and discovery

Open **Training → Spells**. Every spell has three independent upgrades. Each costs one existing stamp, works on later visits and refunds in full. Save 12% on scrap, then choose more reach or durability and a stronger or longer action. You can purchase them in any order. The first dispatch after an unlock shows a one-sentence card. The Field guide keeps the rule and a practical use.

[![Training](Training.png)](Training.png)
[![Field guide](Guide.png)](Guide.png)

## What came off the road

The grates, blue boxes, marked tunnel stretches, end slabs and yellow dive signs are gone. Their former reservations no longer rule out an otherwise legal crew position. The same Spillway has the same footprint on every patch of road. At Low Tide Works and Dry Dock 12 the selected deck matters. A charge above the road cannot hit traffic passing underneath. A Roadblock on a grade stops that lane, leaving the opposite approach open.

* **Rag mill.** Wash the actual dray while it crosses a closed blind. It stays visible through that blind. Flooding the Bowser interrupts a Patch balloon repair. Switching the blinds and shooting the repairer still work without spending scrap.
* **The thaw line.** The Service van and Travelling boiler stop on their routes. Wet the cab directly to stop its valve action. A wet cab is visible through steam. The pond valve, gunfire and the Condenser’s Backwash remain alternatives.
* **Ordinary asphalt.** Weigh slabs have flush concrete joints and muted wear. No stop bars or special hover control. Repairs and road edges stay quiet. The junction box, working railway and movable decks still show real traffic conflicts.

| Pass before | Pass after |
|---|---|
| [![Road before](Fit-before.png)](Fit-before.png) | [![Road after](Fit.png)](Fit.png) |
| [![Aiming on plain road](Aim.png)](Aim.png) | [![Scrap receipt](Spent.png)](Spent.png) |

## One dive at half health

A damage event arms the Auger. It waits for a stretch of clear road that fits the whole machine. The dust trace shows the run. It travels up to five metres in two seconds, slips under wrecks and strips and surfaces short of the depot. Only a Stovepipe with Listening set can follow the drill while it is underground. A crossing, scale, bridge or deck postpones the dive. Healing cannot rearm it.

For the two-dive alternative the thresholds were 67% and 33%. One strike across both buys only one escape. The [comparison](Difficulty.md) includes the entire second set of GOOD and WEAK shifts. The single halfway trigger is easier to anticipate from the health gauge and leaves a clear opportunity for the crews after it surfaces.

[![Drill trail at Play](Dig-Play.png)](Dig-Play.png)

## How much does a spell save?

[The table and all ten waves](Difficulty.md) compare the same crew purchase order with and without paid help. Both drill schedules passed 48 of 48 unassisted targets. All 24 GOOD defences won without casting. Their first Standard loss was on wave 4 or 6. The single dive leaves the Pass unchanged and changes four final scores relative to the double dive. Neither rule needs a reserve adjustment.

| Difficulty | GOOD without spells | WEAK without spells | Mean gain with spells |
|---|---|---|---:|
| Relief | 18–20 | 6–11 | 0 |
| Standard | 15–17 | Seven defeats on wave 9 or 10. The thaw line held with 2 oil. | +1.38 |
| Drought | 4–9 | All lost on wave 7 or 8 | +3.00 |

The 24 assisted shifts spent scrap on 28 casts. Across Standard and Drought they saved **2.19** units on average. The requested 2–4 cushion varies by stop. Eight shifts hit it exactly. Six Relief defences were within one of full already. A well-timed interruption saved all five units at stake on Drought at the Pass and Ropewalk. At the Pass the Standard wash stopped one extra rider on wave 6 but the missing scrap delayed the next purchase, costing a unit on wave 7. The final total stayed at 17.

**Rag mill is the clearest spending lesson.** In a separate Standard trial, blocking the first wave 6 Bowser delayed the sixth post until wave 7 and left the crews one refit behind. Reserve fell to 13 by the finish. Saving the scrap until the last dispatch kept 15, the same as the unassisted run. On Relief the few leaks mostly came from aircraft, which fly over all three ground effects. I kept that counter intact. Spell timing in this table is rehearsed. A badly timed purchase can still make a good build worse.

## Verification

The [recording driver](../../../test/spell_film.gd) checks all three debits. [Drill and spell tests](../../../test/spells_test.gd) exercise both drill schedules, one-hit crossings, clearance, recharge, fuse timing, altitude, wear, refunds on retry and wave cleanup. The training and campaign suites cover save migration, refunds, one-time cards and repeat visits. The layout pass covers 240 screen and scale combinations. The Mac export checks both CPU architectures and launches the exported game pack headlessly on Linux. Native macOS play remains for Matt.

### Regression notes

* A live Pitch pot could query a flooded wreck as if it were an aircraft. The two older kiln orders that found this fault now exercise the fix. A separate test places debris inside and outside the water and a Glider above it. The final rerun reproduced all 120 shift records exactly.
* A Gritter training path stacked a wash modifier that the debug build rejected. The modifier now follows the same stacking rule as other additions.
* The crew mesh check caught missing finish tags on Bottle rack glass and Long sight netting. All 216 meshes retained their geometry. The 13 affected surfaces now use the intended glass and cloth finishes.
* A second warning could start after a Drought Toll collector had already started its ram. The first warning now counts as its one approach.
* The older four-stop simulation still runs as a separate regression. Its archived purchases now pay for every Spillway, and Augers drill by health. All six active Pass orders won. At Limekiln, Lift and High lost on wave 9 and Pier on wave 10. Latch, Bus and Prism won. The archive tests record the actual wins and losses. The 48 targets above apply to the current eight-stop Regional Line.

The [eight map proposals](../../next/Maps.md) are for review only. This release keeps the eight road layouts and their local controls.
