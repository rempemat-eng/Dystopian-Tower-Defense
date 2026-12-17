# 09–12 · Contracts and first placements

On these four stops the player chooses the first site and crew. The initial allowance covers that purchase. The first Ratchet on the older stops stays in place. A closed Wrecking ball or Quay runner card opens on arrival at First draw or Chain ferry respectively, and the crew remains available on earlier stops.

Each Challenge unlocks after its own Campaign clear. All four keep the final machine and run eight dispatches. These are simulated traffic minutes with no menus, reading, pauses or build breaks.

| Stop | Challenge | Rule | 1× min | Reserve by wave | Final scrap |
| --- | --- | --- | ---: | --- | ---: |
| 09 · The long siphon | Dry header | The automatic wash has stopped. Guard the return bend as well as the flume. | 8.71 | 20, 20, 20, 20, 20, 20, 20, 15 water | 11 |
| 10 · First draw | Cold chain | A screened queue on one road buys time for a second Shutter lorry at the opposite door. | 9.02 | 20, 20, 20, 20, 20, 20, 20, 14 medicine | 36 |
| 11 · Wind registry | Headwind | The crosswind turns halfway through each wave. During the lull riders can pass. | 8.38 | 20, 20, 20, 20, 20, 20, 20, 14 water | 60 |
| 12 · Chain ferry | Same tide | The opening pair of each ferry load arrive on separate ramps together. | 8.44 | 20, 20, 20, 20, 20, 20, 17, 15 diesel | 53 |

**What to watch.** These are rehearsed builds on the default six-crew lists, with no training or spells. Three save their entire reserve until the final machine. First drafts of Dry header and Same tide had a six-point hit on wave two, and Same tide failed the final wave. Moving the double rush later allows a second defensive line at the harder entrance. Other play styles may still experience a sharp finish.

**Receipts.** The first Challenge win awards a fourth star and two stamps. A repeat clear adds no stamps. Infinite can start from the map or continue a winning Campaign. It pays one stamp after each of 5, 10 and 15 extra waves, up to three per stop. Losses do not cost the campaign clear.

## Reproduce

Run `godot --headless -s test/season/upper_test.gd` to dispatch Campaign, Infinite and Challenge, verify the paid opening and reserve, play all four Challenges at 1× and check duplicate rewards. Run `godot --headless -s test/frontier/line/return_route_test.gd` to check the route handover. The [Ledger captures](Ledger/README.md) show the player-facing screens.
