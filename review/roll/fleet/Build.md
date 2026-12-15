# Board workshop · campaign stock

The [archive at a8c5ad2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/archive/pre-fleet-a8c5ad2) preserves the former game, photographs, indexed assemblies and all the source that made them. The old rolling-stock and boss fixtures also remain in this checkout for direct geometry regression tests. Save files identify jobs and traffic, never a mesh name.

## Rebuild

The four shared jobs draw from the [Dry Road bake](../../convoy/Rolling-stock.md). After changing the worker or workshop stock rebuild both packs. To rebuild the five other campaign jobs and the four final machines, run the following from the project root with Godot 4.7.2 and Blender 4.3.

```sh
folder=$(mktemp -d)
mkdir -p "$folder/local" "$folder/finals"
godot --headless -s test/dry_road/cast.gd -- "$folder" \
  local/buggy local/kite local/tipper local/flatbed local/tender \
  finals/collector finals/rake finals/jack finals/tug
blender -b -t 1 --python-exit-code 1 --python test/dry_road/bake.py -- "$folder"/*/*.raw
godot --headless -s test/dry_road/campaign_stamp.gd -- "$folder"
```

The game loads the resulting meshes directly. Each moving assembly keeps its own pivot and the continuous paint coordinates of the vehicle. The cast stores surface normals, baked visibility and distance to panel folds. Low drops the additional material samples. A separate fabric response keeps rust off the Glider's canvas.

| Job | Road length | Width at rest | Distinguishing feature |
|---|---:|---:|---|
| Buggy | 1.45 | 0.74 | Exposed suspension and a signal lid that opens as it brakes |
| Glider | 1.308 | 2.76 | Patched cloth over a light frame, pilot between the stays |
| Lime tipper | 2.15 | 0.90 | High-sided hopper shifts on its hinge as it lays dust |
| Recovery flatbed | 2.18 | 0.70 | Low twin ramps drop while a load is being rebuilt |
| Tender | 1.85 | 0.92 | The pods swing out before lowering, clearing the tread |
| Toll collector | 2.60 | 0.99 | A short wheelbase under a tall banded tank, with folding rail doors |
| Kiln rake | 2.60 | 0.98 | Tracks, ceramic flues and a lifting bucket with pinned arms |
| Rail jack | 2.60 | 0.90 | Long boom, suspended magnet and independent stabilisers |
| Gate tug | 2.60 | 0.91 | Paired capstans, a deck searchlight and a raised bow |

Dimensions use the road scale. The campaign keeps its existing wheelbases and queue lengths. The workshop dimensions include side fittings. The five local models and four final machines total 373,206 triangles across nine shared assemblies. They add about 6.4 MiB of compressed mesh stock.
