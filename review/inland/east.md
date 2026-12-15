# The harbour and heating valleys

The four new yards stay in the source trials. This pass leaves the original campaign, hiring sites, convoy routes, controls, dispatches and resources alone.

| [Dry Dock 12](../logic/dock/) | [The thaw line](../logic/thaw/) |
|---|---|
| [![The fender wall, ladders and rescue rings](Quay.png)](Quay.png) | [![Heating oil store and the inspection trail](Fuel.png)](Fuel.png) |
| Standard tilt, 300% around (12, 7) | Standard tilt, 230% around (22, −0.4) |

Both stills were captured from the trial scenes at 1920 × 1080 on High, at the beginning of the shift with the HUD hidden. The images link to the original frames. The site links lead to the separate busy-wave grid sets.

## Dry Dock 12

The apron had a painted margin, but no way to climb back out of the water. The quay now has three fixed ladders between the fender piles. Each has steel returns, a rescue ring on a bracket and a short grip marking on the landward side. Rust runs below the anchors. A broken salt line traces the wet section. Testing the step off each ladder found the old retaining wall coming up through the top of the coping. Lowering the backing wall cleared the climb and uncovered the kerb paint.

The lighter has separate hull courses, draft marks following the hull, bolted inspection hatches and ventilators. The H 21 stencil was almost invisible against the pale cabin. It now sits on a dark enamel board. Ashore, workshop rails bed on timber with end stops, and the cable drums rest on bolted chocks. Check the [western berth](../logic/dock/SW-Clear.png) and [quay ladders](../logic/dock/SE-Clear.png).

## The thaw line

At the boiler works, ash settles nearest the source. Wind leaves long streaks and a bank against the fractured rock shelf. The snow follows the slope of each tank, leaving the ladder approach open. Roof runoff lands on a grate away from the shutters, and the day house has separate melt channels beside the two hot flues. A broken line of boot prints leads from the sight glass toward the return station. Ice seams disappear with the ice when steam opens the pond. Check the [boiler apron](../logic/thaw/NW-Clear.png) and [oil gate](../logic/thaw/SE-Clear.png).

## Verification

Godot 4.7.2 on Linux passed all 1,710 checks in the following six suites.

| Script under `test/frontier/` | Passed |
|---|---:|
| [winter_polish_test.gd](../../test/frontier/winter_polish_test.gd) | 95 |
| [winter_clearance_test.gd](../../test/frontier/winter_clearance_test.gd) | 69 |
| dock/check.gd | 191 |
| dock/gear_test.gd | 288 |
| thaw/check.gd | 984 |
| thaw/inspection.gd | 83 |

The new checks probe the actual rendered ladder and retaining-wall triangles, bounds of the added ship fittings, road and station separation, snow repeatability, melt fittings and ice seams. The other suites verify depot meters, mechanical travel, equipment operation and existing depot clearances. The narrow tests sample relevant spaces. They cannot guarantee every moving part stays clear between poses. The ship and water finish are stylised, and snow deposits are fixed for the shift. Native Mac performance still needs hardware testing.
