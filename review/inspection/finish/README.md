# Roads, walls and paint

[Pump yard and reservoir repairs](../crossing/) · [Hidden faces](../FixedCaps.md) · [Display test](../../../test/surface_finish_test.gd) · [Camera script](../../../test/surface_proof.gd)

## Same water carrier, same instant

| Original | Current |
|---|---|
| [![Original wave two](Before/Bowser.png)](Before/Bowser.png) | [![Revised pump and road on wave two](../Bowser.png)](../Bowser.png) |

Look at the pair of tanks beside the pumpjack and the two filters in the lower right. The original valve wheel measured 1.19 m across. Its rim cut through the left tank and the drive intersected the right. The new 40 cm wheel mounts on the aisle side, above the transverse delivery pipe. The original solid bar through the tanks is gone. The service opening lines up with the west grate.

## Four stops

The comparison uses native 1920 × 1080 frames from the Linux Compatibility renderer, Medium at 35°. Each link opens an untouched PNG. Play is 165%, Close is 300%. The camera script uses the opening build phase without the dock. The left column uses the game at [183b54a](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/183b54a). The current frames include both the surface changes and local repairs.

| Stop | Before | After |
|---|---|---|
| Deadwater Pass · Play | [![Before Deadwater Pass at Play](Before/deadwater-Play.png)](Before/deadwater-Play.png) | [![After Deadwater Pass at Play](After/deadwater-Play.png)](After/deadwater-Play.png) |
| Deadwater Pass · Close | [![Before Deadwater Pass at Close](Before/deadwater-Close.png)](Before/deadwater-Close.png) | [![After Deadwater Pass at Close](After/deadwater-Close.png)](After/deadwater-Close.png) |
| Limekiln Cut · Play | [![Before Limekiln Cut at Play](Before/limekiln-Play.png)](Before/limekiln-Play.png) | [![After Limekiln Cut at Play](After/limekiln-Play.png)](After/limekiln-Play.png) |
| Limekiln Cut · Close | [![Before Limekiln Cut at Close](Before/limekiln-Close.png)](Before/limekiln-Close.png) | [![After Limekiln Cut at Close](After/limekiln-Close.png)](After/limekiln-Close.png) |
| Salt Exchange · Play | [![Before Salt Exchange at Play](Before/salt-Play.png)](Before/salt-Play.png) | [![After Salt Exchange at Play](After/salt-Play.png)](After/salt-Play.png) |
| Salt Exchange · Close | [![Before Salt Exchange at Close](Before/salt-Close.png)](Before/salt-Close.png) | [![After Salt Exchange at Close](After/salt-Close.png)](After/salt-Close.png) |
| Low Tide Works · Play | [![Before Low Tide Works at Play](Before/coast-Play.png)](Before/coast-Play.png) | [![After Low Tide Works at Play](After/coast-Play.png)](After/coast-Play.png) |
| Low Tide Works · Close | [![Before Low Tide Works at Close](Before/coast-Close.png)](Before/coast-Close.png) | [![After Low Tide Works at Close](After/coast-Close.png)](After/coast-Close.png) |

## What to look for

- **Colour.** The final world pass multiplies chroma by 1.10 around the original display luminance. The HUD is on its own layer. We checked neutral grey, sand, teal, slate and red on Low, Medium and High against the original grade. All 58 live checks passed. Gamut limits still apply to near-black and very bright pixels.
- **Roads.** The mesh carries distance from the local centreline, including changes in width and camber. Two irregular bands show where wheels have swept away dust. Deposits collect at the shoulders. The Pass picks up ochre, the Cut chalk, Salt a pale crust and the Works a darker wet silt. Salt’s vertical retaining walls stay outside the tyre mask.
- **Buildings.** There was one grit multiplier over the entire site. Wall splash now falls with height. Narrow vertical streaks follow gravity, and broad horizontal panels carry quieter deposits. The existing surface data still supplies the fine grain. On crews the sheltered parts of the occlusion bake collect more grime than the exposed boards. This remains a procedural treatment. It cannot infer the exact drain path of every sheet of metal.
- **Connections.** The Cut’s mast connects to a supported roof riser. Salt’s loading gantry has a fixed terminal clear of the travelling trolley. At the Works the crossarms face across the run and the feed between P04 and intake 03 passes under the access road. The two small cabinets on the Pass now mark a buried crossing.

Capture another pair after import from the project root. Supply the stop index from 0 to 3 and the graphics preset from 0 to 2.

```sh
godot --audio-driver Dummy --resolution 1920x1080 --windowed -s test/surface_proof.gd -- /tmp/finish 1 1
godot --audio-driver Dummy -s test/surface_finish_test.gd
```
