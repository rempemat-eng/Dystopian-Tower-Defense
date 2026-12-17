# First visits and purchase decisions

[Pressure](Fun.md) · [All four orders](pressure/All.csv) · [Ledger](Ledger.md) · [Raw data](Shifts.json)


Times use the combat clock at 60 frames per second, including entry and cleanup, excluding menus, building, cards and pauses. The 2× column comes from a separate run. The sitting estimate adds 30 seconds to read the opening and 15 seconds per later build break at 1×. Stars require a clear, 12 reserve or 18 reserve. A lost run shows its last wave.

| Stop | Hardness / 5 | Waves | GOOD 1× | GOOD 2× | Est. sitting | GOOD left · stars | WEAK left · stars | Challenge 1× / 2× | Challenge reserve |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 1 | 18 | 22:02 | 11:01 | 26:47 | 20 · 3★ | 8 · 1★ | 8:31 / 4:15 | 20 |
| Limekiln Cut | 2 | 18 | 22:43 | 11:21 | 27:28 | 19 · 3★ | 5 · 1★ | 8:19 / 4:10 | 16 |
| Salt Exchange | 3 | 18 | 24:33 | 12:17 | 29:18 | 15 · 2★ | 0 · 0★ (W13) | 8:53 / 4:27 | 11 |
| Low Tide Works | 4 | 18 | 24:40 | 12:20 | 29:25 | 15 · 2★ | 0 · 0★ (W13) | 8:46 / 4:23 | 11 |
| Ropewalk | 3 | 22 | 26:00 | 13:00 | 31:45 | 20 · 3★ | 0 · 0★ (W11) | 8:25 / 4:13 | 14 |
| Rag mill | 4 | 22 | 26:14 | 13:07 | 31:59 | 14 · 2★ | 0 · 0★ (W14) | 8:32 / 4:16 | 14 |
| Dry Dock 12 | 5 | 22 | 28:11 | 14:06 | 33:56 | 12 · 2★ | 0 · 0★ (W16) | 8:43 / 4:22 | 13 |
| The thaw line | 5 | 22 | 28:12 | 14:06 | 33:57 | 14 · 2★ | 0 · 0★ (W16) | 9:43 / 4:51 | 14 |

All 48 clocks use the revised GOOD and WEAK orders or the local Challenge. The two speeds produce identical reserves, salvage, wave-end receipts and pressure samples. GOOD collects scrap and reinvests throughout play. WEAK builds only four posts with at most four refit orders on the original branches, one order per build break. WEAK can buy several steps towards that one goal, paying each listed price. Challenges use GOOD only. [Shifts.json](Shifts.json) stores frame counts, combat seconds and the complete purchase and approach logs. Each receipt lists tenths of a second into the wave, post ID, new step (1–6), branch (−1 before the fork, then 0 for Q or 1 for E) and price. The initial free Ratchet has no receipt. A step confirmed before departure is recorded at time zero.

### Campaign shopping

Prices cover every individual hire and paid upgrade. The starter is free. The final fitting carries the price premium. Every recorded payment was checked against the active crews in the [price sheet](../1.7.1/upgrades/Prices.csv). [Receipts.csv](pressure/Receipts.csv) lists purchases from all four Campaign orders by wave and post. The last column shows the share of posts reaching that final step.

| Stop | Hires | Paid steps | Q or E choices | Total scrap | Upgrades in combat | Q3 or E3 | Share of posts |
|---|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 7 | 29 | 6 | 2093 | 21 | 5/8 | 62% |
| Limekiln Cut | 6 | 30 | 7 | 1954 | 23 | 4/7 | 57% |
| Salt Exchange | 6 | 28 | 6 | 1922 | 25 | 5/7 | 71% |
| Low Tide Works | 6 | 28 | 6 | 1918 | 18 | 5/7 | 71% |
| Ropewalk | 8 | 35 | 7 | 2128 | 31 | 6/9 | 67% |
| Rag mill | 7 | 33 | 7 | 1933 | 27 | 6/8 | 75% |
| Dry Dock 12 | 7 | 36 | 8 | 2137 | 26 | 6/8 | 75% |
| The thaw line | 7 | 34 | 7 | 2093 | 25 | 6/8 | 75% |

No stop exceeded 80% fully upgraded in the GOOD run.
