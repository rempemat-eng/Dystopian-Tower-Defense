# Second call · three extra crews on four trial roads

The 4-wave jobs share a rule. A local crew can strip an advantage off one kind of raider, but it cannot stop an ordinary Runner or the machine at the end. A handling upgrade buys a longer shot for a nearby post. A salvage upgrade pays for the next post.

**Play a job.** Open a trial with `godot -s test/frontier/mill/play.gd`, substituting `canal`, `thaw` or `dock` for the other sites. Before spending, press **K** for Second call and **D** to change difficulty. **6** selects the specialist. Pick **Q** or **E** on the selected post, then fit its last upgrade. **F** operates the local equipment, **W** arms a spill, **H** opens the local guide. The original duty remains available with another **K** before hiring. These jobs have no production route, profile or Mac unlock.

Each job pays one star for holding the tank, another for retaining at least 12 and another for treating at least seven of the new arrivals on a winning shift. The original roads, local crew, equipment and final machines remain in use.

## What to watch

| Location | New arrival | First response | Q through level 3 | E through level 3 |
|---|---|---|---|---|
| Ropewalk and Rag mill | A **Skin cart** takes 2 water. Its first jam lifts spare skins over the cab. It takes 4 and Ratchets lose sight. | A **Stand scale** bleeds it down to 1 permanently. At the mill work on the open side of the blinds. | **Fast drum** brakes a cart for 2 s. **Twin yoke** bleeds two carts within reach on one stroke. | **Hide rack** pays 6 scrap per cart. **Cross feed** also closes one tank on a nearby Bowser on the same road, once per Bowser. |
| The thaw line | An **Ice runner** takes 2 oil. The skis throw snow, cutting Ratchet reach to 4 m. Steam boosts speed from 5.42 to 7.2 m/s. | A **Gritter** stops the spray and sprint, leaving the sled on cleats at 3.63 m/s. A jam or wash settles the snow briefly. F shifts steam. | **Feed screw** brakes and clears the sled for 3 s. **Split chute** also brakes the next 4 m of the queue for 1.5 s. | **Scrap runners** pays 5 scrap per sled. **Hot sand** clears steam from every cab within 3 m for 2 s. |
| Dry Dock 12 | A **Pontoon van** takes 3 diesel. Raised sides screen it from direct targeting from the middle of the lift until the last bend. | A **Mooring post** folds its floats and slows it. Indirect fire or an ambush at the final turn can also reach it. | **Snub line** slows the van for 2.6 s. **Twin bitts** holds its lift for 1.6 s, preserving any longer manual brake. | **Float salvage** pays 7 scrap per set. **Barrel sling** takes off a drum, cutting its draw to 2. |

The Stand scale replaces the Bottle rack at Ropewalk and the Road comb at the mill. The Gritter takes the comb slot in snow, and the Mooring post takes the Night watch slot at the dock.

## On the road

These original branch plates predate the survey and spray pass. They show the former labels in Godot at 1920 × 1080 on High and Standard tilt. Play uses the Q branch at 165%, Close selects the E capstone at 300%. They are separate paid runs. The shots show different traffic because each path changes the receipts and upgrade timing.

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

Each cell records **reserve / scrap** at the end of that wave, including earned receipts before the next shop visit. The orders in [order.gd](../../test/frontier/relief/order.gd) collect wrecks, use equipment, take the marked sites and pay ordinary prices. The northern order hires Long sight on the middle return and spends early receipts during calls three and four. An unsuccessful visit to the shop no longer uses up the script’s one visit for that wave. Q fitters at the dock and mill may buy once during the final call. No sales, reserve purchases, added income or forced damage.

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
| The thaw line | Relief | Q | 20/138 | 19/189 | 18/130 | 18/154 | 31 | won |
| The thaw line | Relief | E | 20/168 | 19/259 | 18/85 | 18/174 | 31 | won |
| The thaw line | Standard | Q | 19/138 | 18/189 | 17/130 | 16/154 | 31 | won |
| The thaw line | Standard | E | 19/168 | 18/259 | 17/85 | 16/174 | 31 | won |
| The thaw line | Drought | Q | 14/138 | 13/189 | 12/130 | 12/154 | 31 | won |
| The thaw line | Drought | E | 14/168 | 13/259 | 12/85 | 12/174 | 31 | won |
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
| The thaw line | 16 | 9 |
| Dry Dock 12 | Lost on wave 2 | Lost on wave 2 |

**Findings.** In the first mill trial, extra enemy health on both courts emptied the tank for both Drought orders. Reducing the Drought health increase there from 11.5% to 5.5% leaves 2 or 5 water. For an extra clearance check, I compared the projected shapes of the Skin cart and Bowser in the Standard salvage queue. At the tight Ropewalk bend their outlines could overlap by about 3 cm. Reserving 14 cm at each end of the cart, while keeping its body 1.52 m long, left about 10 cm there. This checks a sampled line and static outlines. It cannot establish clearance at every turn and articulation.

**The winter change.** All 24 current orders held their reserves. On the original west-bank plan, a second Ratchet with careful steam switches kept 19 oil on Standard and 13 on Drought. With snow spray in play the same choices retain 15 and 8. Hot sand on the same sites keeps 16 and 11. The previous Split chute loss on Drought still occurs there. [Middle return vs west bend](bends.md) shows how to save six oil with one placement change.

**Where the choice is weaker.** With Long sight on the middle return, both Gritter paths keep the same oil and Hot sand pays better. On Standard the alternate Ratchet E order matches their finish. The handling route at the dock retains one diesel on Drought. Some E orders have more than 200 scrap left because the scripts stop shopping before the last receipts.

## Reproduce

From the project root, these run the rule checks, the 24 paid orders and the eight substitution controls.

```sh
godot --headless -s test/frontier/relief/rules_test.gd
godot --headless -s test/frontier/relief/runs.gd
godot --headless -s test/frontier/relief/runs.gd -- --swap
godot --headless -s test/frontier/relief/runs.gd -- thaw --swap --both
godot --headless -s test/frontier/relief/runs.gd -- --west
godot --headless -s test/frontier/relief/runs.gd -- --west --swap --both
```

See the [fitting register](relief-models/) for all crew levels and the three vehicle bodies. From an empty trial, `godot -s test/frontier/mill/play.gd -- /absolute/output/folder --second-proof` runs the paid Standard orders to the first qualifying group beside the upgraded crew. The close view selects the E fitting. On the mill close pass it waits for the return blind to lift.
