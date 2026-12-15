# Haul Board · machines on the road

[Open at full resolution](Issued.png) · [Glider pilot](Pilot.md) · [Picker towing at Play](Recovery165.png) · [At 300%](Recovery300.png) · [Drivers and trial builds](../cabs/) · [Mesh stock, dimensions and rebuild](Build.md)

![The thirteen campaign machines and two wreck states on the Pass](Issued.png)

**11 is the Toll collector, the final machine at Deadwater Pass.** 10 and 15 are a Bowser wreck before and after a Picker takes it. The original last panel hid the cable and omitted the Picker, leaving two nearly identical photographs. The new panel follows both actors through the hook timer until the tow is at its full 1.72 m separation. The hook, line, towing notice and value come from the live effects layer.

The first two rows cover the nine campaign jobs. The bottom row starts with the four local final machines. The last two Bowsers show a loose wreck and a wreck under tow. To compare size and materials, the inspection script holds each actor at a fixed point on Deadwater Pass, with the final machines partway into their warning. These are **posed** at the normal 35° camera on Medium. The crops keep one source pixel per pixel, at Play and maximum zoom. The arrow on the road gives scale.

The running campaign, title and guide now share the vehicle stock. Dry Road still has exclusive use of the Breaker, Road boss and Last draw. Four shared jobs keep the same traffic roles and lengths. The other nine retain their local rules. The three regular paint issues share geometry within a job.

The wheel test caught front hubs steering away from bends. The linkage test caught the final machines’ shields swinging into their diagonal braces. Steering now follows the road bearing and those hinges open to the free side of the mount. The wheel, spring and hinge clocks stop together on pause.

## Repeat the inspection

Run in the imported project with a graphics device and a 1920 × 1080 game window.

```sh
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/fleet_proof.gd -- /tmp/Issued.png
godot --headless -s test/line_fleet_test.gd
```

The framing test checks projected vertices before taking either photograph. The first run caught a clipped Toll collector. Enlarging the inspection crop kept the game camera and vehicle scale intact.

## Load and mounting inspection

The two sides of each model are shot with the in-game camera and shader on a matte floor. Each view is framed separately for close inspection. Use the road plate above to compare physical sizes. The Tender has its pods folded, the Glider sits above the floor and the final machines display their side plates.

| Job | What to look for |
|---|---|
| [Buggy](Buggy.png) | Driver behind louvres, canopy posts, folded caution lid behind the seat |
| [Glider](Glider.png) | Seat suspended between stays, pilot below the sail, rear cage |
| [Lime tipper](LimeTipper.png) | Rolled cover on the hopper rim and steps under the cab |
| [Recovery flatbed](Recovery.png) | Cab guard, amber lamps and hinges on the loading rails |
| [Tender](Tender.png) | Strapped cans, rub rail, side flotation and stern drive |
| [Toll collector](TollCollector.png) | Tank bands, rear access ladder and front plate |
| [Kiln rake](KilnRake.png) | Bucket cheeks pinned to two lifting arms and twin stacks over the tracks |
| [Rail jack](RailJack.png) | Boom, sheaves, suspended magnet above its cradle and stowed shoes |
| [Gate tug](GateTug.png) | Capstans, cab light, stern ladder and tyre fenders |

Run `godot --audio-driver Dummy -s test/dry_road/local_proof.gd -- /tmp/quarters` to generate these nine pairs.
