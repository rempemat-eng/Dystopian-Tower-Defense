# Three campaign orders and single-crew controls

**[All 19 active crews and all eight stops](Spam.md)** · [312 purchase orders](spam/Orders.csv) · [Wave outcomes](spam/Ledger.jsonl)

The last two columns repeat the two historical controls. The full test adds both branch orders for each job and keeps the mixed Ratchet order. Each of its five clears fell below the matching GOOD result.

Each number is the reserve left at the depot, followed by stars earned. Losses show the wave where the depot ran dry. The alternate scripts A and B change crew choices, sites and refits while keeping the first-visit conditions of GOOD. No stamps, training, spells, repairs, future unlocks or retries. Each site is linked to the [per-wave ledger](pressure/All.csv).

| Stop | GOOD | A | B | Ratchet only | Stovepipe only |
|---|---:|---:|---:|---:|---:|
| [Deadwater Pass](pressure/deadwater.md) | 20 · 3★ | 18 · 3★ | 16 · 2★ | Lost on 17 | 16 · 2★ |
| [Limekiln Cut](pressure/limekiln.md) | 19 · 3★ | 17 · 2★ | 20 · 3★ | Lost on 17 | Lost on 18 |
| [Salt Exchange](pressure/salt.md) | 15 · 2★ | 8 · 1★ | 5 · 1★ | Lost on 16 | Lost on 16 |
| [Low Tide Works](pressure/coast.md) | 15 · 2★ | 8 · 1★ | 4 · 1★ | Lost on 14 | Lost on 14 |
| [Ropewalk](pressure/canal.md) | 20 · 3★ | 3 · 1★ | 9 · 1★ | Lost on 18 | Lost on 4 |
| [Rag mill](pressure/mill.md) | 14 · 2★ | 14 · 2★ | 20 · 3★ | Lost on 17 | Lost on 11 |
| [Dry Dock 12](pressure/dock.md) | 12 · 2★ | 20 · 3★ | 20 · 3★ | Lost on 16 | Lost on 4 |
| [The thaw line](pressure/thaw.md) | 14 · 2★ | 14 · 2★ | 19 · 3★ | Lost on 15 | Lost on 15 |

**16 of 16 alternate orders cleared their stop.** On the Pass the Tow hook-only order was tested as well (Lost on 8).
**8 of 8 stops** had three winning lineups with different crews. A different refit alone does not count.

## Pressure by order

The first number counts waves that kept their reserve with the furthest cab between 60% and 80% along the road. The percentage measures combat time without a target for any placed crew. Each order includes every wave it reached, even a defeat. An early kill can reduce the first number, as can repeated leaks. The last column lists the waves that cost reserve. [Detailed reach by wave](pressure/All.csv) separates these outcomes.

| Stop | GOOD | A | B | Leaks in A / B |
|---|---:|---:|---:|---|
| Deadwater Pass | 13/18 · 20% | 3/18 · 26% | 5/18 · 17% | 8, 16 / 18 |
| Limekiln Cut | 14/18 · 19% | 6/18 · 32% | 0/18 · 31% | 4, 6 / None |
| Salt Exchange | 11/18 · 17% | 4/18 · 18% | 1/18 · 14% | 4, 5, 6, 8, 11, 17, 18 / 6, 7, 16, 18 |
| Low Tide Works | 14/18 · 23% | 8/18 · 23% | 3/18 · 21% | 5, 6, 9, 11 / 1, 2, 13, 18 |
| Ropewalk | 15/22 · 7% | 17/22 · 24% | 15/22 · 26% | 11, 18, 19, 20, 21 / 11, 20, 22 |
| Rag mill | 15/22 · 22% | 0/22 · 50% | 2/22 · 25% | 22 / None |
| Dry Dock 12 | 20/22 · 29% | 19/22 · 38% | 21/22 · 30% | None / None |
| The thaw line | 15/22 · 24% | 5/22 · 25% | 0/22 · 28% | 22 / 22 |

## Four crews under review

Ropewalk B pairs Gun nests with the Blade crew. Rag mill B lights the return for a rifle and guards a second approach with a Road comb. The table uses only crews actually hired. A hired specialist is evidence that the combination works. On its own that says little about the value of the specialist.

The omission replays keep that same six-job loadout, skip every purchase and refit of the listed crew, and spend the resulting cash on the remaining queue as soon as possible. The other crews can be hired and refitted earlier. This tests one specific sequence of buys at these locations. Another order can do better.

| Crew | Stop · B | First hire | Final posts | Normal | Without this crew | Change in reserve |
|---|---|---:|---|---:|---:|---:|
| Blade crew | Ropewalk | 2 | Blade crew Q3 | 9 · 1★ | 14 · 2★ | +5 |
| Gun nest | Ropewalk | 1 | Gun nest Q3, Gun nest III | 9 · 1★ | Lost on 7 | -9 |
| Night watch | Rag mill | 1 | Night watch E3 | 20 · 3★ | 20 · 3★ | 0 |
| Road comb | Rag mill | 11 | Road comb Q3 | 20 · 3★ | 16 · 2★ | -4 |

[Omission records](Without.json) show the resulting posts, scrap, stars and unfilled order counts. A loss has zero reserve, even if a later wave was never reached. Positive changes favour the alternative buys on this route.

## What the same-crew orders tell us

- **Ratchets only** cleared 0 of 8. No three-star finishes.
- **Stovepipes only** cleared 1 of 8. No three-star finishes.

## Choices that changed the result

| Stop | Order A | Order B |
|---|---|---|
| Deadwater Pass | Sell the starter. Two Tow hooks hold the heavy cabs in the firing lanes of the pits. | Skip artillery. Train the Ratchets to hit two targets. Space Tow hooks along the route. |
| Limekiln Cut | Sell the starter for a pit, use an early Gun nest against the light traffic and let Cloudburst cover the flights. | Guard both approaches with Gun nests and Ratchets. |
| Salt Exchange | Trade the starter for a rifle. Keep a pit and a Cloudburst on other pads. | Spend the first pad on Road comb and lean on fast Ratchets for air cover. |
| Low Tide Works | Sell the starter. Hit the queues with two Stovepipes. | Guard the lower road with Standpipe and fast guns. |
| Ropewalk | Cut two carts at once, then hold the road with a rifle and Bottle rack. | Support the Line gang with a Gun nest, then a Blade crew at the towpath elbow. Cloudburst covers the flights. |
| Rag mill | Weigh Skin carts. Use the Gun nest to split fire where the two courts run close. | Light the return for Long sight and slow ground traffic with Road comb. |
| Dry Dock 12 | Cover the merge with Long sight and guard the lift with a Checkweigher. | Put a Mooring post on the lift side. Pitch pot and rifles replace the pit. |
| The thaw line | Use Condenser and Tow hook on the return. | Open two mortar pits on the thaw, with a Gritter late on the shopping list. |

## What the orders actually built

The winning mixed runs use **19 of 19 crews** across their sites. Every crew appeared in a winning mixed run.

II and III are the two upgrades before a branch. Q1 or E1 chooses a side. The last step is Q3 or E3. The last column gives the first order still in the queue, with the number of outstanding orders including that one. Each refit order requests the first branch step or the last and may still take several purchases. An order may end because the player ran out of time, scrap, valid positions or reserve. A queued order does not imply that the player could have afforded or placed it. Numbers after “at” are zero-based site IDs in the simulation. Unused slots in a loadout count only as options, never as purchases.

| Stop · order | Installed at the end | Scrap left | Still queued |
|---|---|---:|---|
| Deadwater Pass · A · Tow yard | 3× Stovepipe Q3, Tow hook E3, Tow hook E2 | 157 | 3 · Tow hook E3 at 6 |
| Deadwater Pass · B · Split watch | 5× Ratchet E3, Tow hook Q3, Tow hook E2 | 81 | 3 · Tow hook E3 at 16 |
| Deadwater Pass · Ratchets only | 3× Ratchet E3, 2× Ratchet Q3, Ratchet Q2 | 9 | 7 · Ratchet Q3 at 15 |
| Deadwater Pass · Tow hooks only | Tow hook Q3, Tow hook E3, Tow hook Q1 | 73 | 13 · Tow hook Q2 at 3 |
| Deadwater Pass · Stovepipes only | 4× Stovepipe Q3, Stovepipe III | 102 | 8 · Stovepipe Q1 at 1 |
| Limekiln Cut · A · Upper siding | Stovepipe Q3, Gun nest E3, Cloudburst E3, Stovepipe E3, Pitch pot Q3, Stovepipe Issue | 26 | 2 · Stovepipe II at 4 |
| Limekiln Cut · B · Nest under the fan | 3× Ratchet E3, Gun nest E3, Gun nest Q3, Cloudburst Q3, Ratchet E2 | 92 | 4 · Ratchet E3 at 11 |
| Limekiln Cut · Ratchets only | 3× Ratchet E3, 3× Ratchet Q3 | 39 | 6 · Buy Ratchet at 11 |
| Limekiln Cut · Stovepipes only | 4× Stovepipe Q3 | 178 | 9 · Buy Stovepipe at 5 |
| Salt Exchange · A · Two rifles | Stovepipe Q3, 2× Long sight E3, Cloudburst Q3, Tow hook Q3 | 70 | 3 · Buy Long sight at 4 |
| Salt Exchange · B · Pressure strip | 2× Ratchet E3, Road comb Q3, Long sight Q3, Tow hook Q3, Long sight E3 | 64 | 3 · Buy Ratchet at 6 |
| Salt Exchange · Ratchets only | 3× Ratchet E3, 2× Ratchet Q3, Ratchet Q2 | 59 | 7 · Ratchet Q3 at 5 |
| Salt Exchange · Stovepipes only | 3× Stovepipe Q3, Stovepipe Q2 | 2 | 10 · Stovepipe Q3 at 4 |
| Low Tide Works · A · Mortar quay | 2× Stovepipe Q3, Cloudburst E3, Bottle rack Q3, Standpipe Q1 | 30 | 1 · Standpipe Q2 at 8 |
| Low Tide Works · B · Push and recover | 4× Ratchet E3, Standpipe Q3, Bottle rack Q3 | 34 | 3 · Buy Tow hook at 10 |
| Low Tide Works · Ratchets only | 3× Ratchet E3, 3× Ratchet Q3 | 5 | 6 · Buy Ratchet at 9 |
| Low Tide Works · Stovepipes only | 3× Stovepipe Q3, Stovepipe Q1 | 18 | 10 · Stovepipe Q2 at 7 |
| Ropewalk · A · Towpath rifles | Ratchet Q3, Line gang E3, Ratchet E3, Long sight Q3, Bottle rack Q3, Tow hook Q3, Ratchet E2 | 19 | 7 · Ratchet E3 at 11 |
| Ropewalk · B · Crossfire | Ratchet Q3, Line gang Q3, Gun nest Q3, Blade crew Q3, Cloudburst Q3, Stovepipe Q3, Gun nest III | 17 | 5 · Gun nest Q1 at 11 |
| Ropewalk · Ratchets only | 3× Ratchet Q3, Ratchet E3, Ratchet III | 9 | 14 · Ratchet E1 at 9 |
| Ropewalk · Stovepipes only | Stovepipe Q3 | 51 | 24 · Buy Stovepipe at 1 |
| Rag mill · A · Weigh both courts | Ratchet E3, Gun nest E3, 2× Ratchet Q3, Stand scale Issue, Road comb Q3, Stovepipe Q2 | 160 | 6 · Stovepipe Q3 at 5 |
| Rag mill · B · Sight on the return | 3× Ratchet Q3, Night watch E3, Long sight Q3, Road comb Q3, Stovepipe Q1 | 67 | 4 · Stovepipe Q2 at 9 |
| Rag mill · Ratchets only | 3× Ratchet Q3, 2× Ratchet E3 | 68 | 9 · Buy Ratchet at 4 |
| Rag mill · Stovepipes only | 2× Stovepipe Q3, Stovepipe Q1 | 14 | 16 · Stovepipe Q2 at 8 |
| Dry Dock 12 · A · Shells at the lift | 2× Ratchet Q3, Long sight Q3, Checkweigher Q3, Stovepipe Q3, Pitch pot Q3, Long sight Q2 | 151 | 4 · Long sight Q3 at 8 |
| Dry Dock 12 · B · Brake and burn | 3× Ratchet Q3, Checkweigher E3, Mooring post Q3, Long sight E3, Pitch pot Q3, 2× Long sight Q3, Ratchet E3 | 291 | Complete |
| Dry Dock 12 · Ratchets only | 2× Ratchet Q3, 3× Ratchet E3 | 19 | 9 · Buy Ratchet at 2 |
| Dry Dock 12 · Stovepipes only | Stovepipe Q3, Stovepipe Issue | 56 | 20 · Stovepipe II at 1 |
| The thaw line · A · Warm return | Ratchet Q3, Condenser E3, Long sight Q3, 2× Ratchet E3, Stovepipe Q3, Tow hook E2 | 46 | 1 · Tow hook E3 at 1 |
| The thaw line · B · Twin pits | 3× Ratchet Q3, 2× Stovepipe Q3, Long sight E3, Gritter III | 26 | 5 · Gritter E1 at 2 |
| The thaw line · Ratchets only | 3× Ratchet Q3, 2× Ratchet E3, Ratchet III | 21 | 8 · Ratchet E1 at 7 |
| The thaw line · Stovepipes only | 3× Stovepipe Q3 | 122 | 15 · Buy Stovepipe at 5 |

## Controls and limits

At Deadwater all three starting jobs get their own run. The Stovepipe-only and Tow hook-only orders sell the supplied Ratchet before the first wave. The other seven roads repeat both the all-Ratchet and all-Stovepipe orders, each from the same initial budget. All orders collect loose scrap and operate available local equipment on the same schedule as GOOD. These are concrete examples from a fixed set of sites, so better placements, refits and spells could produce different results.

## Reproduce

Run `godot --headless -s test/frontier/line/diversity.gd -- all` for the 33 campaign controls or use a filter such as `-- canal a,b,spam`. Run `godot --headless -s test/frontier/line/withhold.gd` for all four omissions or append `-- watch` to skip just Night watch. Run `godot --headless -s test/frontier/line/modes_runs.gd -- deadwater 0 good 1` for a Campaign reference.

[Orders.json](Orders.json) contains each actual loadout, posts at the end as `[job, model level, branch, site]`, and the outstanding purchase queue. Read the exact paid step from work.stages by post ID. Branch −1 precedes the choice, 0 is Q and 1 is E. The western queue uses the letter codes in [defense.gd](../../../test/defense.gd) with a site ID for new posts and a tower ID for upgrades. Eastern orders use `[site, job]` to hire or `[site, branch]` to refit. Each wave row records reserve, scrap, standing posts, paid upgrades, leaks by vehicle, and elapsed control ticks of up to 0.1 seconds each.
