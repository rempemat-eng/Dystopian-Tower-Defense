# Dustline 1.4.8 · Regional Line

[Download the universal Mac app](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.4.8/Dustline-1.4.8-macOS.zip) · [Wave-by-wave reserve and scrap](Difficulty.md) · [Replay records](Shifts.json)

## Before and after

Each PNG pairs **1.4.7 on the left** with **1.4.8 on the right**. Both halves retain every pixel of their original window, including the bars above and below the tall display. Open the original at 100% to judge type. The captures use the game at default interface size in isolated Linux displays. The 3456 × 2168 column matches Matt’s window dimensions.

| Screen | 1920 × 1080 | 3456 × 2168 |
|---|---|---|
| Title | [Title · 1080p](menus/1920/Title.png) | [Title · Mac size](menus/3456/Title.png) |
| Regional Line | [Route · 1080p](menus/1920/Route.png) | [Route · Mac size](menus/3456/Route.png) |
| Pause | [Pause · 1080p](menus/1920/Pause.png) | [Pause · Mac size](menus/3456/Pause.png) |
| Settings | [Settings · 1080p](menus/1920/Settings.png) | [Settings · Mac size](menus/3456/Settings.png) |
| Field guide from the title | [ClassicGuide · 1080p](menus/1920/ClassicGuide.png) | [ClassicGuide · Mac size](menus/3456/ClassicGuide.png) |
| Regional crew and vehicle cards | [Guide · 1080p](menus/1920/Guide.png) | [Guide · Mac size](menus/3456/Guide.png) |
| Crew order | [Loadout · 1080p](menus/1920/Loadout.png) | [Loadout · Mac size](menus/3456/Loadout.png) |
| Crew training | [Training · 1080p](menus/1920/Training.png) | [Training · Mac size](menus/3456/Training.png) |
| New crew | [Crew · 1080p](menus/1920/Crew.png) | [Crew · Mac size](menus/3456/Crew.png) |
| Refit choices | [Refit · 1080p](menus/1920/Refit.png) | [Refit · Mac size](menus/3456/Refit.png) |
| Wave clear | [Clear · 1080p](menus/1920/Clear.png) | [Clear · Mac size](menus/3456/Clear.png) |
| Depot held | [Victory · 1080p](menus/1920/Victory.png) | [Victory · Mac size](menus/3456/Victory.png) |
| Depot dry | [Defeat · 1080p](menus/1920/Defeat.png) | [Defeat · Mac size](menus/3456/Defeat.png) |

The same screen code renders each example. The forward and backward comparisons use temporary player records. The original 1920 × 1080 results came from completed shifts. The other results use fixed example totals to reproduce the end screens quickly. Use the separate replay table for measured outcomes. The capture scripts are [menu_capture.sh](../../../test/menu_capture.sh) and [menu_pairs.sh](../../../test/menu_pairs.sh).

## What to try

* Continue heads the title list. A first launch puts Begin at Deadwater in that slot. Credits and Mute sit below the main actions.
* Settings groups Audio, Display and graphics, Camera, Gameplay, Accessibility and Advanced. The benchmark starts from title Settings. The pause version tells you where to find it. Full screen shows Control + Command + F for Mac. Dry Road testing has left player Settings.
* Pause separates Leave from Resume, Retry wave, Settings and Field guide. The campaign keeps the priority action above the alternatives on a loss. Reset and Sell have their own space.
* Tab and Shift + Tab follow the visible rows in opposite directions. Enter or Space activates the focused control. Left and right change a focused volume slider. The guide uses Page Up and Page Down for its indexes.

### Layout verification

[The layout test](../../../test/menu_grid_test.gd) exercises 17 screen states at 1280 × 720, 1920 × 1080 and 3456 × 2168, each at 80%, 100% and 150%. It measures Godot text advances, transformed bounds, control intersections, named column edges to one physical pixel, equal row cells, footer isolation and forward and reverse focus. **153 layouts, 60,827 checks, zero failures.** This covers the rendered states in the test. It does not exercise every possible string, discovery or live hover combination.

Interface size is a fit preference. Full-page panels stay within their design size, live bars stop at 115%, and Settings increases type inside the grid where space permits. The 150% setting does not magnify every control by half. The map itself keeps its own zoom.

## How the eight stops played

Each cell gives **GOOD / WEAK** reserve after wave 10. **Lost 9** means defeat during wave 9. The last column shows when GOOD first lost stock on Standard and how much went out. Water, diesel and oil follow the same rule.

| Stop | Relief | Standard | Drought | First Standard loss |
|---|---:|---:|---:|---:|
| Deadwater Pass | 20 / 11 | 16 / Lost 9 | 4 / Lost 8 | Wave 6 · 3 |
| Limekiln Cut | 18 / 8 | 14 / Lost 9 | 7 / Lost 7 | Wave 4 · 3 |
| Salt Exchange | 19 / 10 | 14 / Lost 9 | 8 / Lost 8 | Wave 4 · 3 |
| Low Tide Works | 20 / 11 | 15 / Lost 9 | 7 / Lost 7 | Wave 6 · 2 |
| Ropewalk | 20 / 6 | 17 / Lost 9 | 9 / Lost 7 | Wave 4 · 2 |
| Rag mill | 20 / 8 | 17 / Lost 10 | 8 / Lost 8 | Wave 4 · 2 |
| Dry Dock 12 | 20 / 10 | 16 / Lost 10 | 6 / Lost 8 | Wave 4 · 3 |
| The thaw line | 18 / 11 | 14 / 2 | 6 / Lost 8 | Wave 4 · 2 |

**No misses across 48 scripted shifts.** Each stop used the same two player plans across its three difficulties. GOOD reinvested, salvaged and made one Spillway release. WEAK built four posts, bought up to four refits and left scrap idle. Neither used training, retries or repairs. Changing spacing, count, health and Picker arrivals kept the same lessons on each difficulty. The weakest surviving Standard line was The thaw line with two oil.

A separate Drought check at Salt Exchange and Low Tide Works changed the first Stovepipe’s branch to Listening set and kept the Spillway closed. Both lost in wave 9. This tests that pair of decisions together. A different order may succeed without a release. The table measures repeatable strategies, not the odds of a human winning.

| Difficulty | Start | Maximum wave loss including ram | Toll collector health | Time to interrupt with B |
|---|---:|---:|---:|---:|
| Relief | 20 | 4 | 3,851 | 4.5 s |
| Standard | 20 | 6 | 5,476 | 3.4 s |
| Drought | 15 | 5 | 6,090 | 2.5 s |

The ram can drain only what remains exposed that wave. Paid releases count toward the same limit. A repair will not reopen it. A sealed tank still leaves wrecks and perfect delivery goals at risk. Classic Quick play retains its own rules.

## Release checks

41 targeted suites passed, including reserve exhaustion and retry, countdown boundaries, menu and profile navigation, keyboard focus, the guide, crew transactions and the benchmark. The 24 benchmark samples keep their seven posts. Ropewalk now starts at 27 seconds and rotates its crew order to keep both ends of the sample busy. Compare its frame times with earlier versions with this scene change in mind.

The universal 4.7.2 export passed Intel and Apple silicon signature-page checks, Retina metadata, archive and license verification. Its exported game pack ran for 90 frames headlessly on Linux. This locally signed build has no Apple notarization. It still needs a real Mac launch and benchmark. No new M4 results are claimed.

**SHA-256** `3178bd092350c9202a481701a3f359373b70ab0a6b9f1e3cabb15138be461407`
