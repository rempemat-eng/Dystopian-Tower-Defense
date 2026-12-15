# The Dry Road · workshop record

The trial draws the seven original inspection models in 3D. The first trial spawn opens a shared 6.1 MiB mesh library (`art/trial_fleet.res`). The campaign can run without the library loaded. The bake contains 347,148 triangles across the seven vehicles, including both tanks of Last Draw. Low keeps the moving parts and drops two texture projections. Medium and High use the full enamel material.

| Vehicle | Length × width × height in map units | Live detail |
|---|---|---|
| Runner | 1.20 × 0.49 × 0.61 | Rider and chassis bank with the turn |
| Breaker | 1.51 × 0.64 × 0.43 | Rail shoes compress under load |
| Picker | 1.47 × 0.46 × 0.77 | Hook swings out, then pulls taut |
| Auger | 2.05 × 0.86 × 0.69 | Rotating screw and rollers descend into the gallery |
| Bowser | 2.05 × 0.81 × 1.47 | The cistern rolls over and can be hauled away |
| Road boss | 1.80 × 0.72 × 0.71 | The pennant lifts on command |
| Last Draw | 6.55 × 0.90 × 1.48 | Independent articulated beds release from the rear |

The drawbar solver uses the driven road station to place the next hitch, preserving the length of each rigid section through bends and the crossing. Each falling tank rests on its own changing cross-section. Tyres, rotating equipment, bodywork and paint share the same cavity bake. Individual Auger tread links remain fixed to their guides. The wheels turn inside them.

## Rebuild after editing a model

From the repository root with Godot, Blender and NumPy available, run

```sh
mkdir -p /tmp/dust-cast
godot --headless -s test/dry_road/cast.gd -- /tmp/dust-cast runner breaker picker auger bowser chief train
blender -b -t 1 --python test/dry_road/bake.py -- /tmp/dust-cast/*.raw
godot --headless -s test/dry_road/stamp.gd -- /tmp/dust-cast
godot --headless -s test/dry_road/drawbar_test.gd
godot --headless -s test/trial_rig_test.gd
```

The packer rejects a stale bake if positions or normals differ from the workshop kit. It checks all moving intervals and preserves the triangle count. The first test sweeps the three sections through the desert roads. The second exercises the live renderer, including steering, contact, pause, quality changes, tank separation, damage and a return to an ordinary run.
