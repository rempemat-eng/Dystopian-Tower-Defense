# Rag mill · Bleach yard 06

The Union turns used sacks into filter paper beside the salt basin. Reclaimed brine feeds the wash plant. The workers draw their drinking water from the east cistern. **Stop the Board emptying it in ten waves.**

Run `godot -s test/frontier/mill/play.gd` in Godot 4.7.2 from the repository root. This separate trial never opens a campaign profile, saves a checkpoint or unlocks a stop. The opening Ratchet and 224 scrap cover the first hiring round.

![Final dispatch. The press turns into the east loading shed and two wrapped drays follow on the southern road.](Mill.png)

## Read the canvas

The **court** runs 60.0 metres along the north side. The **returns** take 114.3 metres through sorting, back past the drying island, then around the paper rolls. Both finish at the same east loading shed. The dark cylinder south of that shed is the cistern. Its blue gauge drains when a cab gets through.

* **F** lifts the court blind or both return blinds. Watch the ochre marker under the nameplate. It rises with the linen when crews have a clear shot across that row. Choose freely before sending a wave with **Space**. Mid-wave, the rollers need 4.2 seconds before another change.
* A **Covered dray** takes two water. Closed canvas hides it even from its own side. Open the blind briefly while the dray is inside. Miss the whole crossing and it draws the canvas over its cab. Crews can pick it up again at another open blind, under a Spillway wash or at the junction. A sighting from the bell can also give its number away.
* A **Breakdown van** carries one patch kit and takes two water. It stops behind an injured Bowser on the same road. The striped work flag rises. Stop either cab within 1.92 seconds or the Bowser recovers up to 34% of its maximum health. **W** and a click on either cab interrupt the work. The three grates with green ends extend the wash from five to ten seconds.
* The **Felt press** takes ten water. It travels on the north court. Keep that blind open from the first post to the last. One closure while the press is inside lets it mount four felt layers. Each catches one hit. Watch the aprons retract beside the rollers.

## Staff the yard

**6** hires a **Shift bell** for 61 scrap. Place it beside a Ratchet or Long sight. Its porter relays a cab number to one nearby crew, marked by a short green tick on that cab. It cannot deal damage alone. Spend 54 scrap on a second shift and 83 on its final fitting.

| Fitting | Second shift | Final fitting |
|---|---|---|
| **Q · Day porter** | Keep a sighting when one blind closes. | **Hand stamp** passes it to one following cab on the same lane. The copy cannot pass again. |
| **E · Night porter** | Warn of a repair and call a stopped van to a partner. | **Knock off** stops one patch in range. The bell needs eight seconds to reset. |

Before hiring, press **D** to change difficulty or **C** to choose a contract. **Duty** awards a star for holding the cistern and one each for keeping ten water and stopping two repairs. **Dry shift** closes the Spillway. **Overtime** extends the book in five-wave runs, with another press on each fifth call. Pause between cleared waves with **P** and press **O** to stand down. **H** opens local orders.

Relief gives the first Spillway order free, sweeps loose scrap and softens the convoy. Standard starts with 20 water and leaves recovery to the crews. Drought starts with 15 and adds a second Bowser behind the first one in each wave that carries a Bowser.

## Dispatch book

| Wave | Pressure | A useful move |
|---|---|---|
| 1 · Dry stock | Drays test both blind rows. | Lift the court before the first north dray passes through. |
| 2 · Under canvas | The first Bowser arrives behind a tarp. | Post a crew outside the blinds. |
| 3 · Spare axles | The first repair teams park. | Interrupt a patch, then see who was waiting behind it. |
| 4 · Second face | Drays double back on the middle row. | Cover both turns from the sorting strip. |
| 5 · Ream by ream | Pickers work both sides of the island. | Cash a contested wreck before the chain goes tight. |
| 6 · Outside shift | Cargo on the north road takes the shortcut. | Give the court exit its own crew. |
| 7 · Double feed | Vans follow several Bowsers. | Open the row outside the Night porter's reach. |
| 8 · Break in the web | A pair of Bowsers splits at entry. | Watch each road when choosing which wreck to hold. |
| 9 · Night haul | Fast drays and repairs arrive in both lanes. | Leave time to clear the junction. |
| 10 · Last impression | The press needs a single closed bay to take on felt. | Keep the court open even when other work calls. |

## Proof

The trial tests three orders against the same opponents. All pay normal prices in the build phase. **Hand stamp** hires a bell beside the starting Ratchet, posts another Ratchet on the island and covers the gate. It adds a Long sight on the returns. **Knock off** uses the opposite end of the island and adds a court comb and Stovepipe. **Outside line** skips the bell, with a Long sight at the elbow and a Ratchet at the court bend. Its opening pair keep their view past the shutters.

The active orders can respond every six game ticks. They favour the busier window, prioritise drays and hold the court open for the press. They claim contested wrecks or wrecks worth at least 26 scrap, collect loose scrap between waves and, from wave five, can spend water against a court repair or the press. The passive controls use identical shopping lists and keep the built-in features of their chosen mode, including the automatic Relief sweep. They never change blinds or issue salvage or Spillway orders. None of these orders buys water.

[All 18 runs and their receipts](Balance.md) · [Replay purchases and responses](../../../test/frontier/mill/order.gd) · [Full mill rules](../../../test/frontier/mill/shutters.gd)

## What changed in the yard

* The earlier control hired nobody. A control that bought the same crews exposed a real loophole. The east bend could clear Standard with 17 water while ignoring the blinds. We tried blocking one sight line and the control finished with all 20. Keeping the dray covered after a fully closed pass fixed the incentive. The same idle order now runs dry on wave five. Active Outside line holds ten water.
* The old second return checked the wrong edge of the island. Shots now respect its own lintel. Lowering a blind onto a moving cab consumes the same sighting as driving into a closed bay.
* The press now signals its approach to the loading posts. Four side aprons retract with the hits they absorb. The Night porter can relay a stopped van even while the automatic interruption resets.
* The southern paper stack moved clear of the road. The north fence now reserves its footing. Three slotted grates show where the long wash works. The loading lane continues past the water spout. Three guided shutters mark the blind rows. The van raises a striped work signal and winds both hose reels. The cart can draw a second length of canvas over its cab while leaving the driver's slit clear.

### Reproduce

```sh
godot --headless -s test/frontier/mill/check.gd
godot --headless -s test/frontier/mill/balance.gd
godot --headless -s test/frontier/mill/balance.gd -- details 1A2 1P2
godot -s test/frontier/mill/play.gd -- /tmp/mill-grid --grid 3 10 2712
```

The [west yard inspection](../../grid/mill/) compares both blind positions. The 326 local checks include the winding drums, wash tank clearance, sandstone edge, the two approaches, reserved footprints and gate piers, road assignments on all three modes, both bell branches, drying and reacquisition, repair interruption, felt loading, physical fittings, the Dry shift valve and the first Overtime extension. The grid for `review/logic/mill` uses a separate **Late cover** run to 45.20 seconds into the final wave. That order follows Hand stamp through wave nine, then sells the gate Ratchet to put a Road comb at the junction and a Tow hook on the lower bend. That frame catches four cabs on the returns, three on the court and two at the outlet. Both covered cabs on the lower bend missed their sighting. The press approaches the loading spout with 150 HP left.

### Earlier study

These five stills document the previous five-wave prototype and its former controls. [Both roads](Pilot.png) · [Bell](UnderCanvas.png) · [Van](Service.png) · [Hand stamp](HandStamp.png) · [Press](Press.png)
