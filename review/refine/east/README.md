# The thaw line and Dry Dock 12

The glass on each tank is now a local instrument. A crew can read it from the ground. The player gets stock, damage and placement information on screen. The instrument has 0.85 m of travel inside a housing 1.13 m high. Letter heights on the fixed enamel plates range from 85 to 141 mm.

## The thaw line

| View | Before | After | What to inspect |
| --- | --- | --- | --- |
| East bend · 230% | [Rack](before/Rack.png) | [Rack](after/Rack.png) | Compare the glass, tank and boiler plates with the crew at the bend. Look for the clear snow around it. |
| Oil stores · 300% | [Glass](before/Glass.png) | [Glass](after/Glass.png) | Two small tubes connect the glass to the tank. The roof rails open onto the ladder. |
| Fill station · 300% | [Heat](before/Heat.png) | [Heat](after/Heat.png) | Oil gate plate on the crosshead, boiler plate above the shutter, clear apron. |
| North pond · 300% | [Valve](before/Valve.png) | [Valve](after/Valve.png) | Service plates have bolts and brackets. The orange plot corners are gone. |

## Dry Dock 12

| View | Before | After | What to inspect |
| --- | --- | --- | --- |
| Receiving yard · 300% | [Diesel](before/Diesel.png) | [Diesel](after/Diesel.png) | Small glass to the left of the red tank, separate access ladders and no plot numbers on the concrete. |
| Wash bay · 300% | [Intake](before/Intake.png) | [Intake](after/Intake.png) | The pump appeared to straddle the fence in projection. Its whole frame now sits further back, with both pipes inside the bay. |
| Rescue ladders · 300% | [Quay](before/Quay.png) | [Quay](after/Quay.png) | Tyres hang between piles from paired steel bridles. Bent grips replace the flared yellow tips. |

## Reproduction and limits

Native 1920 × 1080 Godot PNGs on Linux, High, Standard tilt, HUD hidden at the opening build phase. Each pair uses the same camera target and zoom. The site geometry compares `b5d128a` with `2f3d727`. The inspection uses the real trial scenes. It isolates fittings from the player overlay and moving traffic.

```sh
godot -s test/frontier/thaw/instrument_proof.gd -- /tmp/oil
godot -s test/frontier/dock/instrument_proof.gd -- /tmp/diesel
godot --headless -s test/frontier/winter_clearance_test.gd
godot --headless -s test/frontier/winter_polish_test.gd
```

The checks sample the generated parts. They check the size and fasteners on 15 enamel plates, verify the tank stand-offs, sweep 48 rays through four ladder gates, check the fenders against the actual pile spacing and project the wash bay at all three tilts and three zooms. They also check the sight lines at the glass, service pipe burials and crew clearances. They do not prove that every possible prop overlap is gone.
