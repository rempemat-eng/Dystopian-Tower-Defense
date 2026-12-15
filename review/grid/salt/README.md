# Salt Exchange · crossing inspection

[Northwest](NW-Clear.png) · [Southeast](SE-Clear.png) · [Earlier grid](../../logic/salt/)

The left half of each comparison comes from the original 15:29 capture. The right half shows the same tick of Empty return with the new steelwork. Both are native 1920 × 1080 captures at Play 165%, Standard 35°, High. Each grid cell is 120 × 120 pixels. The comparison tool adds a four-pixel divider and checks every source pixel.

## Three level crossings

![Northwest, before left and after right](NW-B12-H15.png)

At **NW C13–G14** and **SE D3–G4**, the old narrow box beneath the rails hid its sides at the play camera. The sleepers had a front lip with no enclosed ends. The rails actually stood 21.5 mm above the plate tops, and the wheel flats cleared the railhead by about 18 mm.

The new section carries a dark retaining course, sloping ballast and jointed steel along both banks. Four cast returns tie each crossing to the causeway. A 215 mm approach shoe rises 26 mm from the asphalt to the panel and railhead. The shunter and both skips use all twelve wheels, each flat seated across the rail.

![Southeast crossing](SE-C2-H5.png)

## Two service entrances

At **NW H1–I1** and **SE D16**, the red and white arms had been left across the driveways. The bases also intruded on the traffic lanes. The open arms now fold parallel to the actual verge. The posts have their own foundations outside the usable width, with at least 50 mm of lateral clearance.

![West drive](NW-G1-I3.png)

![East drive](SE-C14-F16.png)

## Verification

Both captures match wave 9 of Empty return at tick 3405, with simulation fingerprint `88b0a522b348`. The four crews, all 17 vehicles, their projected positions, 12 water, 75 scrap and previous wave results are identical.

The Salt art suite passed 189 checks. The 15 new checks measure the bank, railheads, inset plates, approaches, wheel contact, outside gates and foundations on the generated meshes. The train timetable, stop lines, vehicle routes and eleven crew positions keep their original coordinates.

To regenerate the full inspection set and check the four pixel comparisons from the committed files, run the following in an imported project.

```sh
godot --headless -s test/salt_art_test.gd
godot --windowed --resolution 1920x1080 -s test/grid_capture.gd -- --stop=2 --plan=Points --at=9:3405 --out=/tmp/salt-crossings
godot --headless -s test/grid_pairs.gd -- salt salt NW:B12-H15 NW:G1-I3 SE:C2-H5 SE:C14-F16
```
