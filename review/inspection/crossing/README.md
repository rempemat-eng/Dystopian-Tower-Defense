# Deadwater Pass pump yards

From the crossing, follow the road south to the reservoir. The two transformers lined up in front of the tanks and obscured a second problem. A full-size drive had been reused between smaller filters. Its handwheel intersected the left vessel and the drive cut into the right. The west pair had the same fault.

Three pumps now share a compact drive with a 40 cm handwheel on the aisle side. The manifolds fit each site. A short instrument lead runs between fittings on the tank roofs. The west downpipes reach footings, and a 90 cm opening in the fence gives access to the grated aisle.

The electrical feeder runs underground between low cabinets. The pressure pipe and feeder have separate road sleeves with matched inspection plates on either side. At the reservoir the intake passes under a braced landing, with steps through the landward rail and a closed rail at the wet end.

| Camera | Before | After |
|---|---|---|
| Play 165% · both pump yards | [![Masts in front of the east pair](Before/Play.png)](Before/Play.png) | [![Open sight line to the pumps](After/Play.png)](After/Play.png) |
| Reservoir 300% · east filters and road | [![Large drive intersects both filters](Before/Close.png)](Before/Close.png) | [![Separate pumps and paired road sleeves](After/Close.png)](After/Close.png) |
| Pumpjack 300% · west pair | [![Valve in the left vessel and blocked grate](Before/West.png)](Before/West.png) | [![Handwheel in the aisle and a clear path to the grate](After/West.png)](After/West.png) |

These are native 1920 × 1080 frames of the opening build phase at Standard 35° on Medium. The camera, map and zoom match. The after frames also include the updated wear and colour treatment. The game ran on Linux with the Compatibility renderer and llvmpipe. The build dock and route overlays are hidden for inspection.

`test/terrain_test.gd` measures valve and drive clearance and checks the intake, steps and supports. `test/service_clearance_test.gd` checks the connections, the road crossing and every triangle of the fence at the west entrance.

To repeat the three views from the project root, run

```sh
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/pier_proof.gd -- /tmp/pass-piers --pass
```
