# Haul Board · machines on the road

[Open at full resolution](Issued.png) · [Drivers and trial builds](../cabs/) · [Mesh stock, dimensions and rebuild](Build.md)

![The thirteen campaign machines and two wreck states on the Pass](Issued.png)

The first two rows cover the nine campaign jobs. The bottom row starts with the four local final machines. The last two Bowsers show a loose wreck and a wreck under tow. To compare size and materials, the inspection script holds each actor at a fixed point on Deadwater Pass, with the final machines partway into their warning. These are **posed** at the normal 35° camera on Medium. The crops keep one source pixel per pixel, at Play and maximum zoom. The arrow on the road gives scale.

The running campaign, title and guide now share the vehicle stock. Dry Road still has exclusive use of the Breaker, Road boss and Last draw. Four shared jobs keep the same traffic roles and lengths. The other nine retain their local rules. The three regular paint issues share geometry within a job. The loose and loaded wrecks are hard to tell apart in this plate because it hides the cable, marks and HUD.

The wheel test caught front hubs steering away from bends. The linkage test caught the tipper and gate panels turning into the frames. Steering now follows the road bearing and those hinges open to the free side of the mount. The wheel, spring and hinge clocks stop together on pause.

## Repeat the inspection

Run in the imported project with a graphics device and a 1920 × 1080 game window.

```sh
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/fleet_proof.gd -- /tmp/Issued.png
godot --headless -s test/line_fleet_test.gd
```

The framing test checks projected vertices before taking either photograph. The first run caught a clipped Toll collector. Enlarging the inspection crop kept the game camera and vehicle scale intact.
