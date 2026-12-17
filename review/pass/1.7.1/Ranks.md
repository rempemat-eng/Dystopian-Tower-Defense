# Training and field refits

The Training desk spends stamps before departure. A stamp buys a persistent improvement. A field refit costs scrap and lasts for one stop. The current runs on each stop replay its usual GOOD order without spells or repairs. The 1.7.0 column is historical and also reflects that build’s waves and purchase order. We applied all three ranks to every crew in its kit, then reran that order with each of the final Training perks in turn. A perk A or B is independent of the in-level Q or E choice.

Each rank adds 5% of the crew’s untrained stat. The full book here is a stress test of familiar sites. The test grants the ranks to every issued crew regardless of how many stamps a first visit would have earned. The five numeric columns after the stop name show reserve remaining at the depot. The last two columns track only the rank-three run with no perk.

| Stop | No training | 1.7.0 rank 3 | Rank 3 | Rank 3 + A | Rank 3 + B | Deepest reach | Waves in band |
|---|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 20 | 20 | 20 | 20 | 19 | 83.8% | 11/18 |
| Limekiln Cut | 19 | 20 | 20 | 20 | 20 | 81.4% | 14/18 |
| Salt Exchange | 15 | 16 | 16 | 18 | 18 | 100.0% | 8/18 |
| Low Tide Works | 15 | 18 | 20 | 20 | 20 | 71.8% | 17/18 |
| Ropewalk | 20 | 20 | 20 | 20 | 20 | 82.0% | 12/22 |
| Rag mill | 14 | 14 | 16 | 20 | 16 | 100.0% | 14/22 |
| Dry Dock 12 | 12 | 14 | 11 | 14 | 11 | 100.0% | 19/22 |
| The thaw line | 14 | 18 | 14 | 14 | 14 | 100.0% | 12/22 |

**24 of 24 trained runs cleared.** Perfect reserves in 12 runs. Order and timing still matter. A faster kill can change the wreck position, the route of a drill or the moment enough scrap comes in to fund the next purchase. A rank bonus therefore does not guarantee a higher reserve.

[Raw replays](Trained.json) retain the stop ID, book entry (2 for three ranks, 3 for perk A or 4 for perk B), remaining reserve, seconds at 1×, wave count in band and furthest progress per wave. [Previous comparison](../1.7.0/Ranks.md). Reproduce with `godot --headless -s test/frontier/line/trained.gd`.
