# First visits · 2.0.0

The Campaign route card and the opening placement bar now share one short tactic for each stop. A player can look down at the ground and try it. The opening still states what is at risk and what zero means. At stops 09–16, the first crew is already selected, so this line also names the target and wave count before the first click.

| Stop | Site | First move |
|---|---|---|
| 01 | Deadwater Pass | Build by the crossing to hit the same convoy twice. |
| 02 | Limekiln Cut | Cover the bend where both quarry roads meet. |
| 03 | Salt Exchange | Lift a wreck with the crane before a flatbed can rebuild it. |
| 04 | Low Tide Works | Drain a flooded bank to stop Tenders passing the queue. |
| 05 | Ropewalk | Cover the west bank while trucks wait to cross one at a time. |
| 06 | Rag mill | Build close to the shortcut to spot Covered drays. |
| 07 | Dry Dock 12 | Brake the lift to hold a Sling carrier in range. |
| 08 | The thaw line | Stop the Service van by the north pond before both roads speed up. |
| 09 | The long siphon | Cover the return bend where the wash slows traffic. |
| 10 | First draw | Fire over a shutter with shells or stop the lorry raising it. |
| 11 | Wind registry | Cover the north shoulder where riders pass between gusts. |
| 12 | Chain ferry | Keep a gun at each slip so one landing never goes unguarded. |
| 13 | Filter beds | Click a wreck for scrap before the wash floods its bank. |
| 14 | Snow gallery | Aim down the straight where trucks emerge from the snow roof. |
| 15 | Kilometre zero | Keep a gun close to a dark gate to spot Covered drays. |
| 16 | Tap street | Cover both avenues because either tap can drain the town tank. |

[First visits 01–08](First-01.png) · [First visits 09–16](First-09.png) · Matched crops from 1920 × 1080, at native size.

[First visits 01–08](First-01.png) · [First visits 09–16](First-09.png) · Matched crops from 1920 × 1080, at native size.

## Where the prompts stop

The extra advice uses the existing placement area before wave one. It yields to the forecast when traffic starts and stays out of replays after a clear or a completed lesson. Challenge, Infinite and Ultra keep their own rules. The first four stops retain the skippable, hands-on lessons. Later stops use the existing dispatch and field cards. No new pause, banner or profile setting.

The quarry lesson now teaches early salvage against Pickers and defending the merge. It had advertised a retired collection switch and paid water repairs. The thaw line also had an obsolete oil purchase hint. Road comb cards now match the L1 plate. The Q key still selects the left branch. The Ultra desk handles its own briefing without the ordinary lessons.

## Verification

Godot 4.7.2, local headless runs, no failures. The new [teaching test](../../../test/season/teaching_test.gd) issues all 16 stops using fresh in-memory campaign books. Its 233 checks cover the route text, measured English line lengths using the game fonts, mode exclusions, replay state and quarry advice. Stop cards fit in two lines. Salt Exchange and Low Tide Works input rehearsals passed 39 and 40 checks. The three field card suites passed 42,441 content, 1,849 copy and 16,053 navigation and layout checks. The existing playtest suite passed 363.

These checks verify that guidance appears in the intended state. The [campaign journey](Journey.md) checks progression. A first-time player's comprehension and translated line lengths still need human review.
