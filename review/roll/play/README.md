# Shift notes

**24 scripted shifts · 235 waves · Standard and Drought clears at every stop.** [Orders.csv](Orders.csv) records the completed sample, including losses. Each result below shows water / scrap remaining. Scripts can compare decisions but cannot measure first-time enjoyment.

## Standard · same order, different controls

Between waves **V** takes all loose loads at hand value and keeps the crew setting. During combat, pickups still compete with theft and crushing. V stays disabled on the hand-collection challenge.

| Stop and order | Click each load | Use V | Loads / scrap taken with V |
|---|---:|---:|---:|
| Deadwater Pass • Tow | 12 / 19 | 12 / 19 | 2 / 42 |
| Limekiln Cut • Lift | 7 / 75 | 7 / 75 | 5 / 96 |
| Salt Exchange • Fuse | 12 / 89 | 12 / 89 | 0 / 0 |
| Low Tide Works • Lock | 10 / 52 | 10 / 52 | 4 / 84 |

Each pair matched on every wave’s timing, arrivals, tower count, water and scrap. The scripts left 11 loads worth 222 scrap across 11 separate breaks. V saved searching and panning. The input count stayed the same here. A separate mouse and keyboard test clears two loads together and rejects a repeat before redraw.

## Drought · other openings

| Stop | Completed orders |
|---|---|
| Deadwater Pass | Air 7 / 69 · Glass lost W10 · Tow 5 / 114 |
| Limekiln Cut | Latch 2 / 20 · Lift lost W8 · Pier 6 / 51 · Prism 10 / 123 |
| Salt Exchange | Ballast lost W9 · Cargo 8 / 47 · Fuse lost W9 · Points 3 / 51 · Press 8 / 67 |
| Low Tide Works | Beacon 13 / 17 · Cable 2 / 61 · Jetty lost W9 · Lock lost W10 |

## What changed in play

* **Deadwater Pass.** Tow leaked five Gliders in wave nine on Drought. Air sold the gate Ratchet and placed Cloudburst over the flight path. It leaked four earlier but held wave nine. Wreck hover now names the nearest threat on either arm of the crossing and gives its distance, even during a reel.
* **Limekiln Cut.** Lift waited too long to spend. Two Augers and a Buggy broke through in wave eight with 244 scrap in hand. Pier held the merge with three Stovepipes. Prism allowed no arrivals on Drought. The fan previously showed a wedge alone. Aiming now counts how many of the five dust vents it covers on the two grades and at the merge.
* **Salt Exchange.** Fuse let five through in wave nine. Cargo’s return strip and Long sight held through nine. The crane used to quote only the gross payout. Now it gives the gain over a hand claim, including when to save the lift.
* **Low Tide Works.** Lock lost six water to Tenders in the Standard finale. Cable survived Drought by two water. Instead of guessing when a 16-second pump will help, the pointer shows the actual overlap with the tide. At launch Bank 1 offers ten useful seconds and Bank 3 offers none. Active surges count. Future boss actions are unknown.

## Gliders

A Ratchet covering a road can miss the entire flight path. Placement now shows time in range per Glider for Ratchet, Cloudburst and Night watch. Selecting an upgraded post before an incoming wing uses its actual range. Other targets and reloads can still consume that time.

Each cell gives **Ratchet sites missing / authored sites tested** and the longest exposure at level one.

| Stop | Opening route | Ridge route |
|---|---:|---:|
| Deadwater Pass | 10 / 18 · 4.20 s | 9 / 18 · 3.16 s |
| Limekiln Cut | 8 / 16 · 2.13 s | 7 / 16 · 2.16 s |
| Salt Exchange | 4 / 11 · 2.17 s | 5 / 11 · 2.15 s |
| Low Tide Works | 5 / 14 · 2.18 s | 8 / 14 · 2.19 s |

**Still weak.** The Pass can peak a wave early. Tow lost no water to arrivals in either finale. At the Works, Beacon stopped every vehicle on Drought with Stovepipe, Cloudburst, Tow hook and two Long sights. Five spills and all three repairs left 13 water. Retest those placements with one crew changed at a time before tuning a whole class. Damage, prices, health and formations stayed unchanged here.

## Is Long sight with Cloudburst too strong?

The earlier full matrices compare six active orders per stop, held constant across modes. The table groups by **plans to buy both**, even when a loss cut the order short. Each mode gives the best final water in those plans / the best among the others.

| Stop | Plans buying both | Relief | Standard | Drought |
|---|---|---:|---:|---:|
| Pass | Air, Plate | 17 / 19 | 14 / 12 | 8 / 5 |
| Cut | Prism | 17 / 17 | 10 / 14 | 10 / 6 |
| Exchange | Fuse, Press, Ray | 15 / 18 | 12 / 11 | 8 / 8 |
| Works | Beacon, Relay | 16 / 14 | 13 / 14 | 13 / 2 |

On Drought, **7 of 8** paired plans cleared, against **8 of 16** other plans. Fuse fell before buying Long sight. Looking only at loadout slots, which can go unused, gives 9/12 against 6/12. Beacon led Relief, finished one water behind Jetty on Standard and beat even Relay by nine on Drought. Crew placement and order matter enough that these comparisons alone cannot justify weakening either crew.

## Reproduction

The sample uses completed active runs from the matrix and the V replay. Use `godot --headless -s test/matrix_test.gd -- 0 2` for all orders at one stop. Stops use 0–3 in campaign order. Modes 1 and 2 select Standard and Drought. Use `godot --headless -s test/road_orders_replay.gd -- 0 1 Tow` for one order with V. The CSV records hand claims as `click`, V as `yard` and matching pairs once as `both`. Totals appear on the last wave.

Scripts check input every quarter second against 60 Hz traffic. Water, scrap, arrivals and duration matched the earlier [Pass and Cut](../../dispatch/Balance.csv) and [Salt and Works](../../v1.3/rc/Balance.csv) records on all sampled waves. `test/road_orders_test.gd` checks all four stop hints and compares exposure against actual targetable ticks within 0.05 s. `test/hud_alert_test.gd` exercises the live controls.
