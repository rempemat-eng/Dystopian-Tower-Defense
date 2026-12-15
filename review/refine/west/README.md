# Rag mill and Ropewalk · Works inspection

Each linked mill pair uses High at **1920 × 1080**, 35° and 300% inspection zoom. The earlier Ropewalk view is the original grid at Play zoom. These are unedited Godot frames from the build interval with the interface hidden. Use the separate [grid frames](../../logic/) to judge traffic.

| View | Earlier trial | Revised trial |
|---|---|---|
| Rag mill receiving road | [Water store](Before/MillCistern.png) | [Case, pressure lines and bolted signs](After/MillCistern.png) |
| Rag mill pond | [End-on pipe](Before/WashReturn.png) | [Offset risers and elbow union](After/WashReturn.png) |
| Stand scale on the first return | [Open](Before/TurnOpen.png) · [Closed](Before/TurnClosed.png) | [Open](After/TurnOpen.png) · [Closed](After/TurnClosed.png) |
| Ropewalk | [Earlier wide view](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/482e7f4/review/logic/canal/NE-Clear.png) | [Winding house and receiving tank](After/CanalCistern.png) |

The orange post at the mill was a supply pipe running directly away from the viewer. Its horizontal stretch hid behind the two vertical legs. The new bent header gives access to the bolted joint from the bank. The wet and dry legs are separated laterally by 75 cm at both ends of the wash bays. The iron trench below the drying screen carries the take-up reel. Open returns expose the whole weighing position between the guides. The closed screen still hides the floor and the base of the scale, as it blocks sight across the lane. Its upper mechanism remains visible.

Both tank ladders now have equal clearance on each side and three pairs of short cleats at the hoops. The receiving tanks use the same Union case as the oil and diesel yards. The bottom connection fills the glass and the upper one vents back to the vessel. The glass measures 15 × 85 cm. Its mechanical float and warning lamp still follow the simulation. The winding-house plate now sits on the outer sill, with a through bolt at either end.

The western service check passed **42 assertions**. The clearance test passed **239**, including all three camera tilts at Fit, Play, 244% and maximum zoom. It projects the installed equipment envelope across all five Stand scale configurations. The smallest margin in the open bay was 5 cm in ground coordinates. Rag mill's **328** dispatch and plant checks passed. These samples do not certify every build location or intervening animation frame.

To repeat, use a clean output directory and Godot 4.7.2 after import. To reproduce the earlier mill views, copy the same service camera script into a checkout of `482e7f4`.

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/mill/service_view.gd -- /tmp/mill-view
godot --windowed --resolution 1920x1080 -s test/frontier/canal/service_view.gd -- /tmp/lock-view
godot --headless -s test/frontier/west_polish_test.gd
godot --headless -s test/frontier/canal/yard_clearance_test.gd
godot --headless -s test/frontier/mill/check.gd
```
