# Main 06 · Eight watches

[Survey](line/) · [Four inspection grids](../logic/) · [Working fleet](kit.md) · [Second call and receipts](variety.md) · [Listen to all three regions](feel/Signals.wav)

[![The pipe from Deadwater Pass to the northern railhead](line/First.png)](line/First.png)

**Hold at least one unit through ten waves.** In the dry country the Union owes the farms their morning water. A breach at the harbour would salt the main. Beyond the gate, the pumps need diesel and a northbound shipment must reach the infirmary before the heating oil runs out.

## Play the source trial

From the extracted Godot 4.7.2 project root, run the import once, then open the survey.

```sh
godot --headless --import
godot -s test/frontier/line/play.gd
```

Click a stop or press **1–8**. **D** changes difficulty. **Enter** starts an open shift. **P** pauses and **B** returns from pause or results. Leaving ends the current attempt. A ten-wave Duty victory at any difficulty opens the next stop. The survey records each difficulty separately and counts the best stars once per stop, up to 24. The file is `user://line-eight.cfg` with a previous copy alongside. It never imports progress from the four-stop game.

**Order.** Deadwater Pass → Limekiln Cut → Ropewalk → Rag mill → Salt Exchange → Low Tide Works → Dry Dock 12 → The thaw line. Five desert stops teach the crossing, grades, lock, blinds and pad choices. Low Tide is the last water watch. The lift and the steam returns come last because the player has to manage both position and timing. See the [story and difficulty proposal](../../EXPANSION.md) and [later chapter tickets](line/). Later survey screenshots use example stamps.

The original maps use their campaign crews and local controls. The four new stops have independent rosters and equipment. On these roads use **1–6** to select a crew, **Q/E** to refit, **F** for the local machinery, **W** for a spill and **Space** to start a wave. **H** gives local instructions. To inspect a new stop directly, replace `line` in the launch command with `canal`, `mill`, `dock` or `thaw`. Direct play leaves the route book alone.

## Where to inspect

Use the native PNGs at actual size. Each has 16 × 9 cells of 120 pixels. Rows run A to I from the top, columns 1 to 16 from the left. Each stop has Fit and four Play corners, each with and without the interface. The road users, orders and exposure times match across each pair.

| Stop | Read the road | Change to inspect |
|---|---|---|
| [Ropewalk](../logic/canal/) | Hold the queue or cash in the load before the table crosses. | [The winding drum](../logic/canal/NW-Clear.png) bears at both ends. The power feed clears the turns of rope. Look for grates, service approaches and the old waterline. |
| [Rag mill](../logic/mill/) | Open a line through the blinds without giving up the other court. | [Earlier loading doors](../inspection/overlap/Current/mill-Play.png) · [Current apron](../logic/mill/SW-Clear.png). The dray route turns past the rolls and rejoins the return. The southern wash bays have screens, inspection landings and a buried drain. |
| [Dry Dock 12](../logic/dock/) | Moor an early van or save the manual brake for the Floating workshop. | [Quay](Quay.png). The retaining wall clears the ladder returns. Recessed fenders, rescue rings, chocked drums and hull draft marks give the edge working scale. |
| [The thaw line](../logic/thaw/) | Switch steam before traffic enters the bend, then protect the boiler return. | [Oil rack](Fuel.png). Snow lies against the shelf and tank skirts. The ladder stays accessible. Ice seams disappear when the pond thaws. |

[Lock and mill detail](west.md) · [Quay and snow detail](east.md) · [Runner, Bowser, Picker and crew fittings](kit.md)

## Second call

On a new road press **K before the first purchase** for a separate four-wave job. **6** hires the local specialist. Each has two branches with a third-level fitting. The existing ten-wave duties and the original campaign keep their rosters. Short jobs, Dry shift and Overtime earn no route stamp.

| Region | What changes the convoy | What to try |
|---|---|---|
| Dry country | A jam opens a Skin cart’s spare bags, masks the driver and doubles its draw. | [Stand scale](second/mill-Play.png) drains the bags. Catch two at once or close a tank on the following Bowser. |
| Harbour | A Pontoon van raises its sides on the lift and screens direct hits. | [Mooring post](second/dock-Play.png) folds them. Stall the lift or strip a diesel drum. |
| North | Ice runners sprint under cover of steam. | [Gritter](second/thaw-Play.png) takes away the sprint. Brake the following queue or expose nearby cabs. |

[All branches and counters](relief-models/) · [Eight live views, all 24 orders and eight control runs](variety.md) · [The winter placement test](bends.md)

The [departure, loss and clearance signals](feel/) share an interval. Listen for the water pipe, dock pawl or boiler trap. A charged arrival moves the brass float, flashes the lamp and prints the debit and stock left. Deliberate spending lowers the float quietly.

## Verification and limits

- Linux, Godot 4.7.2. The 25 scripts in the optional inland suite ran individually across the pass and targeted reruns. They reported **7,290 assertions**, plus the Ropewalk clearance check, 12 Back shift runs and 24 Second call runs. The route controller test uses the actual eight shifts with a supplied end-of-wave condition to check transitions. It does not count as eight full playthroughs.
- **23 of 24** Second call orders won. Split chute lost the last oil on Drought. With equal purchases and 31 sleds caught, moving Long sight from the west bend to the middle return changed a loss to six oil left. A well-timed manual steam switch can still make the Gritter less attractive. The salvage branches can have more than 200 scrap left.
- At the mill a roller can hide part of the Stand scale base. Its weights and upright remain visible. Fine winter chains and deck fastenings need close zoom. Samples of moving parts cannot rule out every overlap. The native grids are for independent review.
- The standalone Mac build and production saves remain unchanged pending Matt’s hardware test. Visual checks here used Linux Compatibility rendering. Mac frame pacing, trackpad input and audio remain unverified. Run `INLAND=1 bash test/check.sh` for the full project and trial suites together.
