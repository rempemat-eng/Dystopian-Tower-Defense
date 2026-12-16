# Eight grid readings

All PNGs use the full 1920 × 1080 back buffer. The grid is 16 columns by 9 rows. Each cell is 120 pixels square with A1 at the upper left. Grid lines belong on a viewing copy only. A single photograph cannot prove height clearance.

|Stop|Focus of the check|What I see|
|---|---|---|
|[Deadwater Pass](deadwater.png)|B5–E6, G6, D13, F15, H15|Gates and the bore yard clear the pavement. The right crossing post is close to the tank in projection. The price of a low wreck could disappear behind the dock. It now moves to the upper side. The two straight overlay lines in these earlier images have [a separate check](../lines/).|
|[Limekiln Cut](limekiln.png)|B3–B5, C11, E9, F14|The shed is back from the paint. The sign and the pit now have distinct footprints. The approach remains close to the top notification strip.|
|[Salt Exchange](salt.png)|D3–D5, C12–F13, G14|The crane feet are out of the lane and the crossing decks meet the approach. Light cabs at the pale edge lose contrast before the heavy ones do.|
|[Low Tide Works](coast.png)|E3, C13–D16, H13–H16|The road and the access track are separate. The bridge masks part of the low road. One cab can disappear behind the deck from this bearing.|
|[Rag mill](mill.png)|B4–C6, D15–E16, E5–F6, G4–G6|Traffic clears the stands and the receiving gate. Work screens hide the bottom of the centre post. The forecast clipped Patch balloon. The narrow strip now reads BALLOON and the guide retains its full name.|
|[Ropewalk](canal.png)|C3–C7, D7–G10, F11|The bunched loads stand out on the left. I can trace both rails and their centred sleepers under the transfer table. A wing projects over the landing, with no fixed post in its path.|
|[The thaw line](thaw.png)|B4–B12, C9–D14, E12–E15, H5–H6|Steam over the pond clears the north road. The approach comes close to the forecast. Riders can overlap at the grate from this angle.|
|[Dry Dock 12](dock.png)|C3–D5, D6–F8, F12–G14, H9–H16|Railings stop at the lift. The fenders sit between piles. The long load briefly covers the edge of the pit in projection.|

## The crossing, wave nine

[Before, NW HUD](../../logic/deadwater/NW-HUD.png) · [After, NW HUD](Crossing.png) · [Earlier identical tick crop for the fleet](../../play/Deadwater.png)

The two full views use the same orders, heading, 35° tilt and 165% zoom. The old frame is tick 3141. Smart orders moved the busy moment to tick 2418. These are two real moments in the same dispatch. The centre bore now has a water feed, the road has a paler worn surface and each Union post has a distinct footing. The after photo predates the [second coat](../paint/) and is useful for seeing why we reduced the paint coverage.

### Final Pass repeat

[Full frame, wave 9 at tick 2418](Pass-final.png). The same High preset and Play view now include the working wire, worn department paint, raised joints and final plant materials. The gate at E2–E4 and pump at D7–F9 clear the road. At E13–F14 the queue overlaps the drain in projection. The east tank partially covers the right post at F15. At H15 the wreck price stays above the dock. A projected overlap still deserves a second angle when checking ground clearance.

## Capture limits

The map photos are evidence collected over the pass. The western Medium tests began before the wire, final clothes and paint revisions. The eastern captures use later builds. For the physical lines use [the two close checks](../lines/). For current post finishes use the [roster](../). No camera or map geometry was changed for a capture.

The CSVs contain twenty consecutive frame intervals after twelve warm frames. The game advances by three simulation ticks per interval. Western sites were photographed immediately before sampling and eastern sites just after. The time column includes shared host scheduling delays, CPU rendering and presentation. Actor counts can change during a sample. These are stress windows chosen for road occupancy and activity, with no claim that the sampled tick is the slowest frame of an entire run.


### Medium at Play on Linux

The renderer here is Mesa llvmpipe, using the CPU for graphics. These sessions ran on a shared host with severe stalls. They **fail** a real-time frame budget. They cannot establish Mac performance or even a reliable ranking between stops. The 95th percentile below uses sample 19 of 20 in ascending order. Numbers include time waiting for the host.

|Stop|Peak traffic in window|Mean ms|95th ms|Worst ms|
|---|---:|---:|---:|---:|
|[deadwater](deadwater.csv)|16|21,224.5|30,901.5|38,288.7|
|[limekiln](limekiln.csv)|12|4,770.6|9,296.7|9,947.3|
|[salt](salt.csv)|15|7,842.8|12,087.4|18,979.1|
|[coast](coast.csv)|15|47,896.8|75,613.2|85,887.7|
|[canal](canal.csv)|10|17,586.8|27,102.4|28,282.1|
|[mill](mill.csv)|9|26,204.0|40,143.7|43,269.6|
|[thaw](thaw.csv)|15|7,000.4|9,767.5|11,872.4|
|[dock](dock.csv)|10|4,979.4|8,330.8|8,491.3|
