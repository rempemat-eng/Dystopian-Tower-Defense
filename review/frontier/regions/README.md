# Haul Board · coastal and winter trials

The same three jobs carry a valid claim in both districts. At the fuel berth a runner's order diverts one drum. At the boiler house the same order diverts a charge of heating oil. The size of the vehicle tells you its job, the cargo tells you where it's been working.

| Road study | Fuel berth | Boiler house | Rule held constant |
| --- | --- | --- | --- |
| [Runner](Runner.png) | Dry dispatch bag, raised intake and cork fenders on the fork | Wrapped starter, bar mitts and rear chains | Uses the open shoulder to get past a jam. Takes one unit. |
| [Bowser](Bowser.png) | Three exchange drums strapped into one rack with a common drain | One lagged tank, shuttered radiator, return hose and chains | Pushes the queue and crushes salvage. Takes three units. |
| [Picker](Picker.png) | The windward canvas comes off. A dock roller guides the recovery sling. | Hot return to a hooded winch, windbreak and chains | Stops to hook from behind. Recover the original wreck by stopping the tow. Takes two units. |

## What the pictures show

Each side is a new 3D fitting on an existing chassis, staged in Godot on the same stretch of Deadwater Pass. The paired lenses, road direction, sun, 35° tilt and High preset stay fixed. Keeping the desert road in view isolates the kit changes. These are vehicle studies for review. Neither the regional scenery nor a new dispatch is included.

Open a plate at 100% to judge the lower Play crops. They are native pixels from the 165% camera at 1920 × 1080. The larger views move the camera in for inspection. Blender computes cavity shading on the mesh. The game renders the final images. The sheet generator checks the rendered pixels against all twelve source crops.

## Read at Play

The three drum ends make the coastal Bowser the easiest swap to spot. The exposed fork and high boom still announce the other jobs. The Picker’s hot return disappears into the space under the boom at Play. The Runner’s chains and mitts read as texture at that distance. Use the coat, cargo and shelter for the regional distinction. No rule depends on spotting the small fittings.

Both Runner cradles now clear the swept tread by 41 mm in the full-size model. That check covers wheel rotation in the workshop pose. The six studies still need moving convoy and gate checks if selected for a dispatch.

## Reproduction

Run in a clean workspace with Godot, Blender, NumPy, ReportLab and PyMuPDF. Keep the intermediate meshes outside the project.

```sh
out="$(mktemp -d)"
godot --headless -s test/dry_road/regions/cast.gd -- "$out" runner bowser picker
blender -b -t 1 --python test/dry_road/bake.py -- "$out"/*.raw
godot --windowed --resolution 1920x1080 -s test/dry_road/regions/inspection.gd -- "$out" runner bowser picker
python3 test/dry_road/regions/plates.py "$out"
```
