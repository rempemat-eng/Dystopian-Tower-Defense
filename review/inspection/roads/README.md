# Campaign road and crew survey

Reviewed all four Fit views and the four quadrants of each [original play grid](../../logic/), including the south-east harbour. Those busy-wave images predate some of the fixes. Each map links to its later route view. Gameplay layouts, placement prices, waves and saved positions are unchanged by this pass.

| Stop | What to check | Findings and work |
|---|---|---|
| [Deadwater Pass](../../roll/maps/deadwater/Fit.png) | Two visits to one junction, gate approach and ridge crossing | Tall seedheads reached the crew footprint on four suggested verge plots. Trimmed the longest grass inside the playable bounds. |
| [Limekiln Cut](../../roll/maps/limekiln/Fit.png) | Both grades joining at the scale, the two pipe sleeves and the mineral siding | One west-side pipe joint grazed the clearance around a suggested position at −7.54, 12.67. The main now follows the outer verge between the original sleeve and silo tee. |
| [Salt Exchange](../../roll/maps/salt/Fit.png) | Rail crossing decks, service gates and numbered pads | The updated ballast shoulders and crossings agree with the track elevation. The extra footprint checks found no new conflicts here. |
| [Low Tide Works](../../roll/maps/coast/Fit.png) | Dry flyover above the storm lane, tide pockets and exposed walkways | Six catwalk entries ran through handrails. Moved the lamps and motors aside, put the main under removable plates, opened the rails and added steps. Faded the rotating light to remove a hard triangle and a floating patch over the sea. |

The clearance test now checks the same marks offered to ordinary posts, Road comb and Standpipe. It samples built mesh vertices through the body of the footing, 0.28 to 1.60 m above ground. This adds 88 locations to the existing test, with **517 checks passing**. A separate mesh test traces the middle and both sides of each catwalk run, including the turn to the quay. At maximum zoom we spotted three low quay lights reaching into the stair or the guardrails. Removed them and added separate tests for bollard clearance and all three light cones. The earlier geometry failed 15 of the 20 new assertions. Low Tide Works now passes **120 coast art checks**.

The tests cover the offered sites and sampled paths. A player can still place between marks. A vertex sample cannot rule out every possible edge contact or a brief occlusion as a vehicle turns.

## Gameplay checks

[22 focused suites](Checks.csv) passed during the inspection, with 6,941 assertions counting the final run for each. The 155 hostile input checks include saving during a tow, first flood and boss warning, then resuming from the last build. They compare 2× and 1× play through the opening wave of every campaign challenge on all three difficulties. The ten-wave Pass stress order survived 470 attackers with 11 water and 16 scrap. These are scripted tests on Linux. Human pacing preferences and Mac performance need separate review.
