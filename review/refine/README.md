# Main 06 · Readability and inspection

The Mac comparison build is from `9c7095c`. It includes the four campaign stops, the shared HUD and the benchmark. The [Regional Line](../inland/) still runs separately. The four extra stops and the Second call changes belong to that trial.

## What changed

| Area | Finding and fix | Evidence |
|---|---|---|
| Screen and workshop | Prices, targets, bank state, footing numbers and stock lost belong to the player. The world holds the physical instruments. Select a crew or aim the pump to see its targets. F8 or Settings fades idle bars, the zoom control and planning marks. | [Screen comparisons](screen/) · [Text guide](../../TEXT.md) |
| Deadwater Pass | Retied service ladders, shortened the tank plate and installed a sight glass with a reachable bottom fitting. A previous scenery pass had reserved 74 more quarter-grid cells. The regression now verifies the new and legacy placement surveys separately. | [Tanks on the four original stops](fleet/gauges.md) |
| Limekiln Cut | Plant plates and ladder shoes now use the same scale and stand-off rules as the Pass. | [Kiln receiving tank](fleet/after/limekiln.png) |
| Ropewalk | Mounted the local gauge and ladder on the cistern. Kept the lock ID at inspection scale. | [Western yards](west/) |
| Rag mill | The lone post was a return pipe viewed end-on. The elbow now shows its return. The raised blind used to cover the Stand scale. It retracts below the working floor. The closed fabric still hides the lower feet. | [Open and closed](west/) |
| Salt Exchange | Pad labels appear during a purchase. The pad and its number select the same footing. A collapsed letter face at the G2 gate was removed. | [Placement](screen/) |
| Low Tide Works | The main already crossed below the drive. The stripe made it look exposed. Access pits now flank an uninterrupted surface. Sloped blades turn behind the fixed guard. Spray falls over open water and road splashes avoid the span. | [Fan, service drive and ladders](works/) |
| Dry Dock 12 | Fenders hang between piles. Pump and fence overlapped in projection at low tilt. The new setback clears them. A missing hit direction lit the entire Floating workshop. The reflection now catches the upper body without erasing the running gear. | [Quay](east/) · [Workshop impact](fleet/) |
| The thaw line | Scaled down the oil stores and boiler boards, removed orange plot corners, supported the shutter headers and attached the tank and flue ladders. In Second call, fast Ice runners hide in powder beyond a Ratchet’s short sight line. Grit settles them permanently. | [Plant inspection](east/) · [Matched Gritter controls](grit/) |
| Mac test | Select Benchmark on the title. The same 60 seconds of Low Tide Works run on each preset. The timed run exposed flying scrap over the results. The final panel suppresses transient layers. | [Timed run, limitations and results comparison](benchmark/) |

## Consistency decisions

1. Keep vehicle doors, operator decks, rungs and gauges as scale references. A plant ID belongs on an anchored plate. No building-size resource lettering or in-world payment values.
2. Keep the silhouette and the finish of a job through damage. Whole-model whitening concealed both its job and its facing. Apply the same reflection rule to trailers and recovery decks.
3. Colour identifies stock on the desk and in the tube. A coloured edge on a field note accompanies words, numbers or a refusal sign. Dry ground needs no badge.
4. Keep the saved key for the diesel berth so Continue still works. The guide, record, order, spill, recovery and receipt all call the cargo diesel. Keep oil short on gauges and heating oil in dispatches.
5. On future sites, check the projection as well as the footprint. The low view revealed the pump behind the fence. An open blind has to clear equipment at every tilt.

## Scope and limits

The Ledger audit measured 4,450 labels in 29 views at the three supported scales. Regional copy checks cover guide rows, shift variants, local crews, status text and dispatches. The checks sample real screens and test known bounds. They cannot rule out every overlap that live traffic can produce. The [grid archive](../logic/) uses unfiltered native frames. The original four map grids predate this inspection. Use the matched detail frames above for their revised hardware.

The Mac ZIP passed the universal binary, signature-page, Retina, licence and pack checks plus a 90-frame headless launch of the exported game pack on Linux. No Mac was available. The software renderer was under heavy shared load. Its numbers only verify the measurement and report path.
