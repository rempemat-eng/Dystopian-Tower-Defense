# 1.7.0 · Where the defence comes under pressure

This is a playtest with fixed input scripts. It measures the opportunities to make decisions. Enjoyment and first-time comprehension still need people at the controls. [All 160 decisions and receipts](Ledger.md) · [Alternative orders](Orders.md) · [Full run data](Shifts.json)

### How close did the convoys get?

The recorder observes the same game objects as the player every 0.1 combat seconds. It measures progress from each launch grade to the depot along the route, including the return on a doubled road. A depot arrival counts as 100% even if the wave cap has already sealed the gate. Nearest save is the smallest remaining distance on a wave that kept all its reserve. For the band column, the denominator includes **every** wave. A near miss above 80% falls outside the target too. Thirds show mean furthest progress with the last eight waves grouped on the 22-wave stops. Easy streak counts consecutive waves stopping short of halfway.

| Stop | 60–80% clean | Reach by third | Nearest save | Easy streak | Loss waves in 1.6.2 → 1.7.0 | Final reach |
|---|---:|---|---:|---:|---|---:|
| Deadwater Pass | 14/18 | 38% / 75% / 72% | W12 · 28.7 m | 2 | none → none | 70.3% |
| Limekiln Cut | 13/18 | 69% / 59% / 61% | W2 · 36.2 m | 0 | 4, 18 → 4 | 62.7% |
| Salt Exchange | 12/18 | 70% / 59% / 72% | W14 · 34.2 m | 1 | 4, 8, 12 → 4, 6, 18 | 100.0% |
| Low Tide Works | 14/18 | 63% / 75% / 64% | W18 · 42.1 m | 0 | 9 → 9, 11 | 68.7% |
| Ropewalk | 14/22 | 51% / 61% / 68% | W22 · 13.9 m | 2 | 4 → none | 82.9% |
| Rag mill | 15/22 | 65% / 81% / 80% | W8 · 11.1 m | 2 | 4, 22 → 14, 22 | 100.0% |
| Dry Dock 12 | 19/22 | 71% / 73% / 72% | W22 · 3.4 m | 0 | 11 → 11 | 94.4% |
| The thaw line | 14/22 | 52% / 62% / 67% | W19 · 35.0 m | 2 | 9 → 22 | 100.0% |

Strict target reached on **115 of 160** waves.

### Downtime and buying

Quiet counts all traffic time with no valid target for any placed post. That includes entering, waiting for a legal target during a blind, and travelling between crews. It excludes reloading when a target is in range. Empty measures time without a vehicle on the road. The longest quiet interval is followed by its wave number. Money is the peak and closing balance at wave boundaries, after crediting income. These runs used **zero** spells, reserve purchases, retries or Training stamps on every stop, so none of the pressure is being masked by emergency spending.

| Stop | Quiet | Empty | Longest gap | Waves buying | Longest saving streak | Spent | Peak / closing scrap | Wrecks banked |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 18.8% | 29.8 s | 12.2 s · W13 | 16/18 | 1 | 2005 | 177 / 103 | 39 |
| Limekiln Cut | 20.0% | 1.8 s | 9.3 s · W8 | 14/18 | 1 | 1840 | 231 / 229 | 43 |
| Salt Exchange | 16.0% | 3.3 s | 7.3 s · W15 | 16/18 | 1 | 1858 | 162 / 142 | 23 |
| Low Tide Works | 24.4% | 1.8 s | 12.0 s · W6 | 15/18 | 1 | 1896 | 209 / 107 | 31 |
| Ropewalk | 8.8% | 11.8 s | 8.9 s · W1 | 19/22 | 1 | 2498 | 196 / 9 | 43 |
| Rag mill | 23.0% | 2.2 s | 7.4 s · W3 | 19/22 | 1 | 1937 | 146 / 70 | 35 |
| Dry Dock 12 | 28.3% | 2.2 s | 14.1 s · W4 | 18/22 | 2 | 2241 | 161 / 19 | 44 |
| The thaw line | 25.1% | 2.2 s | 14.9 s · W18 | 17/22 | 2 | 2007 | 187 / 59 | 34 |

### Which purchases earned space?

The refits shown below are all the branches actually purchased by GOOD. Issue counts a new post. A first action ending at a refit includes a purchase and that refit. The ledger records the last state reached by each affected post in the wave. Q and E are the left and right paths.

- **Deadwater Pass**  Ratchet E2/E3/Issue/Q2, Stovepipe Issue/Q2/Q3, Tow hook E2/E3/Issue.
- **Limekiln Cut**  Ratchet E2/E3/Issue, Stovepipe Issue/Q2/Q3, Cloudburst Issue/Q2/Q3, Pitch pot Issue/Q2/Q3.
- **Salt Exchange**  Ratchet E2/E3/Issue, Stovepipe Issue/Q3, Cloudburst E2/E3/Issue, Long sight E2/E3/Issue, Tow hook Issue/Q2/Q3.
- **Low Tide Works**  Ratchet E2/E3/Issue/Q2/Q3, Stovepipe Issue/Q2/Q3, Cloudburst E2/E3/Issue.
- **Ropewalk**  Ratchet E2/E3/Issue/Q2/Q3, Line gang Issue/Q3, Long sight E2/E3/Issue/Q2/Q3, Stovepipe Issue/Q2/Q3, Stand scale Q2/Q3, Stop block E2/E3.
- **Rag mill**  Ratchet E2/E3/Issue/Q2/Q3, Night watch E2/E3/Issue, Long sight Issue/Q2/Q3, Rag picker Issue/Q2/Q3, Shift bell Q2/Q3, Stovepipe Issue/Q2.
- **Dry Dock 12**  Ratchet Issue/Q2/Q3, Checkweigher Issue/Q2/Q3, Mooring post Issue/Q2/Q3, Stovepipe Issue/Q2/Q3, Long sight Issue/Q2/Q3.
- **The thaw line**  Ratchet E2/E3/Issue/Q2/Q3, Condenser Issue/Q2/Q3, Gritter E2/Issue, Long sight E2/E3/Issue, Stovepipe Issue/Q2/Q3.

GOOD passed over Road comb, Bottle rack, Standpipe, Blade crew, Gun nest. It used 20 of 42 branch directions. A script buying the same counter repeatedly cannot prove the other branch is worthless. The [alternate orders](Orders.md) show which substitutes won an entire campaign shift.

### Pressure is one part of the result

From 66 clean approaches to 115, the biggest gain is having a reason to watch between the bosses. The Cut now has no run of waves stopping before halfway. Rag mill has 15 in band and about 23% quiet, against one and roughly 58% before. The first stretch of Salt can still punish a missed aircraft counter, especially wave four. The Pass, Cut, Works and Dock have lower mean reach in the final third than in at least one earlier third. Dry Dock's last machine still reaches 94% of the road. The mean and the single closest call answer different questions.

[One crew off duty](Roster.md#paid-absence-checks) and [one crew only](Orders.md) both matter. A single script of Ratchets clears all eight, with three stars on three. That makes it a forgiving answer. The mixed solutions earn more stars. On the Cut 229 scrap remains after the last payment. The last reward cannot help in that battle. On Ropewalk only nine remains. On the ice road the trained line still has relatively easy middle waves. See [the separate trained replays](Ranks.md).
