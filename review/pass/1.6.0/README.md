# Dustline 1.6.0 · Regional Line

[Mac download](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.6.0/Dustline-1.6.0-macOS.zip) · [Challenge screen](Challenge.png) · [All 48 runs](Shifts.json) · [Mechanics for review](../../next/Mechanics.md) · [1.5.1 spells and dig](../1.5.1/)

Choose a stop, then **Campaign**. After holding that depot, press **C** to try its local Challenge or **I** to play Infinite. **P** returns to Campaign. The bars on the map show how hard each stop is. Ropewalk gives the player a little room to learn the transfer table after Low Tide Works.

![Regional Line with a sample player's Infinite record](Route.png)

## Campaign

The clock runs only while traffic is moving or due. Times below are minutes and seconds, rounded to the nearest second. They exclude the player's build time, teaching cards, pauses and loading. Both speeds were simulated independently at a nominal 60 frames per second. A human who takes time over a refit will play longer.

| Stop | Hardness | Waves | GOOD 1× | GOOD 2× | GOOD reserve and stars | WEAK reserve and stars |
|---|---:|---:|---:|---:|---|---|
| Deadwater Pass | 1/5 | 10 | 12:26 | 6:13 | 20 left · 3 ★ | 13 left · 2 ★ |
| Limekiln Cut | 2/5 | 10 | 12:18 | 6:09 | 18 left · 3 ★ | 8 left · 1 ★ |
| Salt Exchange | 3/5 | 10 | 12:32 | 6:16 | 15 left · 2 ★ | Lost W10 · 0 ★ |
| Low Tide Works | 4/5 | 10 | 12:23 | 6:11 | 15 left · 2 ★ | Lost W9 · 0 ★ |
| Ropewalk | 3/5 | 12 | 12:25 | 6:12 | 18 left · 3 ★ | Lost W10 · 0 ★ |
| Rag mill | 4/5 | 12 | 12:36 | 6:18 | 13 left · 2 ★ | Lost W8 · 0 ★ |
| Dry Dock 12 | 5/5 | 12 | 12:36 | 6:18 | 15 left · 2 ★ | Lost W10 · 0 ★ |
| The thaw line | 5/5 | 12 | 13:21 | 6:41 | 12 left · 2 ★ | Lost W12 · 0 ★ |

**GOOD** follows the stop's purchase and refit orders, collects endangered wrecks and uses local machinery. **WEAK** uses four posts, few upgrades and leaves money idle. Neither spends training stamps, buys repairs, casts spells or retries a wave. Each stop starts with its own issued roster. The two wins in the WEAK column are intentional opening leniency. The weakest transition for this player is Salt, the first stop where wasting a pad can cost the whole run.

The depot starts with 20 units of water, diesel or heating oil. A clear earns one star, 12 left earns two, 18 left earns three. A new Campaign star pays two training stamps. Better records and previous purchases survive the change from selectable difficulties.

## Challenge

One separate clear adds a fourth star and two stamps. These runs start after the corresponding Campaign clear. Pad 02 closed moves the same Cloudburst order to pad 07. No other challenge gets a different purchase order from the reference player.

| Stop | Challenge | What changes | Waves | GOOD 1× | GOOD 2× | Reserve left |
|---|---|---|---:|---:|---:|---:|
| Deadwater Pass | Hand salvage | Bank 12 wrecks by hand. | 7 | 8:31 | 4:16 | 18 |
| Limekiln Cut | Fixed bearing | Keep the fan at its starting bearing. | 7 | 8:21 | 4:10 | 16 |
| Salt Exchange | Pad 02 closed | Cover the crossing without pad 02. | 7 | 8:53 | 4:26 | 11 |
| Low Tide Works | Flood watch | The sump pump is offline. | 7 | 8:26 | 4:13 | 17 |
| Ropewalk | Over the lock | Gliders escort the tractor trains. | 8 | 8:23 | 4:12 | 20 |
| Rag mill | Night repairs | Patch balloons shadow tankers on both roads. | 8 | 8:04 | 4:02 | 18 |
| Dry Dock 12 | Double sling | Sling carriers arrive in pairs between brake resets. | 8 | 8:41 | 4:20 | 20 |
| The thaw line | Dry return | Stop Service vans without the Spillway. | 8 | 9:20 | 4:40 | 13 |

## Keep going

![A complete untrained Deadwater watch with the Keep going action](Victory.png)

From Victory, **Keep going** retains the crew positions, refits, scrap and reserve. It lifts the Challenge rule, including the pad closure at Salt. The first additional wave is Infinite wave 1. From the map you start with the stop’s normal opening and every wave counts. After the opening book, pressure increases each wave. A local final machine returns every fifth extra wave.

A new personal best of 5, 10 or 15 Infinite waves banks one stamp immediately. Each milestone pays once per stop. Losing, leaving or standing down keeps the stamps, best wave and Campaign result. Reaching wave 5 twice earns one stamp in total. A new profile can earn 32 stars and 88 stamps across the eight stops.

## Verification and limits

* [Victory](Victory.png) follows the actual Deadwater GOOD run. [Route](Route.png) and [Challenge](Challenge.png) use illustrative in-memory records to show locks, stars and an Infinite best together.
* [Reference runs](../../../test/frontier/line/modes_runs.gd) issue a player order every six simulation ticks. Both speeds produced identical wave outcomes for every order. The JSON has a record for each speed. Each wave row holds remaining reserve, scrap, post count, refit count, leaks by type and tenths of a second rounded up. The frame counter supplies the table times. Challenge wins pay their separate star through the route book, so the campaign-only stars field is zero for these runs.
* [Infinite tests](../../../test/frontier/line/infinite_test.gd) step the first arrival on each wave and clear the rest synthetically to test transitions, retry, lost milestones, escalation and the cap. The [controller test](../../../test/frontier/line/route_test.gd) checks both victory screens and returns to the map. Long Infinite runs still need human playtesting.
* The first timed build was short at the Pass and Ropewalk. Longer train gaps and extra eastern convoys brought both into range. The first thaw run left four oil. Reworking the dispatches brought it to twelve. Six Dry Dock variants tested the timing of the shore and lift arrivals. The chosen wave-six pattern leaves 15 diesel.
* The GOOD player still has 399 scrap left at Ropewalk. Over the lock and Double sling can both be cleared without taking a hit by these rehearsed orders. Those are the two Challenges I'd watch for a player who finds them too easy. The drills measure specific strategies. Human difficulty may vary.
* Stops 9–10 would retain twelve waves and stops 11–16 would use fifteen. Those stops, Ultra Challenge and the proposed simplifications remain design notes.
* The Mac archive was checked for both architectures, its signatures, Retina configuration, licenses and game pack. The exported pack ran for 90 frames on Linux. The app is ad-hoc signed, has no Apple notarization and has not been run on Matt's Mac here.

To reproduce all 48 records with Godot 4.7.2, run `godot --headless -s test/frontier/line/modes_runs.gd` after importing. An individual check such as `-- dock 0 good 1,2` selects the stop, Campaign (0) or Challenge (1), order and speed.
