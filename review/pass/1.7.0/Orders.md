# Three campaign orders and single-crew controls

Each number is the reserve left at the depot, followed by stars earned. Losses show the wave where the depot ran dry. The alternate scripts A and B change crew choices, sites and refits while keeping the first-visit conditions of GOOD. No stamps, training, spells, repairs, future unlocks or retries. Each site is linked to the [per-wave ledger](pressure/All.csv).

| Stop | GOOD | A | B | Ratchet only | Stovepipe only |
|---|---:|---:|---:|---:|---:|
| [Deadwater Pass](pressure/deadwater.md) | 20 · 3★ | 19 · 3★ | 20 · 3★ | 20 · 3★ | 20 · 3★ |
| [Limekiln Cut](pressure/limekiln.md) | 19 · 3★ | 17 · 2★ | 20 · 3★ | 20 · 3★ | Lost on 18 |
| [Salt Exchange](pressure/salt.md) | 14 · 2★ | 11 · 1★ | 2 · 1★ | 14 · 2★ | Lost on 12 |
| [Low Tide Works](pressure/coast.md) | 17 · 2★ | 17 · 2★ | 4 · 1★ | 12 · 2★ | Lost on 14 |
| [Ropewalk](pressure/canal.md) | 20 · 3★ | 19 · 3★ | 14 · 2★ | 14 · 2★ | Lost on 4 |
| [Rag mill](pressure/mill.md) | 16 · 2★ | 14 · 2★ | 20 · 3★ | 20 · 3★ | Lost on 11 |
| [Dry Dock 12](pressure/dock.md) | 14 · 2★ | 20 · 3★ | 20 · 3★ | 14 · 2★ | Lost on 6 |
| [The thaw line](pressure/thaw.md) | 14 · 2★ | 14 · 2★ | 20 · 3★ | 12 · 2★ | 20 · 3★ |

**16 of 16 alternate orders cleared their stop.** On the Pass the Tow hook-only order was tested as well (Lost on 8).
**8 of 8 stops** had three winning lineups with different crews. A different refit alone does not count.

## Four crews under review

Ropewalk B pairs Gun nests with the Blade crew. Rag mill B lights the return for a rifle and guards a second approach with a Road comb. The table uses only crews actually hired. A hired specialist is evidence that the combination works. On its own that says little about the value of the specialist.

The omission replays keep that same six-job loadout, skip every purchase and refit of the listed crew, and spend the resulting cash on the remaining queue as soon as possible. The other crews can be hired and refitted earlier. This tests one specific sequence of buys at these locations. Another order can do better.

| Crew | Stop · B | First hire | Final posts | Normal | Without this crew | Change in reserve |
|---|---|---:|---|---:|---:|---:|
| Blade crew | Ropewalk | 2 | Blade crew Q3, Blade crew | 14 · 2★ | 11 · 1★ | -3 |
| Gun nest | Ropewalk | 1 | 2× Gun nest Q3 | 14 · 2★ | Lost on 7 | -14 |
| Night watch | Rag mill | 1 | Night watch E3 | 20 · 3★ | 20 · 3★ | 0 |
| Road comb | Rag mill | 9 | Road comb Q3 | 20 · 3★ | 18 · 3★ | -2 |

[Omission records](Without.json) show the resulting posts, scrap, stars and unfilled order counts. A loss has zero reserve, even if a later wave was never reached. Positive changes favour the alternative buys on this route.

**Purchase order and placement mattered.** The initial B orders at `046924a3` placed Blade crew late, after the Stovepipe refits, and the Road comb at the mill depot, beyond most of the guns. Ropewalk finished with 11 both with and without the saw. Rag mill finished with 16, or 18 if the strip was skipped. Omitting Gun nest lost Ropewalk on wave 21. Omitting Night watch left 10 at the mill. These outcomes prompted an earlier blade purchase and a strip nearer the rifle. They are a warning against buying a specialist without planning the coverage.

## What the same-crew orders tell us

- **Ratchets only** cleared 8 of 8. Three stars on Deadwater Pass, Limekiln Cut, Rag mill.
- **Stovepipes only** cleared 2 of 8. Three stars on Deadwater Pass, The thaw line.

## Choices that changed the result

| Stop | Order A | Order B |
|---|---|---|
| Deadwater Pass | Sell the starter. Two Tow hooks hold the heavy cabs in the firing lanes of the pits. | Skip artillery. Train the Ratchets to hit two targets. Space Tow hooks along the route. |
| Limekiln Cut | Sell the starter for a pit, use an early Gun nest against the light traffic and let Cloudburst cover the flights. | Guard both approaches with Gun nests and Ratchets. |
| Salt Exchange | Trade the starter for a rifle. Keep a pit and a Cloudburst on other pads. | Spend the first pad on Road comb and lean on fast Ratchets for air cover. |
| Low Tide Works | Sell the starter. Hit the queues with two Stovepipes. | Guard the lower road with Standpipe and fast guns. |
| Ropewalk | Cut two carts at once, then hold the road with a rifle and Bottle rack. | Support the Line gang with a Gun nest, then a Blade crew at the towpath elbow. Cloudburst covers the flights. |
| Rag mill | Weigh Skin carts and catch drays where the two courts run close. | Light the return for Long sight and slow ground traffic with Road comb. |
| Dry Dock 12 | Cover the merge with Long sight and guard the lift with a Checkweigher. | Put a Mooring post on the lift side. Pitch pot and rifles replace the pit. |
| The thaw line | Use Condenser and Tow hook on the return. | Cover the thaw with two mortar pits and a Gritter. |

## What the orders actually built

The winning mixed runs use **21 of 21 crews** across their sites. Every crew appeared in a winning mixed run.

A crew name on its own means issue level. Q and E name the two refit paths and 2 or 3 is the installed level. The last column gives the first order still in the queue, with the number of outstanding purchases including that one. An order may end because the player ran out of time, scrap, valid positions or reserve. A queued order does not imply that the player could have afforded or placed it. Numbers after “at” are zero-based site IDs in the simulation. Unused slots in a loadout count only as options, never as purchases.

| Stop · order | Installed at the end | Scrap left | Still queued |
|---|---|---:|---|
| Deadwater Pass · A · Tow yard | 3× Stovepipe Q3, 2× Tow hook E3, Stovepipe Q2 | 80 | Complete |
| Deadwater Pass · B · Split watch | 5× Ratchet E3, Tow hook Q3, Tow hook E3, Tow hook E2 | 81 | Complete |
| Deadwater Pass · Ratchets only | 4× Ratchet E3, 4× Ratchet Q3 | 71 | Complete |
| Deadwater Pass · Tow hooks only | 2× Tow hook Q3, Tow hook E3 | 53 | 12 · Buy Tow hook at 5 |
| Deadwater Pass · Stovepipes only | 5× Stovepipe Q3 | 90 | 6 · Buy Stovepipe at 6 |
| Limekiln Cut · A · Upper siding | Stovepipe Q3, Gun nest E3, Cloudburst E3, Stovepipe E3, Pitch pot Q3, Stovepipe Q2 | 118 | 1 · Stovepipe Q3 at 4 |
| Limekiln Cut · B · Nest under the fan | 4× Ratchet E3, Gun nest E3, Gun nest Q3, Cloudburst Q3, Ratchet E2 | 104 | 1 · Ratchet E3 at 9 |
| Limekiln Cut · Ratchets only | 4× Ratchet E3, 4× Ratchet Q3 | 172 | Complete |
| Limekiln Cut · Stovepipes only | 4× Stovepipe Q3, Stovepipe Q2 | 196 | 7 · Stovepipe Q3 at 5 |
| Salt Exchange · A · Two rifles | Stovepipe Q3, 2× Long sight E3, Cloudburst Q3, Tow hook Q3, Long sight | 173 | 2 · Long sight Q2 at 4 |
| Salt Exchange · B · Pressure strip | 3× Ratchet E3, Road comb Q3, Long sight Q3, Tow hook Q3, Long sight E3 | 72 | Complete |
| Salt Exchange · Ratchets only | 4× Ratchet E3, 4× Ratchet Q3 | 86 | Complete |
| Salt Exchange · Stovepipes only | 3× Stovepipe Q3 | 80 | 12 · Buy Stovepipe at 4 |
| Low Tide Works · A · Mortar quay | 2× Stovepipe Q3, Cloudburst E3, Bottle rack Q3, Standpipe Q3 | 96 | Complete |
| Low Tide Works · B · Push and recover | 4× Ratchet E3, Standpipe Q3, Bottle rack Q3, Tow hook | 130 | 2 · Tow hook Q2 at 10 |
| Low Tide Works · Ratchets only | 4× Ratchet E3, 4× Ratchet Q3 | 187 | Complete |
| Low Tide Works · Stovepipes only | 3× Stovepipe Q3, Stovepipe Q2 | 161 | 10 · Stovepipe Q3 at 7 |
| Ropewalk · A · Towpath rifles | Ratchet Q3, Line gang E3, 2× Ratchet E3, Long sight Q3, Bottle rack Q3, Tow hook Q3, Long sight | 85 | 5 · Long sight Q2 at 5 |
| Ropewalk · B · Crossfire | Ratchet Q3, Line gang Q3, 2× Gun nest Q3, Blade crew Q3, Cloudburst Q3, Stovepipe Q3, Blade crew | 7 | 2 · Blade crew E2 at 4 |
| Ropewalk · Ratchets only | 3× Ratchet Q3, 3× Ratchet E3, Ratchet | 2 | 8 · Ratchet E2 at 11 |
| Ropewalk · Stovepipes only | Stovepipe Q3 | 100 | 24 · Buy Stovepipe at 1 |
| Rag mill · A · Weigh both courts | Ratchet E3, Shift bell E3, 3× Ratchet Q3, Stand scale Q2, Road comb Q3, Stovepipe Q3 | 94 | 1 · Stand scale Q3 at 3 |
| Rag mill · B · Sight on the return | 3× Ratchet Q3, Night watch E3, Long sight Q3, Road comb Q3, Stovepipe Q3, Shift bell | 24 | 2 · Shift bell Q2 at 3 |
| Rag mill · Ratchets only | 4× Ratchet Q3, 4× Ratchet E3 | 123 | Complete |
| Rag mill · Stovepipes only | 2× Stovepipe Q3, Stovepipe Q2 | 104 | 16 · Stovepipe Q3 at 8 |
| Dry Dock 12 · A · Shells at the lift | 2× Ratchet Q3, 2× Long sight Q3, Checkweigher Q3, Stovepipe Q3, Pitch pot Q3, Ratchet E3 | 46 | Complete |
| Dry Dock 12 · B · Brake and burn | 3× Ratchet Q3, Checkweigher E3, Mooring post Q3, Long sight E3, Pitch pot Q3, 2× Long sight Q3, Ratchet E3 | 154 | Complete |
| Dry Dock 12 · Ratchets only | 4× Ratchet Q3, 4× Ratchet E3 | 319 | Complete |
| Dry Dock 12 · Stovepipes only | Stovepipe Q3, Stovepipe Q2 | 116 | 19 · Stovepipe Q3 at 1 |
| The thaw line · A · Warm return | Ratchet Q3, Condenser E3, Long sight Q3, 2× Ratchet E3, Stovepipe Q3, Tow hook E3 | 144 | Complete |
| The thaw line · B · Twin pits | 3× Ratchet Q3, 2× Stovepipe Q3, Long sight E3, Gritter E3, Long sight | 90 | 2 · Long sight Q2 at 5 |
| The thaw line · Ratchets only | 4× Ratchet Q3, 4× Ratchet E3 | 244 | Complete |
| The thaw line · Stovepipes only | 5× Stovepipe Q3 | 101 | 9 · Buy Stovepipe at 7 |

## Controls and limits

At Deadwater all three starting jobs get their own run. The Stovepipe-only and Tow hook-only orders sell the supplied Ratchet before the first wave. The other seven roads repeat both the all-Ratchet and all-Stovepipe orders, each from the same initial budget. All orders collect loose scrap and operate available local equipment on the same schedule as GOOD. These are concrete examples from a fixed set of sites, so better placements, refits and spells could produce different results.

## Reproduce

Run `godot --headless -s test/frontier/line/diversity.gd -- all` for the 33 campaign controls or use a filter such as `-- canal a,b,spam`. Run `godot --headless -s test/frontier/line/withhold.gd` for all four omissions or append `-- watch` to skip just Night watch. Run `godot --headless -s test/frontier/line/modes_runs.gd -- deadwater 0 good 1` for a Campaign reference.

[Orders.json](Orders.json) contains each actual loadout, posts at the end as `[job, level, branch, site]`, and the outstanding purchase queue. Branch −1 is the original post, 0 is Q and 1 is E. The western queue uses the letter codes in [defense.gd](../../../test/defense.gd) with a site ID for new posts and a tower ID for upgrades. Eastern orders use `[site, job]` to hire or `[site, branch]` to refit. Each wave row records reserve, scrap, standing posts, installed refits, leaks by vehicle, and elapsed control ticks of up to 0.1 seconds each.

## One crew off duty

[Paid absence tests on all 21 jobs](Roster.md#paid-absence-checks) keep the original cost on the books. Without Gun nest the Ropewalk B line failed at wave 4. Without Blade crew it failed at wave 13. Without its lamp the Rag mill GOOD line failed in wave 14. Losing Road comb cost the mill B line two water and it cleared with 18. The other test above lets the foreman spend the refund.
