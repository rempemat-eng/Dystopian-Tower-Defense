# Second call · three extra crews on four trial roads

The 4-wave jobs share a rule. A local crew can strip an advantage off one kind of raider, but it cannot stop an ordinary Runner or the machine at the end. A handling upgrade buys a longer shot for a nearby post. A salvage upgrade pays for the next post.

**Play a job.** Open a trial with `godot -s test/frontier/mill/play.gd`, substituting `canal`, `thaw` or `dock` for the other sites. Before spending, press **K** for Second call and **D** to change difficulty. **6** selects the specialist. Pick **Q** or **E** on the selected post, then fit its last upgrade. **F** operates the local equipment, **W** arms a spill, **H** opens the local guide. The original duty remains available with another **K** before hiring. These jobs have no production route, profile or Mac unlock.

Each job pays one star for holding the tank, another for retaining at least 12 and another for treating at least seven of the new arrivals on a winning shift. The original roads, local crew, equipment and final machines remain in use.

## What to watch

| Location | New arrival | First response | Q through level 3 | E through level 3 |
|---|---|---|---|---|
| Ropewalk and Rag mill | A **Skin cart** takes 2 water. Its first jam lifts spare skins over the cab. It takes 4 and Ratchets lose sight. | A **Stand scale** bleeds it down to 1 permanently. At the mill work on the open side of the blinds. | **Fast drum** brakes a cart for 2 s. **Twin yoke** bleeds two carts within reach on one stroke. | **Hide rack** pays 6 scrap per cart. **Cross feed** also closes one tank on a nearby Bowser on the same road, once per Bowser. |
| The thaw line | An **Ice runner** takes 2 oil. In steam it accelerates from 5.42 to 7.2 m/s. | A **Gritter** reaches through steam, clears the sled and leaves it on cleats at 3.63 m/s. Switching the hot return with F also breaks the sprint. | **Feed screw** brakes and clears the sled for 3 s. **Split chute** also brakes the next 4 m of the queue for 1.5 s. | **Scrap runners** pays 5 scrap per sled. **Hot sand** clears steam from every cab within 3 m for 2 s. |
| Dry Dock 12 | A **Pontoon van** takes 3 diesel. Raised sides screen it from direct targeting from the middle of the lift until the last bend. | A **Mooring post** folds its floats and slows it. Indirect fire or an ambush at the final turn can also reach it. | **Snub line** slows the van for 2.6 s. **Twin bitts** holds its lift for 1.6 s, preserving any longer manual brake. | **Float salvage** pays 7 scrap per set. **Barrel sling** takes off a drum, cutting its draw to 2. |

The Stand scale replaces the Bottle rack at Ropewalk and the Road comb at the mill. The Gritter takes the comb slot in snow, and the Mooring post takes the Night watch slot at the dock.

## On the road

Godot frames at 1920 × 1080 on High and Standard tilt. Play uses the Q branch at 165%, Close selects the E capstone at 300%. They are separate paid runs. The shots show different traffic because each path changes the receipts and upgrade timing.

| Stop | Play · Q | Close · E |
|---|---|---|
| Ropewalk | [Twin yoke](second/canal-Play.png) | [Cross feed](second/canal-Close.png) |
| Rag mill | [Twin yoke](second/mill-Play.png) | [Cross feed](second/mill-Close.png) |
| The thaw line | [Split chute](second/thaw-Play.png) | [Hot sand](second/thaw-Close.png) |
| Dry Dock 12 | [Twin bitts](second/dock-Play.png) | [Barrel sling](second/dock-Close.png) |

At Rag mill the open roller still crosses the bottom of the Stand scale from Standard tilt. The upright and weights remain visible, but the base is harder to read there. The [inspection boards](relief-models/) show both fittings unobstructed.

## Dispatches

| Stop | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| Ropewalk | Folded skins | Below the weir | Waiting for rope | Pump before dawn |
| Rag mill | Unfold at the gate | Crease the seam | Carry the rolls | Open the press |
| The thaw line | Cross the return | Pond ice | Skating blind | Last cold charge |
| Dry Dock 12 | Sides up | Second cradle | Behind a sling | Scrap the pontoons |

## Receipts

Each cell records **reserve / scrap** at the end of that wave, including earned receipts before the next shop visit. The orders in [order.gd](../../test/frontier/relief/order.gd) collect wrecks, use equipment, take the marked sites and pay ordinary prices. The northern order spends early receipts during calls three and four. Q fitters at the dock and mill may buy once during the final call. No sales, reserve purchases, added income or forced damage.

| Stop | Difficulty | Path | 1 | 2 | 3 | 4 | Served | Finish |
|---|---|:---:|---:|---:|---:|---:|---:|---|
| Ropewalk | Relief | Q | 20/127 | 20/206 | 20/239 | 20/208 | 24 | won |
| Ropewalk | Relief | E | 20/157 | 20/272 | 20/236 | 20/265 | 24 | won |
| Ropewalk | Standard | Q | 19/122 | 16/194 | 11/210 | 10/161 | 24 | won |
| Ropewalk | Standard | E | 19/152 | 16/260 | 16/224 | 15/235 | 24 | won |
| Ropewalk | Drought | Q | 15/109 | 11/194 | 11/245 | 10/178 | 24 | won |
| Ropewalk | Drought | E | 15/139 | 11/260 | 11/242 | 10/235 | 24 | won |
| Rag mill | Relief | Q | 20/101 | 20/120 | 19/151 | 15/81 | 14 | won |
| Rag mill | Relief | E | 20/119 | 20/156 | 19/211 | 15/165 | 14 | won |
| Rag mill | Standard | Q | 20/101 | 15/115 | 12/143 | 7/73 | 14 | won |
| Rag mill | Standard | E | 20/119 | 15/151 | 14/206 | 10/160 | 14 | won |
| Rag mill | Drought | Q | 15/101 | 10/115 | 7/143 | 2/73 | 14 | won |
| Rag mill | Drought | E | 15/119 | 10/151 | 9/206 | 5/160 | 14 | won |
| The thaw line | Relief | Q | 20/138 | 19/189 | 18/92 | 13/106 | 31 | won |
| The thaw line | Relief | E | 20/168 | 19/189 | 18/132 | 14/174 | 31 | won |
| The thaw line | Standard | Q | 19/138 | 18/189 | 17/92 | 5/87 | 31 | won |
| The thaw line | Standard | E | 19/168 | 18/189 | 17/132 | 16/186 | 31 | won |
| The thaw line | Drought | Q | 14/138 | 13/189 | 10/86 | 0/46 | 31 | lost |
| The thaw line | Drought | E | 14/168 | 13/189 | 12/132 | 11/186 | 31 | won |
| Dry Dock 12 | Relief | Q | 20/90 | 20/241 | 20/231 | 20/113 | 21 | won |
| Dry Dock 12 | Relief | E | 20/118 | 20/213 | 20/231 | 20/260 | 21 | won |
| Dry Dock 12 | Standard | Q | 20/90 | 17/233 | 14/215 | 13/184 | 21 | won |
| Dry Dock 12 | Standard | E | 20/118 | 18/205 | 18/223 | 17/252 | 21 | won |
| Dry Dock 12 | Drought | Q | 15/90 | 8/229 | 5/211 | 1/172 | 21 | won |
| Dry Dock 12 | Drought | E | 15/118 | 11/203 | 11/221 | 10/250 | 21 | won |

## A second Ratchet instead

For these eight controls only, the first purchase in the E order becomes a Ratchet on the same site. The same allowance, priority changes, collection, equipment and subsequent spending rules apply. A win on this route misses the specialist star. The controls compare these openings only. They do not establish that a different build could never win.

| Stop | Standard reserve | Drought reserve |
|---|---:|---:|
| Ropewalk | Lost on wave 2 | Lost on wave 1 |
| Rag mill | 2 | Lost on wave 4 |
| The thaw line | 19 | 13 |
| Dry Dock 12 | Lost on wave 2 | Lost on wave 2 |

**Findings.** In the first mill trial, extra enemy health on both courts emptied the tank for both Drought orders. Reducing the Drought health increase there from 11.5% to 5.5% leaves 2 or 5 water. For an extra clearance check, I compared the projected shapes of the Skin cart and Bowser in the Standard salvage queue. At the tight Ropewalk bend their outlines could overlap by about 3 cm. Reserving 14 cm at each end of the cart, while keeping its body 1.52 m long, left about 10 cm there. This checks a sampled line and static outlines. It cannot establish clearance at every turn and articulation.

**What is weak.** The two branches clear 23 of the 24 scripted orders. Split chute loses the last oil on Drought. A second Ratchet with well-timed steam diversion saves more oil than either Gritter order. The Gritter is insurance for late switches and the third star is the clearest reason to bring it. The handling branch also leaves one diesel at the dock on Drought. The E orders retain more scrap, sometimes above 200. The four-wave tests do not spend the last receipts. More player runs are needed to judge whether precise control of the local tool justifies that margin.

## Reproduce

From the project root, these run the rule checks, the 24 paid orders and the eight substitution controls.

```sh
godot --headless -s test/frontier/relief/rules_test.gd
godot --headless -s test/frontier/relief/runs.gd
godot --headless -s test/frontier/relief/runs.gd -- --swap
```

See the [fitting register](relief-models/) for all crew levels and the three vehicle bodies. From an empty trial, `godot -s test/frontier/mill/play.gd -- /absolute/output/folder --second-proof` runs the paid Standard orders to the first qualifying group beside the upgraded crew. The close view selects the E fitting. On the mill close pass it waits for the return blind to lift.
