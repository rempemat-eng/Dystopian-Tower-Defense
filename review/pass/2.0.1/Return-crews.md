# Two travelling crews

The Wrecking ball can now work from the outside of more bends. The Quay runner can start moving while the gunner reloads. Both changes apply to any legal campaign order. Prices, aircraft immunity, obstructions, the upgrade paths and the other crews are unchanged.

## Wrecking ball

There were two separate problems. The untrained crane needed a clear strip of low road within 2.56 m. At Filter beds that ruled out every point sampled by the reference player. Even at a good bend, the swing shoved two vehicles but dealt no damage to the second one before R3.

The crane now reaches **3.10 m** at Issue and **3.35 m** on the right branch. Six more individual links feed through the pulley at long reach. The left branch keeps its heavier blow and shorter shove. In a packed line, a collision now passes half the blow to the first follower. Only Chain gang carries damage beyond that pair. The crew checks for a real neighbour when choosing a queue and again at contact. A hook, a different grade, a passing bike in another lane or a gap can break the line.

| Stop | Survey points | In reach before | In reach now |
| --- | ---: | ---: | ---: |
| First draw | 16 | 8 | 14 |
| Wind registry | 17 | 2 | 8 |
| Chain ferry | 15 | 10 | 12 |
| Filter beds | 16 | 0 | 8 |
| Snow gallery | 21 | 3 | 17 |
| Kilometre zero | 16 | 12 | 15 |
| Tap street | 18 | 2 | 6 |

These are the existing test coordinates on empty ground before the first purchase. Players can still build elsewhere. Both columns check the same terrain, obstructions and low-road rule.

For a controlled test, four unarmoured Buggies stood at minimum spacing on the First draw freight road. The table shows HP lost on one strike in order from the front bumper. The first contact was 41 simulation ticks after acquisition on both builds. Plates still absorb impacts.

| Fitting | 2.0.0 | Candidate |
| --- | --- | --- |
| Issue | 51 / 0 / 0 / 0 | 51 / 26 / 0 / 0 |
| L3 Split seam | 112 / 0 / 0 / 0 | 112 / 56 / 0 / 0 |
| R3 Chain gang | 77 / 39 / 39 / 39 | 77 / 39 / 39 / 39 |

## Quay runner

Previously a gunner waited for the full reload before pulling away. At a switchback, the target could be coming back to the gunner's bank by the time the cradle arrived. Now the gunner waits 0.15 s for the muzzle flash and pellets to clear, then reloads on the cable. On automatic targeting, the gunner checks where the traffic will be after the crossing, using current speed and the actual bends of the road. A slower vehicle behind a departing leader can justify the trip. A player can still override the priority. A sudden stop or shove can still foil the prediction.

The test clears the local slip immediately after a shot and leaves one stationary Buggy on the other bank of Chain ferry. Times run from the first shot to the first hit on the opposite bank, at 60 simulation ticks per second.

| Fitting | Before | Now | Saved | Damage from the next two shots, both versions |
| --- | ---: | ---: | ---: | ---: |
| Issue | 114 ticks / 1.90 s | 92 ticks / 1.53 s | 0.37 s | 64 |
| L3 First ashore | 75 ticks / 1.25 s | 53 ticks / 0.88 s | 0.37 s | 129 |
| R3 Buck and ball | 132 ticks / 2.20 s | 105 ticks / 1.75 s | 0.45 s | 124 |

The cradle travels for the full crossing time. The gun cannot fire on the wire. On an uninterrupted stream at a single bank, the firing rate stays the same.

## Checks

The contact and timing comparisons used the 2.0.0 and candidate duty controllers against identical fixtures, with no training or spells. Isolating one shot measures the direct effect of the rule. Full campaign trials measure whether another stop is worth spending a crew slot on.

| Check | Observed result |
| --- | --- |
| `test/frontier/line/return_crews_test.gd` | 466 checks passed across contact, spacing, traffic on different levels, departures, arrival, recovery and legal sites |
| `test/season/ferry_motion.gd` | 4,425 ferry poses passed. The gun also fired at the correct landing on both slips |
| `test/season/gate_test.gd -- draw,ferry` | 1,038 checks passed, including the real refit numbers against the independent price and reach sheet |
| `test/frontier/line/trade_test.gd` | 5,945 checks passed, including both Training capstones |
| `test/survey/check.sh --all-stages ferry_hand ball` | All nine stages of each rig, including both reload crossings. 4,509 samples, 110,578 fitting pairs and 963,054 operator pairs passed |
| Wrecking ball after the extra links, `--all-stages ball` | 2,151 pose samples, 60,185 fitting pairs and 433,280 operator pairs passed. Includes a new full-extension stroke at every stage |

The pose gate samples the release, follow-through and instrumented return strokes, including two immediate changes of bank. It checks cuffs, gun clearance during transit, pulley contact at full reach, operator intersections and fitted kit. It cannot exclude every interaction with scenery at an arbitrary player placement.
