# Salt Exchange · clearance review

I checked the Fit and four Play views in [the grid set](../../logic/salt/) against the yard assembled by Godot. Several errors were visible only with a crew on pad 8 or the crane in motion. The grid set predates the repairs.

| Area | Finding and repair in 7d82153 |
|---|---|
| West launch ramp | The south edge of pad 8 caught the ramp bracing. With a crew installed, the number plate also pierced the deck. Set the dock back 0.211 m and attached the plate to the east corner. The build point and stencil stayed put. |
| East recovery strip | A salt pile rose around the apron supports. Moved the pile east of the platform and windsock. |
| West loading yard | The returns bench cut into the spur serving the siding. The short approach now passes the bench and turns in beside the gantry. |
| Both container stacks | Ladder rungs disappeared into the corrugated face partway up. Moved the rails outboard with two pairs of wall brackets per ladder. |
| South pump house | The rising drive overlapped the shed corner and a buried service cover. The return pipe entered the electrical cabinet. The approach now clears the wall, the cover sits on the shoulder and the cabinet sits between the two feeds. |
| Last brine outlet | The wheel emerged through the recessed Spillway cover. Moved the outlet 0.34 m down the bank, still draining into the same pan. |
| East recovery crane | The base ended above the salt. The mast pitched through the cab and the rear stays rotated through the deck. Extended the footing, fixed the mast to the slewing deck, pinned the boom ahead of the cab and attached moving stays to the tip. |
| Transfer and discharge | The overturned tanker started about 0.22 m below the bench, hung roughly 0.42 m below the magnet and sank through the skip floor. Reset the pickup, roll, lift and discharge around the installed tanker mesh. The magnet now meets the body and the tanker settles into the scrap. |

No changes to convoy roads, placement rules, timing, credit, range or targeting.

## Evidence and limits

- [37 focused checks](../../../test/salt_overlap_test.gd) inspect generated vertices, rung positions, apron and utility clearances, transfer heights, the magnet and the moving rig at 41 points from pickup through release. [189 Salt art checks](../../../test/salt_art_test.gd) cover the drive grades, crossing surfaces, all eleven pads, warning signs, freight gates, moving trolley shoes and vehicle corner sweeps. [47 service checks](../../../test/service_feeds_test.gd) include the supply drops above the west hut and the gantry end post. All three suites passed headless.
- For the audit I split the fixed mesh at the construction calls and compared triangle bounds and separating axes across nearby groups. I reviewed contact locations at the siding stops, wheels, legs, switches, boxcars, canopies, parking bays, gates, fences, power drops, outlet castings, pan edges, platform anchors, tank bund, pipes and shed walls. Pipe sockets, joined foundations, shared track beds, buried edges and deposits running into pan margins are deliberate contacts.
- I also swept each suspended spreader through 25 lateral positions against its own gantry. Neither tray, cable nor motor fouled the fixed truss. The moving crane check uses the road tanker's body mesh, including its rotation and scale.
- These checks sample the built yard. They cannot exclude all self-intersections within individual prop meshes, contacts between samples, every moving load and crew combination or occlusion in a particular camera view. They do not measure Mac rendering.
