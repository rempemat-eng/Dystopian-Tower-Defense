# Campaign orders without the two rapid guns

**All eight early stops clear after selling the supplied Ratchet before traffic.** No tested order buys Ratchet or Gun nest. The [original 2.0.0 scripts and scores](../2.0.0/Pressure.md) remain the comparison. Seven alternatives are available on the crew desk for stops 2–8. The Pass stays on its three teaching crews, and its trade-in below is a replay exercise.

## What actually took the field

The crew list sets the shop slots only. The player still has to sell the starter for 45 scrap and pay for every hire and refit. These orders use only jobs issued by that stop, with no spells or Training. Stars and reserve show the final result.

| Stop · test | Posts installed at the finish | Reserve · stars | 60–80% reach | Quiet | Idle scrap |
|---|---|---:|---:|---:|---:|
| Deadwater Pass · deadwater-1 | Stovepipe ×3, Tow hook ×2 | 13 · 2 | 7/18 | 14.9% | 102 |
| Limekiln Cut · limekiln-4 | Pitch pot ×3, Stovepipe ×2, Cloudburst, Road comb | 12 · 2 | 12/18 | 20.5% | 46 |
| Salt Exchange · salt-s1 | Stovepipe, Long sight ×2, Cloudburst, Tow hook | 11 · 1 | 4/18 | 17.3% | 73 |
| Low Tide Works · coast-7 | Stovepipe ×3, Cloudburst, Standpipe | 14 · 2 | 12/18 | 21.4% | 125 |
| Ropewalk · canal-12 | Cloudburst ×2, Line gang, Long sight ×2, Stovepipe, Stand scale, Blade crew | 20 · 3 | 9/22 | 12.4% | 110 |
| Rag mill · mill-s19 | Long sight ×3, Night watch, Cloudburst, Rag picker | 12 · 2 | 9/22 | 29.4% | 42 |
| Dry Dock 12 · dock-g6 | Pitch pot ×2, Checkweigher, Long sight ×2, Mooring post, Stovepipe | 18 · 3 | 18/22 | 19.6% | 84 |
| The thaw line · thaw-7 | Long sight ×3, Condenser ×2, Gritter, Stovepipe | 13 · 2 | 9/22 | 26.7% | 57 |

**68 of 151 attempts cleared.** The eight selected winners stayed below 30% quiet time, but only 80 of 160 waves hit the reach band compared with 117 under the original GOOD order. Salt is the clearest pacing weakness.

The reach column counts waves on which the furthest cab reached 60–80% of its road. Quiet time is the share of live traffic time with no valid target, sampled every tenth of a second. Both include the opening drive. A crew sitting in an unused shop slot contributes nothing to the post counts.

## Openings and trade-offs

* **Deadwater Pass.** Replace the starter with Stovepipe. Put a second pit northeast of the crossing. Give the starter pit the right branch, then finish the crossing pit’s left branch first. The second pit accounted for 462 kills. This is a two-star route for a player trying mortars after the tutorial.
* **Limekiln Cut.** Pitch pot on the starter plot took 242 kills. A second-wave pit on the southeast return matched it. The late Road comb recorded zero braking, so this clear offers no evidence that it earned that slot.
* **Salt Exchange.** Put Stovepipe west of the starter plot, hire Long sight on the vacant plot next wave and buy the left mortar refit. With the same crew list the three double-pit openings finished with just 1–2 water. The rifle earns its second-wave cost.
* **Low Tide Works.** A pit at the start and another across the western bend let Cloudburst cover aircraft. The Standpipe arrived on wave 16, dealt 7,717 damage and finished 17 vehicles. This is an affordable late answer, with the mortars still doing most of the work.
* **Ropewalk.** Cloudburst on the starter plot, Line gang above it and Long sight across the lock all fit before launch. Line gang logged 441 braking seconds across vehicles. The late Blade crew dealt 17,025 damage. The extra Cloudburst on wave 21 recorded no damage.
* **Rag mill.** Place Long sight between the west entries, Night watch inland and a second rifle beyond the light. Cloudburst on the east bend and the wider rifle spacing raised the number of 60–80% waves from one to nine compared with mill-g1, while cutting quiet time from 41.6% to 29.4%. This sacrifices six water in the first two waves. The original starter-plot trade still clears with 18 for a player happy to wait.
* **Dry Dock 12.** Pitch pot replaced the starter. Checkweigher covered the gap between lanes. Moving Long sight just west of Checkweigher and sending Mooring post to the bend cut quiet time from 36.8% to 19.6% while keeping 18 diesel. The same sites with Blade crew in place of Pitch pot also won, with only 6 diesel.
* **The thaw line.** Long sight paired with Condenser immediately east of it. Two condensers recorded 346 braking seconds across vehicles. Replacing the second with Cloudburst left 11 oil instead of 13.

## Reproduction and limits

The 2.0.0 first-eight GOOD, A and B winners included Ratchet in 20 of 24 and Gun nest in 5 of 24. These directed trials ask whether the player can leave *both* out. They establish viable alternatives without changing either gun's stats. Because the search deliberately excluded both crews, it cannot measure a human pick rate. The eight orders fielded 16 crew types, yet Stovepipe and Long sight each held 12 of 50 positions. Several clears miss the pressure goal because convoys die too early or reach the gate. I would keep both rapid guns at their existing strength and test how often players take these alternatives.

[Eight selected orders](Alternatives/Pilots.json) · [All orders and kit slots](Alternatives/Orders.csv) · [Post sites, refits and contribution](Alternatives/Posts.csv) · [Per-wave pressure and spending](Alternatives/Waves.csv). Coordinates are map X and Z. The post sheet uses L for Q and R for E. In the selected JSON, each wave record holds 60 Hz frames, reach percentage, closest metres, quiet tenths, closing scrap, spending and the purchases made. The paid posts are in `installed`. The `posts` plan can include positions the buyer never reached. A lower reserve can mean an earlier defeat, so check the Result and Waves columns together.

Three Linux runs used Godot 4.7.2 with the live campaign's 60 Hz simulation and the existing GOOD purchase, salvage and local equipment clocks. The first [79 trials](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50174009323) varied jobs. The [44 follow-ups](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50175064077) adjusted locations and upgrade order. The [28 final checks](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50176250409) repeated Salt after the last traffic change and moved the mill's first rifle closer to the entry. The earlier Salt rows are historical controls. Repeated tests can reach the same buying sequence, so aggregate trial counts are not counts of distinct builds.

From the repository root run `python3 -B test/frontier/field201/report.py` to validate and rebuild the CSV files from the compressed receipts. The simulation checks every cost and the closing balance. The verifier checks wave totals, purchases, refits and unlocks, and matches the seven optional orders against the actual crew desk. To replay that final Salt test from source run `SURVEY=spacing godot --headless -s test/frontier/field201/grounds.gd -- salt 0/4`.
