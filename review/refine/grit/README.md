# The thaw line · A clean sight line

Fast Ice runners kick loose snow off their skis. A Ratchet can follow the driver through this spray only within **4 m**. A jam, a wash or a tap on the brakes settles the snow and restores the Ratchet’s full reach. A Gritter drops the sled onto its cleats for good. This stops the spray and its sprint. Long sight can follow an untreated sled through thrown snow. Steam still blocks sight for both crews, so choosing when to switch the return matters.

[Play at 165%](Play.png) · [Same moment at 300%](Spray.png) · [After the cleats drop](Cleats.png)

| Entering the Gritter’s reach | Leaving on cleats |
|---|---|
| [![Ice sprays off the leading sled](Spray.png)](Spray.png) | [![Spray on the trailing sled only](Cleats.png)](Cleats.png) |

The two 300% frames show the same Standard opening with the camera fixed. Follow the **first** Ice runner along the straight beside the boiler house. When it loses its spray, the second still carries its own. The flakes rise from the outer edges of the two skis. They use the road’s depth buffer, stay inside the length of the chassis and stop as soon as the underlying sight rule changes. Low draws 14 flecks, Medium and High draw 28.

## What changed the outcome

Before this change a well-timed switch could remove almost every sprint. One Drought run with the western Ratchet E order spent just one sampled tenth of a second sprinting across the first three waves. The Gritter had little left to do. On that same [original route](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/b5d128a/review/inland/variety.md) a second Ratchet used to keep **13 oil** on Drought. It now keeps **8**. A Hot sand crew at the same site keeps **11**. The grit matters before the sled reaches the first steam bank.

A different choice still works. Long sight on the middle bend can catch a sled through the spray even without a Gritter. On Standard the Ratchet E opening matches the Gritter on oil retained. On Drought it keeps 9 versus the Gritter’s 12. It cannot earn the service star. Neither job needs a mandatory specialist to win.

The original handling order still loses at the west bend. The [placement check](../../inland/bends.md) holds the bill constant and changes only Long sight’s site. The [other sites and full upgrade descriptions](../../inland/variety.md) have separate results.

## Matched openings

Centre sends Long sight to the middle return after the first refits. West repeats the earlier plan with a Ratchet inside the hairpin. A Gritter or replacement Ratchet takes the same opening site in each pair, with Q or E refits on that post. All use posted prices and the same rules for equipment and collections. The controls have different costs, so later purchases need not land on the same tick. The northern shop waits for an affordable purchase before counting its single visit during each of the last two waves. No extra scrap is added.

Values are **oil / scrap**. Served counts Ice runners gritted over the shift.

| Return | Difficulty | First hire | Wave 1 | Wave 2 | Wave 3 | Wave 4 | Served | Finish |
|---|---|---|---|---|---|---|---:|---|
| Centre | Relief | Gritter Q | 20/138 | 19/189 | 18/130 | 18/154 | 31 | won |
| Centre | Relief | Gritter E | 20/168 | 19/259 | 18/85 | 18/174 | 31 | won |
| Centre | Standard | Gritter Q | 19/138 | 18/189 | 17/130 | 16/154 | 31 | won |
| Centre | Standard | Gritter E | 19/168 | 18/259 | 17/85 | 16/174 | 31 | won |
| Centre | Drought | Gritter Q | 14/138 | 13/189 | 12/130 | 12/154 | 31 | won |
| Centre | Drought | Gritter E | 14/168 | 13/259 | 12/85 | 12/174 | 31 | won |
| Centre | Relief | Ratchet Q | 20/144 | 16/166 | 16/107 | 16/131 | 0 | won |
| Centre | Relief | Ratchet E | 18/138 | 18/154 | 18/113 | 18/137 | 0 | won |
| Centre | Standard | Ratchet Q | 16/132 | 10/148 | 9/89 | 9/113 | 0 | won |
| Centre | Standard | Ratchet E | 18/138 | 16/166 | 16/107 | 16/131 | 0 | won |
| Centre | Drought | Ratchet Q | 13/138 | 7/154 | 6/95 | 6/119 | 0 | won |
| Centre | Drought | Ratchet E | 11/132 | 9/160 | 9/101 | 9/125 | 0 | won |
| West | Relief | Gritter Q | 20/138 | 19/189 | 18/92 | 13/106 | 31 | won |
| West | Relief | Gritter E | 20/168 | 19/189 | 18/132 | 14/174 | 31 | won |
| West | Standard | Gritter Q | 19/138 | 18/189 | 17/92 | 5/87 | 31 | won |
| West | Standard | Gritter E | 19/168 | 18/189 | 17/132 | 16/186 | 31 | won |
| West | Drought | Gritter Q | 14/138 | 13/189 | 10/86 | 0/46 | 31 | lost |
| West | Drought | Gritter E | 14/168 | 13/189 | 12/132 | 11/186 | 31 | won |
| West | Relief | Ratchet Q | 20/144 | 16/166 | 16/69 | 14/172 | 0 | won |
| West | Relief | Ratchet E | 18/138 | 18/154 | 18/75 | 18/119 | 0 | won |
| West | Standard | Ratchet Q | 16/132 | 10/148 | 7/45 | 1/136 | 0 | won |
| West | Standard | Ratchet E | 18/138 | 16/166 | 16/69 | 15/178 | 0 | won |
| West | Drought | Ratchet Q | 13/138 | 7/154 | 2/45 | 0/153 | 0 | lost |
| West | Drought | Ratchet E | 11/132 | 9/160 | 9/63 | 8/172 | 0 | won |

## Reproduce with Godot 4.7.2

```sh
godot --headless -s test/frontier/relief/rules_test.gd
godot --headless -s test/frontier/relief/art/rigs_test.gd
godot --headless -s test/frontier/relief/bends_test.gd
godot --headless -s test/frontier/relief/runs.gd -- thaw
godot --headless -s test/frontier/relief/runs.gd -- thaw --swap --both
godot --headless -s test/frontier/relief/runs.gd -- --west
godot --headless -s test/frontier/relief/runs.gd -- --west --swap --both
godot --windowed --resolution 1920x1080 -s test/frontier/relief/wake.gd -- /tmp/first-return
```
