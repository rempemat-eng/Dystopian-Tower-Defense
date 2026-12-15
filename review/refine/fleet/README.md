# Dry Dock 12 · Steel under impact

[The common instrument at all four campaign stores](gauges.md)

The Floating workshop takes a direct hit beside the second weigh strip. At **45.50 seconds in wave ten**, its strike value is exactly 1. The old paint added the same strong light to the entire cab, tyres, deck, rails and trusses. The shipyard vehicles never supplied a shot direction, so the fallback plane treated every surface as facing the impact. This also affected the lock machinery, trial vehicles and trailer beds.

| View | Before | After |
|---|---|---|
| Play · 165% | [![Whole-body flash](before/Play.png)](before/Play.png) | [![Plate reflection](after/Play.png)](after/Play.png) |
| Close · 300% | [![Flat tyres and cab](before/Close.png)](before/Close.png) | [![Tyres, ribs and deck visible during the hit](after/Close.png)](after/Close.png) |

These are direct 1920 × 1080 Godot frames at Standard tilt on High. The camera follows the same working road and the same issued order as the old SE grid. Holding the rest of the site at `b5d128a` isolates the finish change. See the [live dock](../../logic/dock/) for the current quay fittings and signs.

The glint now catches worn edges above the axles. A known direction picks the struck side. A missing direction picks a small area of the upper cab, using the size of that particular chassis. The original materials, grain, wheel motion and impact timing stay in place. Steam road and mill specials use a separate vertex-painted surface without the flash.

## Measuring the change

At the same instant and at Close, the [render check](../../../test/frontier/dock/plate_proof.gd) compares the native world buffer with a second draw that suppresses only the impact reflection. Counts below use a red-channel rise over 0.165 on the 0–1 scale within the vehicle window. The published images always show the active hit.

| Preset | Bright pixels before | Bright pixels after | Pixels with a rise above 0.01 after |
|---|---:|---:|---:|
| High | 51,884 | 12 | 17,147 |
| Medium | 51,884 | 12 | 17,142 |
| Low | 51,639 | 0 | 17,327 |

The headless audit checked the active paint across campaign deliveries and all four final machines, the seven Dry Road builds including the trailer sections, the regional refits, the four proving grounds and the extra shifts. All 424 checks passed. It checks the mesh bindings and the response to a strike at every preset. The numerical screen test above covers the specific workshop incident.

```sh
godot --headless -s test/fleet_tint_test.gd
godot --windowed --resolution 1920x1080 -s test/frontier/dock/plate_proof.gd -- /tmp/workshop --check
```
