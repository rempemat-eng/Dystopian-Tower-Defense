# Dry Dock 12 · Coastal proving ground

The tide pumps run on diesel. Keep the Haul Board out of the red tank at the east bend for ten waves. Lose the last fuel unit and the shift ends. This standalone trial leaves the campaign route and saves alone.

[Full view](Dock.png) · [A carrier descending](Lift.png) · [Workshop halfway down](Workshop.png) · [Four orders in all difficulties](Balance.md)

## First watch

From the repository root after import, run `godot -s test/frontier/dock/play.gd`. Before hiring, **D** changes difficulty and **C** changes contract. **H** opens the local orders. Press **Space** to start a wave.

* **Hold the ferry.** The high wharf ends at a one-truck lift. Press **F** once a wave for a 3.2 s stop. Call early to hold the next truck, or during descent to stop that load. The shore road keeps moving. Time the release so trucks reach the bend separately.
* **Check the slings.** A sealed load cannot be targeted normally while descending. It lands with six plates and takes four fuel if it gets through. Holding or weighing it before landing opens the sling, prevents those plates and cuts its draw to two.
* **Use the merge.** Choose **6** and click footing **02** for a Checkweigher that can reach the lift. The scale cannot damage a truck. Leave room and money for a second line at the bend. **W** then a road click runs a seawater pump for one fuel. The steel approach is dry.
* **Watch the cradle.** In wave ten, the Floating workshop stops halfway down. Press **F** during the two-second stop to prevent twelve plates. Alternatively, select a nearby Checkweigher and use **Tab** to set **Strongest** to cover the stop. A breach costs fifteen fuel.

| Scale fitting | Level two | Level three |
| --- | --- | --- |
| Q · Tare | Ignore light traffic. Slow freight for 2.2 seconds. | Overweight locks out the next cab for two seconds when checked freight clears the cage. |
| E · Duplicate | Earn three scrap for stopping a marked sling or collecting a marked Bowser wreck. | Goods received raises the tank ticket to ten scrap. A stolen or crushed tank pays nothing. |

A regular shift awards one star each for clearing the workshop wave, keeping ten fuel and opening fourteen slings. Dry shift shuts off the Spillway and retains the lift. Overtime adds repeating five-wave books with a workshop at each inspection. Pause between waves and press **O** to stand down.

## Two seconds to read the order

The [earlier frame](BeforeWarning.png) put a routine +18 receipt in the footer during the workshop stop. In the [same moment with the corrected priority](Workshop.png), the footer explains why to press F. In wave one the order now follows the call from waiting through release and directs attention back to the merge. Both frames come straight from the running game at 1920 × 1080.

## Reproduce

```sh
godot --headless -s test/frontier/dock/check.gd
godot --headless -s test/frontier/dock/gear_test.gd
godot --headless -s test/frontier/dock/balance.gd -- 1A0 1P0
godot --resolution 1920x1080 --windowed -s test/frontier/dock/play.gd -- /tmp/dock-watch
```

The camera samples follow a normal Standard shift. Add `--quick` after the output directory to photograph only wave one. The mesh archive is checked in. To rebuild the five Checkweighers, carrier and workshop, use a temporary directory and the same Blender bake as the convoy.

```sh
dir="$(mktemp -d)"
godot --headless -s test/frontier/dock/bake.gd -- cast "$dir"
blender -b --factory-startup -t 1 --python-exit-code 1 -P test/dry_road/bake.py -- "$dir"/*.raw
godot --headless -s test/frontier/dock/bake.gd -- pack "$dir"
```

The numbered footings stay painted on the concrete at every tilt. From very low angles the trestle rail can mask the bottom of 03. Standard and Overhead give a clearer view of those sites.
