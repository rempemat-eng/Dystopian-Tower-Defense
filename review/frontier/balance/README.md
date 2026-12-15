# The last two dispatches

The recovery line at Deadwater Pass used to take its entire late hit in **Dust ceiling**. At Low Tide Works, Beacon could close Drought with 13 water and no raids in either final wave. Both shifts still win, but the last machine now has company that can slip through.

| Stop · order | Before, W9 → W10 arrivals | Now, W9 → W10 | Water / scrap before | Water / scrap now |
|---|---:|---:|---:|---:|
| Pass · Standard Tow | 4 → 0 | 2 → 3 | 12 / 19 | 11 / 16 |
| Pass · Standard Sun | 4 → 0 | 2 → 3 | 12 / 7 | 11 / 58 |
| Pass · Drought Tow | 5 → 0 | 3 → 4 | 5 / 114 | 4 / 86 |
| Works · Drought Beacon | 0 → 0 | 0 → 3 | 13 / 17 | 7 / 6 |
| Works · Drought Cable | 3 → 5 | 3 → 5 | 2 / 61 | 2 / 62 |

**Pass.** Eight Gliders launch with five separate ground trains in wave nine, with a 3% cut to that wave’s endurance. The last group on wave ten trades four Buggies for three Gliders and a Runner. Three staggered pairs now follow the Toll collector, with a Bowser on either side of the flights. The convoy still numbers 470 vehicles over ten waves. Waves one to eight, the collector’s health, dispatch spacing, repair prices and the Overtime multiplier stay fixed. Air and Plate intercept every late flight. Five vehicles get past Glass in wave nine on Standard, up from four. Glass falls in wave nine on Drought, one wave earlier than before. A harder collector in a trial version erased the Drought Tow win completely.

**Works.** On Drought, two more Tenders follow the Gate tug directly. Keeping the launch together puts them beside a queue as the flood spreads. They still need a jam and a wet bank to get past. Beacon pays for three repairs in both runs and now loses a Runner’s one water, an Auger’s three and a Tender’s two during the last wave. Cable still survives on two. The same extra escort on Standard cost Lock its ten-water clear, so Standard and Relief keep the original train. Standard Beacon at 13 / 48 remains a strong pick.

## The cost of missing a warning

**Standard Tow wins with 11 water and loses with zero if the player holds the final Spillway.** The first nine waves, purchases and three Glider raids are identical. Left alone, the Toll collector completes its rush and reaches the reservoir. Its 20-water draw ends the run. The rush was already part of the game. The extra flights compete for attention during that decision.

[Withheld Spillway trials](Spillway.csv) change one input on the last wave. Each pair reads **used → held**. The collector’s warning completes when the player keeps the water.

| Standard order | Closing water | Route covered by collector | W10 arrivals |
|---|---:|---:|---:|
| Tow | 11 → 0 | 76.5% → 100.0% | 3 → 4 |
| Sun | 11 → 12 | 70.7% → 79.8% | 3 → 3 |
| Plate | 13 → 14 | 69.7% → 84.3% | 0 → 0 |
| Air | 12 → 13 | 33.1% → 82.0% | 0 → 0 |
| Yard | 10 → 11 | 31.9% → 79.7% | 0 → 0 |
| Glass | 7 → 8 | 35.5% → 78.2% | 0 → 0 |

Holding the Spillway raises the collector’s mean progress from **53% to 84%**. Only Tow loses. The other five save one water and still keep the machine outside the reservoir. Plate leaves 156 scrap unspent because its last upgrade misses the purchase window.

With a timely spill, all six Standard orders clear on 7–13 water and 16–60 scrap. Wave nine still drains more water overall. Glass and Yard account for nine of its 13 arrivals. The final warning puts the entire reserve at risk on one of the six lines.

| Standard Pass | W9 before | W10 before | W9 now | W10 now |
|---|---:|---:|---:|---:|
| Total arrivals over six shifts | 16 | 0 | 13 | 6 |
| Water taken by those arrivals | 20 | 0 | 17 | 6 |
| Average wave seconds | 99.5 | 98.6 | 93.5 | 96.4 |
| Dispatched health per shift | 53,813 | 54,493 | 52,199 | 52,965 |
| Combined vehicle draw per shift | 101 | 148 | 101 | 144 |

The last two rows sum the dispatch list before combat. Draw ignores the reserve limit. Drought now sends 55,692 HP then 56,004. Clock time includes the last approach.

## How far the final machines got

| Standard order | Machine | Alive | Road covered | Warnings / completed | What got through on wave ten |
|---|---|---:|---:|---:|---|
| Pass · Tow | Toll collector | 51.25 s | 76% | 1 / 0 | Three Gliders |
| Cut · Lift | Kiln rake | 56 s | 87% | 2 / 1 | Auger and Bowser |
| Exchange · Fuse | Rail jack | 35.5 s | 60% | 1 / 0 | Nothing |
| Works · Lock | Gate tug | 65 s | 87% | 4 / 3 | Three Tenders |

Prism remains an outlier on Drought. No vehicle gets through at the Cut, and it has 123 scrap left. The Kiln rake still completes two sweeps and reaches 81%. The Gate tug gets all the way through against Drought Lock. Standard Air, Glass and Yard at the Pass each stop the collector inside 36%.

## Matched shifts

All 14 earlier clears still win and the same six lines lose. Each result gives water / scrap remaining or the wave of defeat. The 16 Drought orders sample different strategies. They include ten clears, with the best remaining reserve now ten at the Cut.

| Stop | Standard | Drought |
|---|---|---|
| Deadwater Pass | Tow 11 / 16 | Air 6 / 102 · Glass lost W9 · Tow 4 / 86 |
| Limekiln Cut | Lift 7 / 75 | Latch 2 / 20 · Lift lost W8 · Pier 6 / 51 · Prism 10 / 123 |
| Salt Exchange | Fuse 12 / 89 | Ballast lost W9 · Cargo 8 / 47 · Fuse lost W9 · Points 3 / 51 · Press 8 / 67 |
| Low Tide Works | Lock 10 / 52 | Beacon 7 / 6 · Cable 2 / 62 · Jetty lost W9 · Lock lost W10 |

The unchanged routes still punish different mistakes. Lift has 244 scrap unspent when two Augers and a Buggy end its Drought shift. Latch pays for two repairs and survives eight Glider raids across the last two waves. Cargo holds wave nine at the Exchange, then three Gliders slip through during the Rail jack’s run.

## Reading the evidence

[Finales.csv](Finales.csv) pairs all 20 distinct orders from [the earlier sample](../../roll/play/Orders.csv) with their new results and adds six Standard controls. The 195 baseline wave records matched on timing, arrivals, crew counts, opening and closing scrap and remaining water. The previous V and click comparison has one shared result per order. These runs use click collection. Arrival counts exclude Spillway spending and repairs. A blank means the convoy never reached that wave, or that a machine was absent. Machine distance uses the entire entry-to-depot route. The clock samples every quarter second. Warnings count windups, and resolved counts windups that finished. A downed machine can also end a warning.

Every opening was replayed without grants. The comparison covers Standard and Drought only. Changed endings also ran from the preceding build checkpoint so the crews, water and purchases matched. Unchanged contracts use the fresh replay on both sides where it agrees with the earlier wave records. The scripts observe the boss at the same cadence as the stock orders.

To replay an order from wave one with no grants, use the stop index from 0 to 3, mode 1 or 2, and an order from the CSV. For example, `godot --headless -s test/finale_replay.gd -- 3 2 Beacon Cable` prints machine telemetry and the same per-wave rows as the campaign matrix. Add `--hold` after the order names to keep the final Spillway in reserve. These scripts measure particular decisions. They cannot predict a new player’s chances.

## How much comes through the gate

The [final machine test](../../../test/finale_test.gd) admits each scheduled vehicle through an empty gate. Each pair gives the largest total in any of waves one through nine, then the total in wave ten. **Draw** adds up water capacity before the crews intervene. The depot would run dry well before these numbers. HP counts the actual health at spawn, excluding plates, repairs and extra vehicles rebuilt on the road.

| Stop | Standard draw | Drought draw | Standard HP | Drought HP |
|---|---:|---:|---:|---:|
| Deadwater Pass | 115 → 144 | 118 → 147 | 52,199 → 52,965 | 55,692 → 56,004 |
| Limekiln Cut | 121 → 149 | 124 → 152 | 39,693 → 55,493 | 44,216 → 61,465 |
| Salt Exchange | 102 → 141 | 105 → 144 | 44,566 → 50,608 | 49,566 → 55,916 |
| Low Tide Works | 110 → 139 | 113 → 146 | 53,629 → 65,910 | 60,210 → 76,360 |

Each finale leads on both measures in all three modes, including Relief. Even if a player stops the 20-water final machine immediately, its escorts can carry more than any prior convoy. The Pass has the narrowest HP margin, just 312 on Drought. Interleaving the flights with the rush matters much more there. Air can cover both flights, and some defences still find wave nine harder. Use the paired results above to judge what the player actually faces.
