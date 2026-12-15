# Site inspection · equipment in motion and crew access

[Original pump yard and repair](../crossing/) · [Placement survey](Placement.md) · [Material comparison](../finish/) · [Hidden geometry check](../FixedCaps.md)

The original red wheel was a shutoff on a pump assembly. Reusing the whole skid at smaller banks drove the handwheel into one filter and the motor into the other. The new wheel is 40 cm across on the aisle side. The same question applied to everything around it. Can the part move through its full stroke, can the crew get to it, and can another crew build inside that space?

[![The repaired depot, water gauge, west ladder, pumpjack and tanks at maximum zoom](Current/reservoir-Close.png)](Current/reservoir-Close.png)

## Sites

The captures are 1920 × 1080 frames from Godot at Standard tilt with the main HUD hidden for inspection. Each pair shows the same part of a stop at 165% and 300%. The four campaign sites use Medium. The four trial yards use their High capture setting. All views are at the start of a shift with traffic off so the fittings remain visible. Each site name links to the findings and test boundaries.

| Site | Play | Close | Inspect |
|---|---|---|---|
| [Deadwater Pass](Deadwater.md) | [Play](Current/deadwater-Play.png) | [Close](Current/deadwater-Close.png) | Pumpjack and counterweights, handwheel, tank aisle and fence |
| [Pass reservoir](Deadwater.md) | [Play](Current/reservoir-Play.png) | [Close](Current/reservoir-Close.png) | Climb left of the gauge, intake outside the walkway and service line beneath the shed |
| [Limekiln Cut](Limekiln.md) | [Play](Current/limekiln-Play.png) | [Close](Current/limekiln-Close.png) | Crusher flywheels, readable C3 plate, office and scales |
| [Salt Exchange](Salt.md) | [Play](Current/salt-Play.png) | [Close](Current/salt-Close.png) | Crane foot, magnet, scrap bin and raised drive |
| [Low Tide Works](Coast.md) | [Play](Current/coast-Play.png) | [Close](Current/coast-Close.png) | Intake fan, keeper access, cooling drums and pump halls |
| [Ropewalk](West.md) | [Play](Current/canal-Play.png) | [Close](Current/canal-Close.png) | Capstan, cart pull-in and rails |
| [Rag mill](West.md) | [Play](Current/mill-Play.png) | [Close](Current/mill-Close.png) | Pulper clearance, wash tank and loaded paper pallets |
| [Dry Dock 12](Winter.md) | [Play](Current/dock-Play.png) | [Close](Current/dock-Close.png) | Deck hatches, mooring points and crane feet |
| [The thaw line](Winter.md) | [Play](Current/thaw-Play.png) | [Close](Current/thaw-Close.png) | Receiving gate, tank gauge and valve station |

## Checks and boundaries

The final campaign placement sweep reused the 12,495 original sample positions with 50 idle crew configurations at the largest game scale. On the repaired geometry, 121 sampled positions had at least one intersection above 35 cm before applying placement rules. The shop rejected all 121. Every numbered Salt pad and every original suggested campaign build location stayed available. Saves keep previously installed crews, so an older installation can show its original overlap until sold. The [placement notes](Placement.md) cover the spacing between samples and the separate road survey.

The seven new or expanded suites passed 1,294 checks in Godot 4.7.2. These comprise 603 Pass fitting checks, 297 placement checks, 21 at Limekiln, 37 at Salt, 41 at the Works, 226 at Ropewalk and Rag mill and 69 at Dock and Thaw. The additional service, terrain, hidden surface, finish, receiving, site, sharpness and layout runs passed 5,866 checks. These are targeted reruns after the repairs. The [120 earlier full shifts](../Balance.md) are a gameplay baseline. The placement suite repeated the scripted purchase orders with funding supplied. No combat values, wave definitions or convoy routes changed in this overlap pass.

The relevant suites now run with `INLAND=1 bash test/check.sh`. The placement sweep and the broader triangle and assembly surveys were one-time inspections. The committed tests exercise the affected locations and motion envelopes. Some supports, pipe sockets and hinges intentionally meet. The checks cannot rule out every momentary contact between sampled poses, untested free placements or two separate objects briefly lining up from one camera angle.
