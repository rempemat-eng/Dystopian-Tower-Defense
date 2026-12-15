# Rag mill · Bleach yard 06

**A five-dispatch Standard pilot.** The Union turns used sacks into new filter paper here on the salt basin. Reclaimed brine does most of the washing. The last clean cistern feeds the people on the morning shift. Stop the Board emptying it.

[Both roads](Mill.png) · [Shift bell](UnderCanvas.png) · [Repair window](Service.png) · [Hand stamp](HandStamp.png) · [Felt press](Press.png)

![The north freight court, paper returns and Union cistern](Mill.png)

## Play the windows

From the repository root run `godot -s test/frontier/mill/play.gd`. This opens a separate trial using the game's combat, crews, junction traffic and water supply. The pilot never loads a profile or writes a checkpoint.

* Read the road from the left. The **court** along the upper edge runs straight to the cistern in 60 metres. The **returns** take 114 metres past sorting, around the drying island and out by the paper rolls. Both turn into the same loading shed at the east end.
* Press **6** to put a **Shift bell** between the two approaches, close to a Ratchet. It costs 61 scrap. It shares a sighting with one nearby crew and cannot do damage on its own. A small green stroke marks a called cab.
* Start with **Space**. Press **F** to open either the fast court or both drying returns. The canvas takes 4.2 seconds to reset. Behind a closed blind, the island loses its shot across the row. A Covered dray blends into the canvas so well that even an outside post loses it. Opening its row restores the shot. A dray takes two water.
* Select the bell and spend **54**, then **83**. **Q · Day porter** keeps a call through the first blind. **Hand stamp** passes it to one following cab on the same road. **E · Night porter** warns when a nearby repair crew stops. **Knock off** also interrupts one patch, with eight seconds to reset.
* A **Breakdown van** stops behind a hurt Bowser on its own road. Stop the van or spend one water with **W** and click the stopped pair before 1.92 seconds expire. A completed repair restores up to 34% of the Bowser's maximum health. Each van has one kit and takes two water if it reaches the shed.
* On the last dispatch, watch the **Felt press**. Its roller frame turns a fresh screen to the first closed window, absorbing four hits. Opening the press's row can deny the screen. It takes ten water.

![A van trying to repair a Bowser in the sorting lane](Service.png)

## Measured runs

The orders start with the same mounted Ratchet and 224 scrap. Both buy the bell, another Ratchet on the island and a Ratchet near the cistern. Day porter adds a Long sight in the returns. Night porter adds another Ratchet on the island. The replay opens the busier row, giving more weight to drays and the press. It clicks high-value or contested wrecks. Neither order spends water on the Spillway.

Each cell gives water / scrap after the dispatch.

| Order | Dry stock | Under canvas | Spare axles | Second face | Last impression |
|---|---|---|---|---|---|
| Gate only | 7 / 258 | Lost · 0 / 258 | — | — | — |
| Hand stamp | 20 / 86 | 18 / 156 | 13 / 197 | 9 / 273 | 9 / 184 |
| Knock off | 20 / 86 | 18 / 156 | 14 / 198 | 14 / 232 | 4 / 192 |

Hand stamp passed nine calls by the final whistle. The Night order stopped three repairs and conceded five patches. Its advantage lasted into the fourth dispatch. It lost ten water in the final rush.

Run `godot --headless -s test/frontier/mill/check.gd` for the 81 checks and `godot --headless -s test/frontier/mill/balance.gd` for the two orders and the unattended control. To repeat the native 1920 × 1080 captures, run `godot -s test/frontier/mill/play.gd -- /tmp/rag-mill`.

**Still open.** The shared island remains the obvious first purchase. Both routes finish with plenty of scrap, including the final clear income. The trial needs another layout read at the split, a broader team comparison and an independent grid review. The five pilot dispatches, working press and shorter control strip are experimental. Full dispatches, campaign progression, a soundtrack and other difficulty modes remain outside this trial.
