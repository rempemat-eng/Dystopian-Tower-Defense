# Ropewalk · Lock 05

**Keep water in the east tank through ten dispatches.** The last rope makers still have their dry lock, its powered table and a customer for every coil of cable they can save. The Board sends a Chain tractor with two empty carts to take five units of water. Cut a cart loose and the public keeps two.

Run `godot -s test/frontier/canal/play.gd` from the repository root. This is a separate proving stop. It has no campaign registration, records, saves or Continue. The original [pilot](Ropewalk.png) and [transfer close-up](Transfer.png) show the earlier five-wave version.

[Native HUD](../../logic/canal/Fit-HUD.png) · [Without HUD](../../logic/canal/Fit-Clear.png) · [Four Play views](../../logic/canal/) · [All 30 runs](Balance.md)

The grid follows the Tail race build at 30.05 seconds into **Lock keeper**, dispatch ten. The trolley is midway across, the dredger is in the queue and the Union is firing at traffic on the far bank. The captures use the game camera and scheduled arrivals.

## West bank inspection

Follow flights 160 and 161 in [NW Clear](../../logic/canal/NW-Clear.png) at **B11 and B9**. In the first capture one wing lined up with the starter post even though its ground track passed 2.7 metres south. The Board now launches from a deck over the entry road. The Gliders land on the old mail gantry to hand over their orders at the tank. Look for the wooden deck, white launch chevrons and windsock to the west and the steel landing keys to the east. On the late run the wings climb on the updraft above the lock. Look down at the dirt for their moving shadows. At Fit an aircraft can still pass in front of the Line gang in projection.

The same west and east banks, flight distances, target clocks and dispatches apply. The portals leave 36 cm above the tallest part of the dredger and at least 27 cm between each footing and the road shoulder. The table now has two centred rails beneath each end. All eight wheels sit on the running heads with the drive chain between the tracks. Stops keep the deck inside the gate leaves.

## First crossing

* **D** changes difficulty before the first purchase. **C** chooses Duty, Dry shift or Overtime. Dry shift shuts off the Spillway. In Overtime, the dredger returns every fifth dispatch after ten. Pause between dispatches and press **O** to stand down.
* **6** selects the Line gang. Find a clear plot on the west towpath and leave room for a Ratchet near the far landing. **Space** sends the convoy. Everyone except a Glider needs the table. It cannot return until the whole consist has cleared the landing.
* A pull cuts one cart, removes up to four plates and leaves a load worth 18 scrap. Take it now or let the queue cross it for a greater return. A Bowser can crush a loose load. **F** once a dispatch banks an unclaimed load in the last 16 m of the towpath for up to 12 extra. If the lane is clear, the same order holds a loaded trolley for 3.5 seconds instead.
* Select the gang. **Q** chooses **Slack rope**, slows the tractor and protects a 23-scrap drop from one crush. **Last trolley** adds a 2.63-second brake at the west bollards. **E** instead chooses **Twin sheave**, which drops both carts for 11 each. **Empty return** takes one loose load in reach as the deck comes back. A second crew cannot cut the same tractor again.
* A **Lock dredger** reaches for a load up to 8.2 m ahead. Collect it during the 2.5-second warning or break the line with **W**. A successful claim costs the load and buys the dredger a 1.02-second transfer. A reserved brake still works. The machine takes 20 water if it gets in.

Press **H** for the local guide, **G** for graphics and **T** for tilt. **Tab** changes target priority, **R** toggles the Tow hook reel, **Delete** or **Backspace** sells a selected post, **V** takes loose scrap between dispatches and **J** buys back water from dispatch seven. Clear, hold twelve water, and release at least 23 carts for all three stars.

## The ten dispatches

| Dispatch | Read the road |
|---|---|
| Towpath toll | Learn to split a train before it boards. |
| Two brass seals | Save the capstan for a load, or keep the brake. |
| Empty drums | Three tractors test the choice of cable head. |
| Return stroke | Bowsers arrive at both ends of the queue. |
| The morning draw | Five tractors leave little space to reset. |
| Under the wire | Gliders bypass the lock for the first time. |
| Casks and cordage | A double Bowser can strip both sides of a jam. |
| Swing shift | Gliders arrive under cover of mixed road traffic. |
| Up the dry bed | The flight line moves over the south approach. |
| Lock keeper | A loaded train leads the dredger into the yard. |

## What changed

* The tractor, two carts, dredger and five forms of Line gang use original full-detail meshes with separate wheels, hoist sheaves, safety plates, hook and shaft motion. The workshop export bakes cavity lighting and edge wear with the same process as the campaign fleet.
* The deck travels 9.21 m broadside. Reel pulls cannot send anyone backwards onto a missing table. Air traffic no longer takes a slot. Destroyed Bowsers on the table go to the nearer apron. The gang’s placement check requires a clear working line to the west approach.
* A cut advances the occupied centre while preserving the front bumper. The remaining train now queues at its real length. The old centre left an invisible trailer behind the cab and misplaced the next shot. The cab, carts and dredger follow separate axle chords around bends.
* A stock road approximation skipped the last corner of the moving table. Spillway picking now respects both actual legs. The northern feeder has a buried supply, a cut-out and a pump control. Building under the wire or through a boundary fence is blocked. The east receiving slab clears a full tractor’s nose beyond the stripe.

### Clearance

A plan sweep every 0.105 m takes the convex hull of each packed body and all its moving parts at rest. Maximum lateral reach from the centreline is 0.587 m for the tractor, 0.441 and 0.448 m for the two carts and 0.8195 m for the dredger. Minimum separation between the bodies at the two couplings is 0.229 m and 0.249 m. This samples the axle poses. It does not certify every possible angle of a moving fitting or every time step of a player-built queue.

## Reproduce

```sh
godot --headless -s test/frontier/canal/pilot_test.gd
godot --headless -s test/frontier/canal/gauge.gd
godot --headless -s test/frontier/canal/balance.gd
```

The first suite checks both upgrades, release and pickup, repeated inputs, transfer death, interruption, plate handling and build exclusions. The gauge checks the hulls, couplings, purchase sites, Dry shift and Overtime. It also checks both flight paths, pier clearances, trolley wheels and sleepers, and all five Line gang rigs at rest, mid-pull and on return. The [balance record](Balance.md) uses five orders under each contract difficulty, each repeated without player actions during dispatch.

To rebuild either baked book, choose the corresponding script and a fresh work folder.

```sh
script=test/frontier/canal/pack.gd
# For Back shift instead use script=test/frontier/return/lock_kit.gd
work=$(mktemp -d)
godot --headless -s "$script" -- cast "$work"
blender -b --factory-startup -t 1 --python-exit-code 1 -P test/dry_road/bake.py -- "$work"/*.raw
godot --headless -s "$script" -- pack "$work"
```
