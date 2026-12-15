# Pump house inspection

The plates use the running game at 1920 × 1080, High, Standard tilt, 300% inspection zoom. The camera and clock match within each pair. The gameplay bars are hidden so the plant stays visible. These frames compare the original trial at `b5d128a` with the updated scenery, plant plates and receiving glass. No cropping, resizing or sharpening was applied.

| View | What to inspect | Original | Revised |
| --- | --- | --- | --- |
| Low Tide Works · intake | Pitched vanes, swept tips, rolled lip, one replaced blade and a separate dished wire guard. At left the P04 drive is uninterrupted between two capped service pits. | [Before](Before/Intake.png) | [After](After/Intake.png) |
| Low Tide Works · return | The upper ladder shoes now land below the sloping cap. Look above the return tanks at the flyover for the absence of airborne white slashes. | [Before](Before/Return.png) | [After](After/Return.png) |
| Low Tide Works · receiving tank | The approach follows the tangent of the curved wall. Both handrails return to the shortened landing. | [Before](Before/Glass.png) | [After](After/Glass.png) |

## What changed below the surface

- The P04 main already ran underground. The teal strip painted over its cover looked like an obstruction. The surface band is gone. Both access collars now sit beside the full-width drive.
- The old storm used tall quads falling through the whole site. Falling spray is confined to open sea. On land only small pavement splashes remain, sampled on exposed asphalt with a setback from the return span. The preset counts stay at 16, 36 and 62.
- The new intake blades have front and back faces, a rolled leading edge and a different pitch from root to tip. They rotate behind the fixed guard. The differences are easiest to see at inspection zoom.
- The receiving plates have fixed physical dimensions. Resource names and quantities belong to the screen layer. The tiny enamel plant codes can disappear at Fit.

## Checks

`test/plant_integrity_test.gd` samples actual shoe ends across the four stops, checks the hall crossing against the survey track and verifies weather locations and blade dimensions. `test/coast_overlap_test.gd` intersects moving and fixed triangles at three positions. These samples supplement visual review. They cannot certify every edge at every camera position.

To capture again, run a graphical Godot session from the project root with `godot --resolution 1920x1080 --windowed -s test/plant_proof.gd -- /tmp/plant 3`. Stop indices are 0 through 3.
