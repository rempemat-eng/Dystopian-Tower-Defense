# The third stripe

[Training desk](Training.png) · [Three stripes on the opening Ratchet](RankPlay.png) · [Before and after the convoy adjustment](Trained.json)

Five percent per stamp, added to the original stat. A gun rated for 100 shots in a fixed interval now gets 105, 110 or 115. Road comb resets faster. Range crews get the same percentage on their own reach, so a short-range post retains its short reach. These effects stay with either refit. One horizontal stroke on the near sill records each rank, separate from the vertical refit cuts on the glyph plate. Both capstone choices keep their previous rules.

The pressure study still uses **no training**. For the stress test, issue all three ranks across the entire order before departure, then repeat with every A perk and every B perk. All three columns use the same GOOD buying policy, no spells and no reserve purchases. They represent fully staffed replays. A first visit cannot buy a full roster on the first shift.

| Stop | No stamps | Rank 3 before tuning | Rank 3 now | Rank 3 + A | Rank 3 + B | Deepest approach with ranks alone | Rank 3 waves in band |
|---|---:|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | 20 | 20 | 20 | 20 | 20 | 75.3% | 10/18 |
| Limekiln Cut | 19 | 20 | 20 | 20 | 20 | 66.6% | 7/18 |
| Salt Exchange | 14 | 16 | 16 | 16 | 16 | 100.0% | 7/18 |
| Low Tide Works | 17 | 18 | 18 | 18 | 18 | 100.0% | 12/18 |
| Ropewalk | 20 | 20 | 20 | 20 | 20 | 79.6% | 11/22 |
| Rag mill | 16 | 14 | 14 | 20 | 16 | 100.0% | 13/22 |
| Dry Dock 12 | 14 | 20 | 14 | 14 | 14 | 100.0% | 19/22 |
| The thaw line | 14 | 18 | 18 | 19 | 18 | 100.0% | 7/22 |

**Where the extra rate went.** All three trained orders originally kept all 20 diesel at Dry Dock. Tighter escorts on the middle trailer train now cost six. Raising the workshop as well pushed the untrained order down to ten. Keeping the stronger train and reverting the workshop restored the two-star first visit. On the thaw line, denser resistance in the later convoys and the boiler charge took away the perfect A result. A full training book still pays there. The ice road sees more two-star close calls on first visits than on replays.

**Limits.** The last two columns describe the rank-only replay. Stops can change when and where the first wreck falls. A stronger crew can leave the player worse off if it triggers an earlier drill or changes the timing of salvage and refits. At Rag mill the rank-only order dropped from 16 to 14. That is a reason to test a different combination, not a promise of two fewer points on every shift.

The [raw file](Trained.json) stores each row as stop, selection (2 for rank three, 3 for perk A, 4 for perk B), reserve left, seconds at 1×, band count and furthest approach percentages. Reproduce with `godot --headless -s test/frontier/line/trained.gd`. The [rank and refit checks](../../../test/frontier/line/trade_test.gd) compare live ratings against shop figures through every level, both refit paths and each perk.
