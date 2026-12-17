# 1.6.2 · Where the defence comes under pressure

This is a playtest with fixed input scripts. It measures the opportunities to make decisions. Enjoyment and first-time comprehension still need people at the controls. [All 160 decisions and receipts](Ledger.md) · [Alternative orders](Orders.md) · [Full run data](Shifts.json)

### How close did the convoys get?

The recorder observes the same game objects as the player every 0.1 combat seconds. It measures progress from each launch grade to the depot along the route, including the return on a doubled road. A depot arrival counts as 100% even if the wave cap has already sealed the gate. Nearest save is the smallest remaining distance on a wave that kept all its reserve. For the band column, the denominator includes **every** wave. A near miss above 80% falls outside the target too. Thirds show mean furthest progress with the last eight waves grouped on the 22-wave stops. Easy streak counts consecutive waves stopping short of halfway.

| Stop | 60–80% clean | Reach by third | Nearest save | Easy streak | Loss waves in 1.6.1 → 1.6.2 | Final reach |
|---|---:|---|---:|---:|---|---:|
| Deadwater Pass | 8/18 | 41% / 71% / 78% | W13 · 24.3 m | 2 | none → none | 76.5% |
| Limekiln Cut | 1/18 | 47% / 36% / 55% | W17 · 23.7 m | 12 | 4, 9 → 4, 18 | 100.0% |
| Salt Exchange | 3/18 | 47% / 68% / 66% | W18 · 21.1 m | 2 | 4, 9 → 4, 8, 12 | 81.6% |
| Low Tide Works | 10/18 | 53% / 67% / 61% | W18 · 21.9 m | 2 | 6, 9 → 9 | 83.7% |
| Ropewalk | 13/22 | 66% / 60% / 71% | W22 · 13.3 m | 1 | 4 → 4 | 83.5% |
| Rag mill | 1/22 | 87% / 68% / 79% | W2 · 2.1 m | 1 | 4, 6 → 4, 22 | 100.0% |
| Dry Dock 12 | 20/22 | 71% / 73% / 70% | W4 · 11.2 m | 0 | 6 → 11 | 78.7% |
| The thaw line | 10/22 | 52% / 75% / 77% | W14 · 5.4 m | 2 | 6, 7, 8 → 9 | 85.7% |

Strict target reached on **66 of 160** waves.

### Downtime and buying

Quiet counts all traffic time with no valid target for any placed post. That includes entering, waiting for a legal target during a blind, and travelling between crews. It excludes reloading when a target is in range. Empty measures time without a vehicle on the road. The longest quiet interval is followed by its wave number. Money is the peak and closing balance at wave boundaries, after crediting income. These runs used **zero** spells, reserve purchases, retries or Training stamps on every stop, so none of the pressure is being masked by emergency spending.

| Stop | Quiet | Empty | Longest gap | Waves buying | Longest saving streak | Spent | Peak / closing scrap | Wrecks banked |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 18.0% | 29.8 s | 11.8 s · W5 | 15/18 | 1 | 2005 | 177 / 90 | 40 |
| Limekiln Cut | 27.1% | 1.8 s | 9.3 s · W8 | 14/18 | 1 | 1959 | 243 / 121 | 42 |
| Salt Exchange | 18.3% | 11.8 s | 11.2 s · W6 | 16/18 | 1 | 1905 | 167 / 100 | 23 |
| Low Tide Works | 33.4% | 22.5 s | 15.1 s · W5 | 14/18 | 2 | 1856 | 226 / 112 | 32 |
| Ropewalk | 42.2% | 3.0 s | 10.7 s · W4 | 17/22 | 1 | 2428 | 226 / 146 | 45 |
| Rag mill | 58.4% | 6.8 s | 18.3 s · W5 | 16/22 | 1 | 1905 | 126 / 51 | 34 |
| Dry Dock 12 | 33.7% | 2.2 s | 14.1 s · W4 | 18/22 | 1 | 2241 | 137 / 49 | 43 |
| The thaw line | 34.6% | 2.2 s | 11.9 s · W13 | 16/22 | 1 | 2095 | 119 / 103 | 34 |

### Which purchases earned space?

The refits shown below are all the branches actually purchased by GOOD. Issue counts a new post. A first action ending at a refit includes a purchase and that refit. The ledger records the last state reached by each affected post in the wave. Q and E are the left and right paths.

- **Deadwater Pass**  Ratchet E2/E3/Issue/Q2, Stovepipe Issue/Q2/Q3, Tow hook E2/E3/Issue.
- **Limekiln Cut**  Ratchet E2/E3/Issue, Stovepipe E2/E3/Issue/Q2/Q3, Pitch pot Issue/Q2/Q3.
- **Salt Exchange**  Ratchet Issue/Q2/Q3, Stovepipe Issue/Q3, Cloudburst Issue/Q2/Q3, Tow hook Issue/Q2/Q3, Long sight E2/E3/Issue.
- **Low Tide Works**  Ratchet Issue/Q2/Q3, Stovepipe Issue/Q3, Cloudburst E2/E3, Bottle rack Issue/Q2/Q3, Standpipe Issue/Q2.
- **Ropewalk**  Ratchet E2/E3/Issue/Q2/Q3, Line gang Issue/Q3, Stand scale E2/E3/Issue, Stovepipe Issue/Q2/Q3, Long sight Issue/Q2/Q3, Stop block E2/E3.
- **Rag mill**  Ratchet E2/E3/Issue/Q2/Q3, Shift bell Issue/Q2/Q3, Rag picker E2/Issue, Long sight Issue/Q2/Q3, Tow hook E2/E3/Issue.
- **Dry Dock 12**  Ratchet Issue/Q2/Q3, Checkweigher Issue/Q2/Q3, Mooring post Issue/Q2/Q3, Stovepipe Issue/Q2/Q3, Long sight Issue/Q2/Q3.
- **The thaw line**  Ratchet E2/E3/Issue/Q2/Q3, Condenser Issue/Q2/Q3, Gritter E3/Issue, Long sight E2/E3/Issue, Stovepipe Issue/Q2/Q3.

GOOD passed over Road comb, Night watch, Blade crew, Gun nest. It used 22 of 42 branch directions. A script buying the same counter repeatedly cannot prove the other branch is worthless. The [alternate orders](Orders.md) show which substitutes won an entire campaign shift.

### Where the curve works and where it misses

The timing, purchase cadence, spell-free wins and build diversity hold. The reach target remains a miss. The last third has the highest mean reach at the Pass, the Cut, Ropewalk and the thaw line. At the other stops a mid-level breach can make the middle mean larger. A close save and a gate hit are recorded separately so the cap cannot make a lost convoy look like a clean stop.

| Stop | Decision and revision | Remaining weakness |
|---|---|---|
| Deadwater Pass | The longer opening pack in wave 5 sends a bike back through the junction at 81%, up from 31%, with the same cash. Choose between a second crossing gun and slowing the Bowser. The final six keep coming back. | The second firing line is just beyond 80%. A mortar-only defence can still save every unit here. |
| Limekiln Cut | Twin Tippers lead the convoy across the merge. Backing off the opening Glider pack recovered five water after a harder test fell to 13. The last two trains now pass the mortar bank. | Biggest miss. Twelve successive waves halt before halfway. The last of those keeps valid targets in range for about nine tenths of its duration, so the long reach drought is easy to miss while watching the guns. The automated fan needs a fresh pressure test. |
| Salt Exchange | A Bowser arrives just ahead of the Rail jack. Lifting its wreck opens the line. Leaving it can delay the machine. I reverted a tighter midpoint escort that cut reserve to 11. | The second firing pass stops several convoys just short of 60%. The four-post player fails as early as wave 6. |
| Low Tide Works | The tide lets a Tender through a jam when the pump is on the wrong bank. The final convoy gets farther than any other clean save. | Crossing between firing positions creates quiet intervals of 15 and 14 seconds in waves 5 and 6. |
| Ropewalk | The head tractor tests the table. Trading late cart groups for Glider escorts makes the last four waves reach 80%, 72%, 83% and 84%. Less salvage drops the closing balance from 399 to 146. | The final build can still hold 18 water. The WEAK position collapses at wave 10. |
| Rag mill | Changing the escorts cut the quiet part of wave 6 from 20.4 to 6.8 seconds. A Skin cart cost one alternative the last wave. Stand scale between the two approaches saved that order. | The first guns and gate post leave a long gap between the blinds. Some early waves get within three metres. Wave 5 still has 18.3 seconds without a legal target. |
| Dry Dock 12 | The convoy spends the middle of the wave under the lift. Choose between holding a sling and stopping Last Draw, which reached the gate with both trailers gone. A Mooring post saved the second alternate from Pontoon vans. | Best fit for the band. Both alternate orders still saved all 20 diesel, so the final machine needs an eye on it after the placement change. |
| The thaw line | The revised third convoy reaches 61% instead of 44% for the same receipts. The last boiler takes the reserve defence to the last bend. | The late push reads clearly, but a full mortar order also clears untouched. |

### Reproduction

The [campaign check run](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50053913431) measures 48 reference shifts and 33 competing orders. Use Godot 4.7.2 with the imported project. For one stop run `godot --headless -s test/frontier/line/modes_runs.gd -- canal` and `godot --headless -s test/frontier/line/diversity.gd -- canal`. Omit the stop to run the whole line. The samples include the first approach before a target enters range. Each scripted player acts on the same six-tick boundaries at either playback speed. Challenge wave-by-wave results matched 1.6.1. The individual wave cap and the five-wave Infinite milestone schedule are checked separately.

A frame after the midpoint screenshot revealed the Tow mark can touch a reinforced chevron. The next HUD pass will separate those two marks.
