# Four stops in the field

**Review state.** These are playable greyboxes. The exact campaign files still match v1.8.0. The field build uses its own Godot project, app identifier and user directory. Nothing here opens stop 09 on the Regional Line.

## Read the road first

Each image is a 1920 × 1080 Fit capture at 35° on wave 3, 27 seconds into combat. The road choices, buildings and convoy routes work. The empty yards and approaches still need art review.

| Stop | How to read the two roads | Still open |
|---|---|---|
| [09 · The long siphon](siphon.png) | Western crews fire twice on returning loads. The eastern flume puts Runners near the cistern. A wash every 13 seconds interrupts tows. | The merge has a double shoulder seam. The northern header crowds the HUD. The opening minute can be quiet. Check the timing of the first fast entry. |
| [10 · First draw](draw.png) | The broken market blocks guns on the west. A Wrecking ball can move a parked lorry and fold the shutter. Medicine leaves the clinic through either door. | The open clinic apron needs a clearer service entrance. Watch the shutter’s far side for hidden hits and the final three turns for late losses. |
| [11 · Wind registry](registry.png) | The inside cut shuts out passing riders during the drift. Bowsers use the longer south road. Their jackets start on wave 15. | Keep the salt bed pale. Break up the empty central crust and make the return of the passing lane easier to see. The survey measures 25 waves, one fewer than the plan. |
| [12 · Chain ferry](ferry.png) | Both slips drain one store. Quay runner can change banks but loses its shot during the crossing. A second gun can cover that interval. | The quay needs service aprons and a better end treatment. The field simulation introduces the tractor and two detached carts on separate ramps. The uncoupling animation lives in the kit. The field scene does not yet show the split offshore. |

## Plough clearance

| Before | After |
|---|---|
| ![The plough touches the old valve](Berth-Before.png) | ![Room between the blade and moved valve](Berth-After.png) |

These are matching native crops of an **isolated approach**. We removed the posts and dispatched the tractor with its carts so it could reach the end. The tractor centre in both frames is at x 16.409, z −3.710. These pictures are separate from the ordinary shift films.

The old valve cut into the plough over the last part of the approach. We moved the paired inlets and their connected gauge 0.69 m toward the tanks. The [regression check](../../../../test/season/gate_test.gd) sweeps the front vertices of the live model over the last 30 cm in 1 cm steps. The narrowest fore-and-aft clearance to the inlet lug is now 0.314 m. This checks the finish. On the tightest bend the plough reaches the edge paint, which warrants another check with moving traffic.

The loss receipt also appeared at the outer slip when the inner cart escaped. The field simulation now uses the end of the actual road for both losses and capped arrivals. In the test, the tractor and carts take 2 diesel apiece, a fourth arrival takes zero, and the last two indicators appear at the inner berth.

## What passed

- The [paired runs](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50116836428) agreed on reserve, purchases, pressure, stars and results at both speeds. The preflight ran 1,630 checks. It exercises stage prices, loadouts, placement, midpoint and final machines, both nine-step new posts, retry and the berth fixtures.
- The separate selector opened every stop, dispatched real traffic, retried and returned. A second pass through 09 found no saved campaign changes. The exported pack ran the same four launch paths. The local checks used Linux and the pack’s scripts. Native Mac launch and sustained rendering remain open.
- The existing campaign check set is in the [1.8.0 pack](../../1.8.0/README.md). No campaign code, art or rules changed in the field project commits.

## What still blocks admission

The reference orders establish pacing for one buyer per route. They share the starting gun and later use Long sight. Try builds without that pairing. Revisit the quiet openings, late loading bursts, clearance through moving traffic, reduced colour, equipment silhouettes, cue origins and service access. Final art, animation and sound still need review on all four. The all-angle logic captures belong to that later pass.

The [uncapped High measurement](../../../../test/highgate/README.md) requires a physical Mac. The rendering clock used for the films cannot prove 60 fps. No physical result is available for any of these four. Keep them detached.
