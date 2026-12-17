# 1.7.2 · Where the defence comes under pressure

This is a playtest with fixed input scripts. It measures the opportunities to make decisions. Enjoyment and first-time comprehension still need people at the controls. [All 160 decisions and receipts](Ledger.md) · [Alternative orders](Orders.md) · [Full run data](Shifts.json)

### How close did the convoys get?

The recorder observes the same game objects as the player every 0.1 combat seconds. It measures progress from each launch grade to the depot along the route, including the return on a doubled road. A depot arrival counts as 100% even if the wave cap has already sealed the gate. Nearest save is the smallest remaining distance on a wave that kept all its reserve. For the band column, the denominator includes **every** wave. A near miss above 80% falls outside the target too. Thirds show mean furthest progress with the last eight waves grouped on the 22-wave stops. Easy streak counts consecutive waves stopping short of halfway.

| Stop | 60–80% clean | Reach by third | Nearest save | Easy streak | Loss waves in 1.7.0 → 1.7.2 | Final reach |
|---|---:|---|---:|---:|---|---:|
| Deadwater Pass | 13/18 | 46% / 69% / 72% | W5 · 26.4 m | 2 | none → none | 74.8% |
| Limekiln Cut | 14/18 | 76% / 61% / 61% | W6 · 16.1 m | 0 | 4 → 4 | 61.5% |
| Salt Exchange | 11/18 | 70% / 68% / 73% | W18 · 5.3 m | 1 | 4, 6, 18 → 4, 5, 8 | 95.3% |
| Low Tide Works | 14/18 | 64% / 72% / 80% | W17 · 23.1 m | 0 | 9, 11 → 9, 13, 18 | 100.0% |
| Ropewalk | 15/22 | 57% / 62% / 70% | W22 · 11.0 m | 1 | none → none | 86.4% |
| Rag mill | 15/22 | 66% / 81% / 83% | W10 · 9.7 m | 2 | 14, 22 → 14, 20, 22 | 100.0% |
| Dry Dock 12 | 20/22 | 70% / 77% / 74% | W10 · 12.2 m | 0 | 11 → 11, 22 | 100.0% |
| The thaw line | 15/22 | 55% / 66% / 75% | W19 · 19.2 m | 2 | 22 → 22 | 100.0% |

Strict target reached on **117 of 160** waves.

### Downtime and buying

Quiet counts all traffic time with no valid target for any placed post. That includes entering, waiting for a legal target during a blind, and travelling between crews. It excludes reloading when a target is in range. Empty measures time without a vehicle on the road. The longest quiet interval is followed by its wave number. Money is the peak and closing balance at wave boundaries, after crediting income. These runs used **zero** spells, reserve purchases, retries or Training stamps on every stop, so none of the pressure is being masked by emergency spending.

| Stop | Quiet | Empty | Longest gap | Waves buying | Longest saving streak | Spent | Peak / closing scrap | Wrecks banked |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 19.6% | 33.1 s | 15.5 s · W9 | 16/18 | 1 | 2093 | 183 / 63 | 39 |
| Limekiln Cut | 19.0% | 1.8 s | 9.3 s · W8 | 15/18 | 1 | 1954 | 158 / 79 | 42 |
| Salt Exchange | 16.8% | 2.9 s | 9.8 s · W7 | 16/18 | 1 | 1922 | 162 / 55 | 23 |
| Low Tide Works | 22.9% | 1.8 s | 10.0 s · W5 | 15/18 | 1 | 1918 | 209 / 96 | 32 |
| Ropewalk | 6.8% | 5.0 s | 8.9 s · W1 | 21/22 | 1 | 2128 | 196 / 35 | 45 |
| Rag mill | 22.4% | 2.2 s | 7.4 s · W3 | 18/22 | 1 | 1933 | 103 / 73 | 35 |
| Dry Dock 12 | 28.9% | 2.2 s | 14.0 s · W4 | 18/22 | 1 | 2137 | 181 / 122 | 44 |
| The thaw line | 23.8% | 2.2 s | 14.9 s · W18 | 18/22 | 1 | 2093 | 168 / 30 | 36 |

### Which purchases earned space?

The refits shown below are all the branches actually purchased by GOOD. Issue counts a new post. Each purchased step is shown separately in the ledger. This roll-up lists the unique steps used by each job. The supplied Ratchet costs nothing and appears here only after another gun or a refit is bought. Q and E are the left and right paths.

- **Deadwater Pass**  Stovepipe Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/E1/E2/E3, Tow hook Issue/II/III/E1/E2/E3.
- **Limekiln Cut**  Stovepipe Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/Q1/E1/E2/E3, Cloudburst Issue/II/III/Q1/Q2/Q3, Pitch pot Issue/II/III/Q1/Q2.
- **Salt Exchange**  Stovepipe Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/E1/E2/E3, Cloudburst Issue/II/III/E1/E2/E3, Long sight Issue/II/III/E1/E2/E3, Tow hook Issue/II/III/Q1.
- **Low Tide Works**  Stovepipe Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/Q1/Q2/Q3/E1, Cloudburst Issue/II/III/E1/E2/E3.
- **Ropewalk**  Line gang Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/Q1/Q2/Q3/E1/E2/E3, Long sight Issue/II/III, Stovepipe Issue/II/III/Q1/Q2/Q3, Stand scale Issue/II/III/Q1/Q2/Q3, Blade crew Issue/II/III/Q1.
- **Rag mill**  Night watch Issue/II/III/E1/E2/E3, Long sight Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/Q1/Q2/Q3/E1/E2/E3, Rag picker Issue/II/III/Q1/Q2/Q3, Gun nest Issue/II/III/Q1.
- **Dry Dock 12**  Checkweigher Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/Q1/Q2/Q3, Mooring post Issue/II/III/Q1, Stovepipe Issue/II/III/Q1/Q2/Q3, Long sight Issue/II/III/Q1/Q2/Q3.
- **The thaw line**  Condenser Issue/II/III/Q1/Q2/Q3, Ratchet Issue/II/III/Q1/Q2/Q3/E1/E2/E3, Gritter Issue, Long sight Issue/II/III/E1/E2/E3, Stovepipe Issue/II/III/Q1/Q2/Q3.

GOOD passed over Road comb, Bottle rack, Standpipe. It used 19 of 38 branch directions. A script buying the same counter repeatedly cannot prove the other branch is worthless. The [alternate orders](Orders.md) show which substitutes won an entire campaign shift.
