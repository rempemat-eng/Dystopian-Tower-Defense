# Back shift · four calls before dawn

Start either [inland trial](../). Press **N** before buying or selling. **6** now hires the contract crew. Press **D** to change difficulty. **N** again brings back the full book. Dry shift and Overtime use the full ten waves.

## Ropewalk

A **Pinch cab** is small enough to wedge its paired wheels behind a halted tractor. After a delay in the queue it can sprint off the landing at 6.73 m/s. It takes **two water**. A **Stop block** costs 74 scrap. Put it before the west bollards to bleed speed out of incoming traffic, or just clear of the far landing to catch a sprint. Each light cab can trip it once. It will never hold the dredger.

| [Double stop](canal-Check.png) | [Scale house](canal-Scale.png) |
|---|---|
| ![Two shoes on the verge](canal-Check.png) | ![Scale and traffic](canal-Scale.png) |
| Check shoe holds longer and resets faster. Double stop checks a second eligible cab up to three metres behind. | Weigh ticket pays four scrap per checked cab. Scale house also closes one water container, always leaving at least one. |

## Rag mill

A **Felt carrier** takes **three water**. It drops its load over the next cab on its road. Three seconds in cover can be enough to cross an entire firing lane. Stovepipe can hit through it. The Spillway washes it off. A **Rag picker** costs 82 scrap. Leave it upstream for the loaded carrier or take the wrap off a dray, protected cab or the press later. It deals no damage to a bare cab.

| [Double feed](mill-Check.png) | [Baling press](mill-Scale.png) |
|---|---|
| ![The second roller beside the court](mill-Check.png) | ![The recovery hoist and a loaded carrier](mill-Scale.png) |
| Comb roll feeds faster. Double feed strips a second eligible cab in reach. | Tally beam pays seven scrap per load. Baling press also cuts one water from the vehicle's draw, down to one. |

## Shift receipts

Each cell gives **water / scrap** after the dispatch. Both branches cost 58 then 87 to fit. Each order uses its own supporting posts and buys throughout Drought. This compares playable orders. It cannot isolate the strength of an individual fitting.

| Stop | Mode | Final fitting | 1 | 2 | 3 | 4 | Result |
|---|---|---|---:|---:|---:|---:|---|
| Ropewalk | Relief | Double stop | 20/147 | 20/223 | 20/257 | 20/231 | won |
| Ropewalk | Relief | Scale house | 20/186 | 20/302 | 20/286 | 20/248 | won |
| Ropewalk | Standard | Double stop | 20/147 | 20/223 | 20/257 | 20/231 | won |
| Ropewalk | Standard | Scale house | 20/186 | 20/320 | 20/286 | 20/248 | won |
| Ropewalk | Drought | Double stop | 15/147 | 15/60 | 15/55 | 0/60 | lost |
| Ropewalk | Drought | Scale house | 15/99 | 15/45 | 14/140 | 13/3 | won |
| Rag mill | Relief | Double feed | 20/103 | 20/219 | 19/167 | 18/166 | won |
| Rag mill | Relief | Baling press | 20/155 | 20/147 | 19/210 | 18/172 | won |
| Rag mill | Standard | Double feed | 17/97 | 9/189 | 8/224 | 0/80 | lost |
| Rag mill | Standard | Baling press | 20/155 | 17/144 | 16/207 | 5/157 | won |
| Rag mill | Drought | Double feed | 15/76 | 14/127 | 14/104 | 3/39 | won |
| Rag mill | Drought | Baling press | 15/90 | 6/132 | 5/130 | 0/25 | lost |

**What needs another look.** The canal is generous on Standard. Both orders check 37 light cabs, so early placements often prevent the sprint, and there is little incentive to gamble on a later block. The press can decide the entire last mill wave. Double feed on Drought keeps Long sight on the far road and leaves the Spillway closed on wave three. The press gets through on four but three water remains. The receipt order runs dry.

Run `godot --headless -s test/frontier/return/runs.gd` for all twelve orders. The test requires at least one clear at each stop and difficulty, a completed fourth wave, and the local work quota. The [small tests](../../../test/frontier/return/rules_test.gd) exercise individual transactions, coverage and mechanical travel.

For the four inspection views, run `godot --windowed --resolution 1920x1080 -s test/frontier/mill/play.gd -- /tmp/mill --back-proof`, then repeat with `canal`. The photographs use a common Standard purchase order to show both fittings in the same location. The mill camera waits for a carrier with the felt still attached for the hoist view.
