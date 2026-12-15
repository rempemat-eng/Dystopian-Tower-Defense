# Second call · fitting register

Each sheet shows a Union installation and its Haul Board counterpart on the left. Follow the middle column for Q and the right column for E, matching the refit keys. The two middle-stage and final fittings attach to the same footprint at every stop.

| Region | Road job | What to watch |
|---|---|---|
| [Ropewalk and Rag mill](decant.png) | Stand scale and Skin cart | The slings swell when a queue stops the cart. Watch the balance lift its weights and the slings collapse against their top bars. Fit a second balance to handle a pair, or keep the rack and cross-feed another tank. |
| [The thaw line](grit.png) | Gritter and Ice runner | Insulated pipes and a chained skid support the hopper. The feed screw turns as the sled drops its brake. This stops snow spray, restoring Ratchet reach beyond 4 m. Split chute brakes the next 4 m of the queue for 1.5 s. Hot sand clears steam within 3 m of a sled. |
| [Dry Dock 12](capstan.png) | Mooring post and Pontoon van | A deck on four piles carries the bitts. Both guards rise on the ferry and fold flat on a mooring or at the last bend. Twin bitts holds a moored van on the lift for 1.6 s. The other branch adds a salvage cradle, then a working sling. |

These are staged Godot views at 1920 × 1080, 35° and 184 pixels per map metre. The models, materials, shadows and final grade come from the trial. They sit on an inspection floor. The plate shows full skins, guards up and the brake raised. Use the road captures to judge actual scale and overlap.

The compressed stock library contains 257,206 triangles across 18 complete configurations. The three vehicle bodies measure 1.52 × 0.78, 1.22 × 0.30 and 1.67 × 0.94 map metres respectively. The plate preserves their relative size. Low keeps the silhouette and articulated parts with a simpler surface lookup. The tread shoes stay on their guides while the bogies turn.

The sweep exposed a hopper screw clipping a sloped chute, a drum rubbing its hose, a front bogie under the motor and wheels clipping the upper wing braces and flotation collars. The repaired fittings and their spray passed 203 checks. The geometry probes sample selected moving edges against the static mesh and allow contact at bearings, spindles and the inner roller face. They cannot prove clearance between all poses or on every placement.

## Reproduce

From the project root with Godot and Blender available, use a fresh directory. The bake uses the fleet’s 22-ray ambient occlusion and edge-distance pass. Packing verifies the original coordinates and normals before saving. Place all the files in the same folder.

```sh
stage=$(mktemp -d)
kit=test/frontier/relief/art
godot --headless -s "$kit/bake.gd" -- cast "$stage"
blender -b -t 1 --python-exit-code 1 --python test/dry_road/bake.py -- "$stage"/*.raw
godot --headless -s "$kit/bake.gd" -- pack "$stage"
godot --headless -s "$kit/rigs_test.gd"
godot --resolution 1920x1080 --windowed -s "$kit/plates.gd" -- "$stage"
```
