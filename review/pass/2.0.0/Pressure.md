# First eight stops · pressure at 1×

**Three winning orders per stop.** GOOD and both alternative scripts finished every stop. WEAK kept 8 water at Deadwater Pass and 5 at Limekiln Cut, then lost on wave 13 at Salt and Low Tide. GOOD reached the requested 60–80% band on **117 of 160 waves**, with under 30% quiet time on each stop.

[Linux run 50154559693](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50154559693) · source `79ebf84a9d` · [all 599 played waves](Pressure/Waves.csv) · [all 1,012 purchase steps](Pressure/Purchases.csv) · [raw receipts](Pressure/Shifts.jsonl.gz)

## Campaign results

Choose a stop for its full wave ledger. The numbers show reserve remaining and stars earned. Each order uses first-visit crews with no permanent Training or spells. Each has a Ratchet in place at the opening. The purchase table starts there. GOOD reinvests through the shift, while WEAK stops after four posts and a few upgrades. A and B use other crew mixes and the regular purchase and salvage clock.

| Stop | GOOD | WEAK | A | B | GOOD 60–80% | GOOD quiet |
|:--|--:|--:|--:|--:|--:|--:|
| [Deadwater Pass](Pressure/01-deadwater.md) | 20 · 3★ | 8 · 1★ | 18 · 3★ | 16 · 2★ | 13/18 | 19.5% |
| [Limekiln Cut](Pressure/02-limekiln.md) | 19 · 3★ | 5 · 1★ | 17 · 2★ | 20 · 3★ | 14/18 | 19.0% |
| [Salt Exchange](Pressure/03-salt.md) | 15 · 2★ | Lost W13 | 8 · 1★ | 5 · 1★ | 11/18 | 16.8% |
| [Low Tide Works](Pressure/04-coast.md) | 15 · 2★ | Lost W13 | 7 · 1★ | 4 · 1★ | 14/18 | 22.9% |
| [Ropewalk](Pressure/05-canal.md) | 20 · 3★ | Lost W11 | 3 · 1★ | 9 · 1★ | 15/22 | 6.8% |
| [Rag mill](Pressure/06-mill.md) | 14 · 2★ | Lost W14 | 14 · 2★ | 20 · 3★ | 15/22 | 22.4% |
| [Dry Dock 12](Pressure/07-dock.md) | 12 · 2★ | Lost W16 | 20 · 3★ | 20 · 3★ | 20/22 | 28.9% |
| [The thaw line](Pressure/08-thaw.md) | 14 · 2★ | Lost W16 | 14 · 2★ | 19 · 3★ | 15/22 | 23.7% |

## How the same waves feel with different crews

Each cell gives **waves reaching 60–80% / waves played · quiet time · unspent scrap**. Quiet time includes the approach to the first post and any 0.1-second sample with no legal target. Reaching 100% can mean a vehicle got through after the wave’s reserve cap. The detailed tables show those crossings and actual reserve lost separately.

| Stop | GOOD | WEAK | A | B |
|:--|--:|--:|--:|--:|
| Deadwater Pass | 13/18 · 19.5% · 63 | 1/18 · 16.8% · 924 | 3/18 · 26.0% · 157 | 5/18 · 17.5% · 81 |
| Limekiln Cut | 14/18 · 19.0% · 79 | 6/18 · 17.1% · 843 | 6/18 · 31.8% · 26 | 0/18 · 30.9% · 92 |
| Salt Exchange | 11/18 · 16.8% · 55 | 1/13 · 19.8% · 276 | 4/18 · 18.2% · 70 | 1/18 · 13.6% · 64 |
| Low Tide Works | 14/18 · 22.9% · 96 | 5/13 · 29.0% · 608 | 7/18 · 23.3% · 29 | 3/18 · 21.0% · 34 |
| Ropewalk | 15/22 · 6.8% · 35 | 3/11 · 42.1% · 1164 | 17/22 · 23.7% · 19 | 15/22 · 26.0% · 17 |
| Rag mill | 15/22 · 22.4% · 73 | 0/14 · 35.1% · 731 | 0/22 · 50.3% · 160 | 2/22 · 25.0% · 67 |
| Dry Dock 12 | 20/22 · 28.9% · 122 | 12/16 · 38.7% · 727 | 19/22 · 38.4% · 151 | 21/22 · 29.6% · 291 |
| The thaw line | 15/22 · 23.7% · 30 | 4/16 · 27.7% · 839 | 5/22 · 25.0% · 46 | 0/22 · 28.2% · 26 |

- Ropewalk and Dry Dock gave both alternatives frequent close calls in the desired band. Dry Dock B still carried 291 scrap to Victory, the most of any winning order.
- Limekiln B stopped every wave short of 60%. Rag mill A and The thaw line B each stopped 21 of 22 waves short. Rag mill A spent half its time with no legal target. Rag mill B let 18 waves pass 80%, yet held every unit of water. The alternate orders do **not** all meet GOOD’s pressure target.
- The four-post script deliberately leaves scrap unspent. It tests the difficulty of standing still, so its closing cash overstates what a player who keeps building would have.

## Compared with 1.7.1

The [original orders](../1.7.1/Orders.md) were replayed on the current build. The four pilot files and refit order are unchanged from tag `v1.7.1`. The dispatch scripts now select the first eight stops explicitly. The sampler records first contact as well. All purchase steps matched their archived post IDs, timings, tiers, costs and crews. All 32 outcomes and star counts held.

| Stop and wave | Change in this run |
|:--|:--|
| Limekiln 18 | WEAK let one additional Glider through and collected one less scrap. Reserve stayed at 5. A reached 73.0%, up from 70.7%. |
| Salt 17 | B finished 1.6 seconds sooner. |
| Low Tide 18 | A let a Glider through and finished on 7 water and 29 scrap, down from 8 and 30. |
| Ropewalk 12 | B had 0.1 seconds less quiet time. |

The comparison uses the archived [GOOD and WEAK receipts](../1.7.1/Shifts.json) and [alternate receipts](../1.7.1/Orders.json). These are deterministic scripts. A win establishes a working build. Judging enjoyment and novice success still calls for human play.
