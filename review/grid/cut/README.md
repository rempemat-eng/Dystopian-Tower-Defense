# Limekiln Cut · grid review 03

The left side of each comparison comes from the [15:29 inspection](../../logic/limekiln/). The right side shows the corrected geometry at the same 35° Standard tilt and 165% Play zoom. Night freight, wave 9, tick 3762. The six posts and the 19 road vehicles have the same simulation fingerprint, `f27795f2ba5a`. Two vehicles are on the high grade, ten on the rail grade and seven on the shared road. Each half retains the original 120 px cells, with a four-pixel divider between images.

## Northwest

[Clear](NW-Clear.png) · [HUD](NW-HUD.png)

![Tipper flour and LK 02, original at left](NW-A3-C7.png)

* **B4–B6**. Three layers of flat polygon paint made the Tipper's trail look like broken paving. Chalk now fades to zero around each mote. The grit still catches light. The same road distance and time govern lost sight. Only the dust uses the soft edge.
* **C4**. The crossed eye warns that long sight lines are blocked. It now avoids the projected corners of the sloped LK 02 plate at each tilt and zoom. The black disc is gone.
* **[H6–H7](NW-G4-I8.png)**. The panel was the Glider recovery deck. The exit arrows now sit on the westbound lane. The deck keeps a shallow bevel, a chalk approach, a wing stencil and threshold keys. The windsock stays outside the flight path.
* **[H1–H2](NW-F2-H5.png)**. The clinker drum shadow used the full servicing area, including space for access. A narrower concrete sill supports the saddles. The west end no longer paints the gravel red.

![Exit traffic and recovery deck](NW-G4-I8.png)

## Southeast

[Clear](SE-Clear.png) · [HUD](SE-HUD.png)

![Turnout, elbow joints and inspection strip](SE-H5-I9.png)

* **H6–H8**. The original inspection stripe sat below the ballast and two short risers ended underground. There are now continuous buried pipe runs at both rail crossings. Curved elbows, flanges and white bands lead into the covers. The covers sit above the ballast and below the sleepers.
* **[E15–F16](SE-D14-G16.png)**. A dark foundation on the empty half of a stock bay made it look like a hole. The bay now has a jointed concrete slab, timber supports and worn fork marks. The only dark shape beside the load is its cast shadow.
* **[C5 and C6–C7](SE-B4-D8.png)**. The striped panel was one of two decorative louvres. Neither was a Spillway. Both went, along with two handrail ends and two abandoned drill stems embedded in the rock. The stop bars, warning lamps, active grates and fan are unchanged.

![Empty stock bay and timber supports](SE-D14-G16.png)

## Check the replay

Run the following in a freshly imported project. The [original inspection](../../logic/limekiln/Frame.json) remains the anchor for the remaining grid reports. The second command checks the fresh ten-view set. The comparison tool reads the four committed replacement files and checks the pixels on each side.

```sh
godot --windowed --resolution 1920x1080 -s test/grid_capture.gd -- --stop=1 --plan=Lift --at=9:3762 --out=/tmp/night-freight
python3 test/logic_frames.py /tmp/night-freight/limekiln
godot --headless -s test/grid_pairs.gd -- limekiln cut NW:A3-C7 NW:G4-I8 NW:F2-H5 SE:H5-I9 SE:D14-G16 SE:B4-D8
```

Both captures have the same simulation fingerprint, crew and vehicle origins, road occupancy and wave history. There were 12 water and 1 scrap left. No route, travel time, build site, hazard limit or Glider trajectory changed.
