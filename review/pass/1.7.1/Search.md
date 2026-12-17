# What the replay search found

The search changed actual crew orders, then played them to defeat or the final machine at 1×. No training, spells, extra scrap or enemy adjustments. Each trial uses a returning player’s unlocked roster, the usual limit on slots and the same site checks as the player. Selling the opening Ratchet pays its actual refund. A crew in the loadout without a paid or issued post earns no credit.

**314 wins in 727 finished shifts.** We retained all 728 attempts in the raw records, including 1 refused by the placement survey. The first two passes nominated each job for an early paid slot on every stop, alongside sampled alternatives for the fast gun, blast slot and refit sides. The third pass varies a paid post and a refit around the original defence. These three passes require a Ratchet, Cloudburst or Gun nest among the first five slots. The last two passes sell the supplied gun and exclude both Ratchet and Stovepipe, trying Gun nest with Pitch pot or Long sight and rotating the other early hire. A probe can replace part of that pairing or may be unaffordable before defeat. The order search uses seed 171. Positions, tool timing and the buying clock come from the pilots. That choice limits the search to tactics compatible with these positions.

[Candidate orders](search/Orders.jsonl) · [All results, including losses](search/Outcomes.jsonl) · [Every credited win](search/Wins.csv) · [Generator](../../../tools/field_search.py) · [Game driver](../../../test/frontier/line/search.gd)

## Results by stop

| Stop | Broad search wins | Neighbouring builds won | Neither allowed | Wins without Ratchet | Wins without Stovepipe | Best remaining |
|---|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 9/38 | 18/19 | 2/34 | 6 | 4 | 20 |
| Limekiln Cut | 32/38 | 19/19 | 16/34 | 41 | 41 | 19 |
| Salt Exchange | 0/38 | 9/19 | 0/34 | 0 | 0 | 14 |
| Low Tide Works | 1/38 | 10/19 | 0/34 | 0 | 1 | 17 |
| Ropewalk | 2/38 | 18/19 | 5/33 | 5 | 8 | 20 |
| Rag mill | 16/38 | 6/19 | 7/34 | 10 | 24 | 14 |
| Dry Dock 12 | 24/38 | 15/19 | 22/34 | 29 | 47 | 20 |
| The thaw line | 37/38 | 16/19 | 30/34 | 51 | 57 | 14 |

## Starter dependence

The free Ratchet counts when retained. The paid column counts only an extra Ratchet. The last two passes deliberately test a gap, so the first three are shown on their own. Every percentage below uses winning orders in that row.

| Search | Wins / attempts | Ratchet | Paid Ratchet | Stovepipe | Neither fielded |
|---|---:|---:|---:|---:|---:|
| Broad | 121/304 | 61/121 · 50% | 61/121 · 50% | 35/121 · 29% | 44/121 · 36% |
| Nearby | 111/152 | 111/111 · 100% | 108/111 · 97% | 97/111 · 87% | 0/111 · 0% |
| First three | 232/456 | 172/232 · 74% | 169/232 · 73% | 132/232 · 57% | 44/232 · 19% |
| Both excluded | 82/271 | 0/82 · 0% | 0/82 · 0% | 0/82 · 0% | 82/82 · 100% |
| All | 314/727 | 172/314 · 55% | 169/314 · 54% | 132/314 · 42% | 126/314 · 40% |

## Away from the issuing stop

A credit requires at least 1,000 combined points from posts already installed by the end of the middle third. Support uses the best-post formula for braking, marks, assisted damage, rescues and salvage. This excludes late passengers. The two examples must be on different roads outside the home stop. A star marks an order whose kit includes at least one crew unlocked later. Every run uses a profile that has already cleared all eight stops. Crews introduced near the end cannot have two later campaign stops. Inclusion measures this search alone.

| Crew | Fielded in wins | Credited wins | Other roads | Later roads | Example orders |
|---|---:|---:|---:|---:|---|
| Ratchet | 172/314 · 55% | 170 | 7 | 7 | thaw-171-0-06 (14 left) · dock-171-2-04 (11 left) |
| Road comb | 15/314 · 5% | 12 | 4 | 3 | thaw-171-4-02 (11 left) · dock-171-3-02 (11 left) |
| Stovepipe | 132/314 · 42% | 108 | 7 | 7 | salt-171-2-03 (4 left) · coast-171-2-00 (7 left) |
| Tow hook | 52/314 · 17% | 29 | 5 | 5 | thaw-171-0-18 (14 left) · limekiln-171-2-09 (16 left) |
| Pitch pot | 104/314 · 33% | 55 | 5 | 4 | dock-171-3-09 (14 left) · thaw-171-0-10 (14 left) |
| Cloudburst | 82/314 · 26% | 57 | 6 | 5 | coast-171-2-16 (13 left) ★ · salt-171-2-05 (7 left) |
| Long sight | 227/314 · 72% | 188 | 6 | 4 | thaw-171-1-08 (14 left) · dock-171-4-12 (20 left) |
| Bottle rack | 21/314 · 7% | 18 | 4 | 3 | dock-171-1-06 (14 left) · thaw-171-1-16 (8 left) |
| Night watch | 29/314 · 9% | 23 | 5 | 3 | thaw-171-0-15 (12 left) · dock-171-0-07 (10 left) |
| Standpipe | 42/314 · 13% | 25 | 5 | 3 | dock-171-1-12 (10 left) · thaw-171-0-07 (6 left) |
| Line gang | 38/314 · 12% | 36 | 5 | 3 | thaw-171-1-07 (12 left) · dock-171-0-17 (10 left) |
| Stand scale | 30/314 · 10% | 20 | 7 | 3 | dock-171-1-03 (20 left) · thaw-171-1-11 (14 left) |
| Rag picker | 46/314 · 15% | 16 | 6 | 2 | dock-171-1-09 (20 left) · thaw-171-0-16 (14 left) |
| Checkweigher | 46/314 · 15% | 44 | 2 | 1 | thaw-171-0-02 (12 left) · limekiln-171-2-08 (14 left) ★ |
| Mooring post | 58/314 · 18% | 54 | 3 | 1 | thaw-171-0-08 (14 left) · limekiln-171-3-01 (3 left) ★ |
| Condenser | 47/314 · 15% | 46 | 4 | 0 | limekiln-171-2-07 (18 left) ★ · canal-171-2-18 (18 left) ★ |
| Gritter | 71/314 · 23% | 68 | 4 | 0 | coast-171-2-14 (4 left) ★ · dock-171-0-16 (10 left) ★ |
| Blade crew | 33/314 · 11% | 17 | 5 | 3 | thaw-171-1-13 (14 left) · dock-171-3-00 (14 left) |
| Gun nest | 174/314 · 55% | 150 | 7 | 6 | thaw-171-1-11 (14 left) · dock-171-3-08 (14 left) |

**19 of 19 jobs** cleared the two-road test. Filtering out the original post from a win says less than rerunning that defence with the slot empty. [Roster](Roster.md) reports the separate paid-absence checks.

## Where the evidence is weakest

All 19 jobs still meet the away test in the first 456 attempts alone, even after excluding the starter slot and the 250 points awarded per mark. The later-roads column counts only stops after issue. Checkweigher, Mooring post, Gritter and Condenser need return visits to show two different roads. Calling those first visits would overstate the result.

Salt and Low Tide are sensitive to the opening. The two first-visit alternatives can drop one starter apiece. No dedicated replacement attempt won there with both gone. By contrast, a Ratchet-only order still clears all eight roads but earns three stars on just two. This remains a reliable fallback. The sampled percentages describe the search space, including the two deliberately restricted passes. They do not estimate human pick rates.

## Reproduce

Use Godot 4.7.2 and the [workflow](../../../.github/workflows/find-orders.yml). Generate the plans once, then play the baseline and replacement searches separately. The result rows include the input candidate for every trial. The report validates all 728 IDs against the seed, each initial sale, the desk limit and the crew attached to each paid slot. The shots field resets each wave. The contribution test uses cumulative damage and support.

```sh
godot --headless -s test/frontier/line/search.gd -- plans plans.jsonl
python3 tools/field_report.py /tmp/search plans.jsonl review/pass/1.7.1/search/Outcomes.jsonl
```
