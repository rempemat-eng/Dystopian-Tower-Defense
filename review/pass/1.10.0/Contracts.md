# 13–16 · Challenges and Infinite

[The paid campaign ledgers](Balance.md) start each stop with a fresh six-crew order. The extra contracts unlock on the first Campaign clear of that stop. No Training, spells or retries went into these eight-wave Challenge wins. Time is measured at 1× during traffic. Reading, building and pausing are excluded.

| Stop | Challenge | What changes | Min | Reserve at each break | Scrap left |
|---|---|---|---:|---|---:|
| Filter beds | Waste gate | The first heavy vehicle determines the first flooded apron. Cash the threatened wreck or use the bridge queue. | 8.82 | 20, 20, 20, 18, 16, 16, 16, 16 water | 97 |
| Snow gallery | Lower works | The upper turnout is closed to crews. Both gallery mouths and the lower turnout are still open. | 8.87 | 20, 20, 20, 20, 20, 20, 20, 14 oil | 29 |
| Kilometre zero | Lamp failure | The lamp stays on the bore road. Cover the other two approaches with a Night watch or close fire. | 8.28 | 20, 20, 20, 19, 19, 19, 19, 17 water | 83 |
| Tap street | Shift change | Both broken trains release escorts from across town. A defence concentrated on one tap leaves the other vulnerable. | 8.78 | 20, 20, 20, 20, 20, 20, 20, 14 water | 82 |

**What to watch.** Lower works and Shift change held all stock until the final convoy and then paid the full six-unit wave cap. These are rehearsed positions. A different order may put more of that pressure on the opening or miss one of the two entrances. The tests also confirm that each twist operates in play. They check the backwash trigger, refusal at the closed turnout, the lamp bearing, and both escort releases in waves 5 and 8.

**Records.** A first Challenge win adds the fourth star and two stamps. A second win does not pay again. Infinite starts from the route or continues a winning Campaign with the same posts. It pays one stamp on each of the fifth, tenth and fifteenth extra waves, then raises the best-wave record without paying further stamps. Losing cannot take away a clear, a star or an already claimed stamp.

**Reproduce.** Run `godot --headless -s test/season/upper_test.gd -- beds,gallery,zero,taps` for the paid contract tests. The [Linux dispatch](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148884905) also includes the 1× and 2× Campaign controls. The [desk views](Ledger/README.md) and [save tests](Migration.md) cover unlocks, the closing sequence and replay.
