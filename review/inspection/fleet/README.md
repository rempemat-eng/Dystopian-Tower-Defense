# Convoy inspection

## One pass over Deadwater

| Before | After |
|---|---|
| ![A hit floating above the wing](Before.png) | ![The same trace reaching the pilot](After.png) |

These are native 560 × 480 crops from 1920 × 1080 frames on Medium at 35° and Play zoom. The [capture script](../../../test/glider_proof.gd) holds one Glider on the actual ninth-wave route and one Ratchet trace at the same instant in each build. It hides the dock and navigation layer for comparison. This is a controlled in-engine exposure.

The Glider mesh ignored its route elevation. At cruise the pilot flew 2.55 m below the point used by the shot, about **118 display pixels** in this view. The departure and arrival heights were wrong too. All 120 sampled projections failed before the fix. Both routes on each campaign map now agree with the navigation cue and shot to within the wing's small animated rise and fall. Ropewalk converts its raised decks to an offset from the same route, preserving its original flight path. The correction leaves combat and arrival times alone.

## What else was checked

| Stock | Checks and findings |
|---|---|
| [Campaign fleet](../../roll/fleet/Issued.png) | Inspected Runner, Buggy, Glider, Picker, Bowser, Auger, Lime tipper, Recovery flatbed and amphibious Tender. Checked guide and scene mesh identity, moving parts, preset changes, pause, recovery and loose or towed wrecks. Three paint issues share the same body within a job. |
| [Local final machines](../../roll/fleet/) | Toll collector, Kiln rake, Rail jack and Gate tug retain their distinct poses. Checked plate loss, warning hardware, working lights, moving magnet and contact. |
| [Dry Road builds](../../roll/cabs/) | Checked the four shared jobs plus Breaker, Road boss and Last Draw. The Picker cable began at the cab. The line now follows the Picker hook while paying out and under tow, at every tilt and zoom stop. A cold pause keeps an Auger already in a gallery underground. |
| [Wheel clearance](../../../test/dry_road/tread_test.gd) | A loaded Picker could push the rear tray through a tyre on a hard turn. The trial now shares campaign suspension limits. All 72 sampled Picker tyre poses and 36 Runner poses clear their frames in both versions. |
| [Last Draw](../../../test/trial_rig_test.gd) | Cab hits lit the rear tank and detaching it transferred the flash to the next part. The cab and tanks now respond independently. The [drawbar sweep](../../../test/dry_road/drawbar_test.gd) found a minimum 0.193 m between trailer shells on the Pass. |
| [Coastal and cold-weather kits](../../frontier/regions/) | Runner, Bowser and Picker passed 218 checks covering the six regional refits, including fittings, wheels, materials, headroom and the moving hook. |

The Dry Road clearance sweep found 38 mm between the closest sampled queued bodies and 58 mm during a moving pass. These are narrow margins. The tests sample travel and articulation, so they cannot rule out every momentary overlap. Fine pilot and cab details are easier to inspect at 300% than at Fit.

Repeat with Godot in the imported project.

```sh
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/glider_proof.gd -- /tmp/Glider.png
godot --headless -s test/line_fleet_test.gd
godot --headless -s test/frontier/canal/gauge.gd
godot --headless -s test/load_motion_test.gd
godot --headless -s test/trial_test.gd
godot --headless -s test/trial_rig_test.gd
godot --headless -s test/trial_clearance_test.gd
godot --headless -s test/frontier/regions/region_test.gd
for job in cab runner breaker tread drawbar
do
  godot --headless -s "test/dry_road/${job}_test.gd" || exit 1
done
```
