# The working line at Play

Each pair uses the same place, clock (4.2 seconds), 35° view and **165% Play** pixel density at 1920 × 1080. The game renders a 672 × 408 window directly from the world camera on Medium. No resampling or sharpening. These are quiet plant inspections. See [traffic and interface](../maps/) for the busy dispatches.

|Stop|Before|After|Detail to inspect|
|---|---|---|---|
|Deadwater Pass|[Bore](before/deadwater.png)|[Bore](after/deadwater.png)|The strap, pins and inspection marks now follow the moving beam.|
|Limekiln Cut|[Kilns](before/limekiln.png)|[Kilns](after/limekiln.png)|Joints on the kiln jackets and a real handoff at the belt nose. The fall is intermittent.|
|Salt Exchange|[Crane](before/salt.png)|[Crane](after/salt.png)|A hinged hatch on the turning cab and a free swing with fixed cable payout.|
|Low Tide Works|[Intake](before/coast.png)|[Intake](after/coast.png)|Look for the cap mark inside the stationary guard and the weathered outer lip.|
|Ropewalk|[Transfer](before/canal.png)|[Transfer](after/canal.png)|A keeper on each spoke and a single worn mark on the hauling drum.|
|Rag mill|[Shed](before/mill.png)|[Shed](after/mill.png)|Two different repair battens and visible fixings on the roof vent.|
|The thaw line|[Boiler house](before/thaw.png)|[Boiler house](after/thaw.png)|Galvanised collars on the flues. Snow and metal take the light differently.|
|Dry Dock 12|[Lift](before/dock.png)|[Lift](after/dock.png)|Guide shoes on the corners of the cradle and a marked brake drum below the lift.|

## Repeat

Run the command in the checkout being inspected. The baseline was ab345d8 with the capture script copied in. The simulation remains in planning for these stills. Use the machinery test for movement, pause and handoff checks.

```sh
godot --resolution 320x180 -s test/survey/plant.gd -- /tmp/plant
godot --headless -s test/survey/machinery.gd
```
