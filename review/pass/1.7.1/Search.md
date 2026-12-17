# What the replay search found

The search changed actual crew orders, then played them to defeat or the final machine at 1×. No training, spells, extra scrap or enemy adjustments. Each trial uses a returning player’s unlocked roster, the usual limit on slots and the same site checks as the player. Selling the opening Ratchet pays its actual refund. A crew in the loadout without a paid or issued post earns no credit.

**310 wins in 727 finished shifts.** We retained all 728 attempts in the raw records, including 1 refused by the placement survey. The first two passes nominated each job for an early paid slot on every stop, alongside sampled alternatives for the fast gun, blast slot and refit sides. The third pass varies a paid post and a refit around the original defence. These three passes require a Ratchet, Cloudburst or Gun nest among the first five slots. The last two passes sell the supplied gun and exclude both Ratchet and Stovepipe, trying Gun nest with Pitch pot or Long sight and rotating the other early hire. A probe can replace part of that pairing or may be unaffordable before defeat. The order search uses seed 171. Positions, tool timing and the buying clock come from the pilots. That choice limits the search to tactics compatible with these positions.

[Candidate orders](search/Orders.jsonl) · [All results, including losses](search/Outcomes.jsonl) · [Every credited win](search/Wins.csv) · [Generator](../../../tools/field_search.py) · [Game driver](../../../test/frontier/line/search.gd)

## Results by stop

| Stop | Broad search wins | Neighbouring builds won | Neither allowed | Wins without Ratchet | Wins without Stovepipe | Best remaining |
|---|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 9/38 | 18/19 | 2/34 | 6 | 4 | 20 |
| Limekiln Cut | 31/38 | 18/19 | 15/34 | 40 | 40 | 19 |
| Salt Exchange | 0/38 | 9/19 | 0/34 | 0 | 0 | 14 |
| Low Tide Works | 1/38 | 10/19 | 0/34 | 0 | 1 | 17 |
| Ropewalk | 2/38 | 18/19 | 5/33 | 5 | 8 | 20 |
| Rag mill | 16/38 | 5/19 | 7/34 | 10 | 23 | 14 |
| Dry Dock 12 | 24/38 | 15/19 | 22/34 | 29 | 47 | 20 |
| The thaw line | 37/38 | 16/19 | 30/34 | 51 | 57 | 14 |

## Starter dependence

The free Ratchet counts when retained. The paid column counts only an extra Ratchet. The last two passes deliberately test a gap, so the first three are shown on their own. Every percentage below uses winning orders in that row.

| Search | Wins / attempts | Ratchet | Paid Ratchet | Stovepipe | Neither fielded |
|---|---:|---:|---:|---:|---:|
| Broad | 120/304 | 60/120 · 50% | 60/120 · 50% | 34/120 · 28% | 44/120 · 37% |
| Nearby | 109/152 | 109/109 · 100% | 106/109 · 97% | 96/109 · 88% | 0/109 · 0% |
| First three | 229/456 | 169/229 · 74% | 166/229 · 72% | 130/229 · 57% | 44/229 · 19% |
| Both excluded | 81/271 | 0/81 · 0% | 0/81 · 0% | 0/81 · 0% | 81/81 · 100% |
| All | 310/727 | 169/310 · 55% | 166/310 · 54% | 130/310 · 42% | 125/310 · 40% |

## Away from the issuing stop

A credit requires at least 1,000 combined points from posts already installed by the end of the middle third. Support uses the best-post formula for braking, marks, assisted damage, rescues and salvage. This excludes late passengers. The two examples must be on different roads outside the home stop. A star marks an order whose kit includes at least one crew unlocked later. Every run uses a profile that has already cleared all eight stops. Crews introduced near the end cannot have two later campaign stops. Inclusion measures this search alone.

| Crew | Fielded in wins | Credited wins | Other roads | Later roads | Example orders |
|---|---:|---:|---:|---:|---|
| Ratchet | 169/310 · 55% | 168 | 7 | 7 | thaw-171-0-06 (14 left) · dock-171-2-04 (11 left) |
| Road comb | 15/310 · 5% | 12 | 4 | 3 | thaw-171-4-02 (11 left) · dock-171-3-02 (11 left) |
| Stovepipe | 130/310 · 42% | 106 | 7 | 7 | salt-171-2-03 (4 left) · coast-171-2-00 (7 left) |
| Tow hook | 52/310 · 17% | 28 | 4 | 4 | thaw-171-0-18 (14 left) · limekiln-171-2-09 (16 left) |
| Pitch pot | 102/310 · 33% | 54 | 5 | 4 | dock-171-3-09 (14 left) · thaw-171-0-10 (14 left) |
| Cloudburst | 79/310 · 25% | 56 | 6 | 5 | coast-171-2-16 (13 left) ★ · salt-171-2-05 (7 left) |
| Long sight | 227/310 · 73% | 188 | 6 | 4 | thaw-171-1-08 (14 left) · dock-171-4-12 (20 left) |
| Bottle rack | 20/310 · 6% | 17 | 4 | 3 | dock-171-1-06 (14 left) · thaw-171-1-16 (8 left) |
| Night watch | 28/310 · 9% | 22 | 5 | 3 | thaw-171-0-15 (12 left) · dock-171-0-07 (10 left) |
| Standpipe | 41/310 · 13% | 24 | 5 | 3 | dock-171-1-12 (10 left) · thaw-171-0-07 (6 left) |
| Line gang | 38/310 · 12% | 36 | 5 | 3 | thaw-171-1-07 (12 left) · dock-171-0-17 (10 left) |
| Stand scale | 30/310 · 10% | 20 | 7 | 3 | dock-171-1-03 (20 left) · thaw-171-1-11 (14 left) |
| Rag picker | 45/310 · 15% | 15 | 6 | 2 | dock-171-1-09 (20 left) · thaw-171-0-16 (14 left) |
| Checkweigher | 46/310 · 15% | 44 | 2 | 1 | thaw-171-0-02 (12 left) · limekiln-171-2-08 (14 left) ★ |
| Mooring post | 58/310 · 19% | 54 | 3 | 1 | thaw-171-0-08 (14 left) · limekiln-171-3-01 (3 left) ★ |
| Condenser | 47/310 · 15% | 46 | 4 | 0 | limekiln-171-2-07 (18 left) ★ · canal-171-2-18 (18 left) ★ |
| Gritter | 71/310 · 23% | 68 | 4 | 0 | coast-171-2-14 (4 left) ★ · dock-171-0-16 (10 left) ★ |
| Blade crew | 33/310 · 11% | 17 | 5 | 3 | thaw-171-1-13 (14 left) · dock-171-3-00 (14 left) |
| Gun nest | 172/310 · 55% | 149 | 7 | 6 | thaw-171-1-11 (14 left) · dock-171-3-08 (14 left) |

**19 of 19 jobs** cleared the two-road test. Filtering out the original post from a win says less than rerunning that defence with the slot empty. [Roster](Roster.md) reports the separate paid-absence checks.

## Where the evidence is weakest

All 19 jobs still meet the away test in the first 456 attempts alone, even after excluding the starter slot and the 250 points awarded per mark. The later-roads column counts only stops after issue. Checkweigher, Mooring post, Gritter and Condenser need return visits to show two different roads. Calling those first visits would overstate the result.

[All single-crew controls](Spam.md) use a separate test with one job available at a time. The percentages here include deliberately restricted passes and describe the search space. Human pick rates remain unknown.

## Reproduce

Use Godot 4.7.2 and the [workflow](../../../.github/workflows/find-orders.yml). Generate the plans once, then play the baseline and replacement searches separately. The result rows include the input candidate for every trial. The report validates all 728 IDs against the seed, each initial sale, the desk limit and the crew attached to each paid slot. The shots field resets each wave. The contribution test uses cumulative damage and support.

```sh
godot --headless -s test/frontier/line/search.gd -- plans plans.jsonl
python3 tools/field_report.py /tmp/search plans.jsonl review/pass/1.7.1/search/Outcomes.jsonl
```
