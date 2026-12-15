# Beyond the weighbridge

**Keep water in the east tank through ten waves.** Ropewalk and Rag mill are two separate shifts off Main 06. Both run from the Godot 4.7.2 source tree. They use their own crews, guides and dispatches, with no writes to Continue, either roster or campaign records. They remain outside the campaign and the four-stop Mac build pending hardware and grid review.

| [Ropewalk](canal/) | [Rag mill](mill/) |
|---|---|
| [![The transfer table mid-crossing](../logic/canal/Fit-HUD.png)](../logic/canal/Fit-HUD.png) | [![Wrapped freight and the final press](../logic/mill/Fit-HUD.png)](../logic/mill/Fit-HUD.png) |
| Every ground vehicle needs the transfer table. Cut a tractor loose before it boards, then decide whether to pocket the load or use it to stall the next train. The Lock dredger can seize it for a fast crossing. | Crews look across two roads through alternate rows of drying blinds. Expose a wrapped dray on the return or keep the short court open so the Felt press cannot pick up four layers. |
| [Ten grid captures](../logic/canal/) · [30 shifts](canal/Balance.md) | [Ten grid captures](../logic/mill/) · [18 shifts](mill/Balance.md) |

## Play from the project root

Import the project once, then run either stop. Closing the window ends the session.

```sh
godot --headless --import
godot -s test/frontier/canal/play.gd
godot -s test/frontier/mill/play.gd
```

Press **D** to change difficulty before the first trade. **C** cycles Duty, Dry shift without the Spillway and Overtime. In Overtime a local final machine returns every fifth wave after ten. Pause between waves and press **O** to bank the result for that session.

Press **N** instead for the [four-wave Back shift](return/). Its sixth slot hires a Stop block to slow a Pinch cab or a Rag picker to unwrap a Felt carrier. This short shift uses its own roster and goals. Press **N** before buying to return to Duty.

| Control | Action |
|---|---|
| 1–6, click, right click | Choose a crew, hire at a marked site, cancel |
| Select a post, Q or E, Tab, R | Buy a branch or its final fitting, change priority, sell |
| Space, X, P, Enter while paused or finished | Send a wave, switch speed, hold, restart |
| F | Run the canal capstan or change the open row at the mill |
| W, then click the road | Spend one water on the Spillway when charged. Check the price next to W for a free wash. |
| Click a wreck, V, J | Collect now, take loose loads between waves, buy back one water from wave seven |
| Arrows or middle drag, wheel, Home | Pan, zoom, return to Fit |
| H, G, T, M | Local guide, graphics, camera tilt, mute |

## Before these join the line

The [ten-wave runs](canal/Balance.md) exposed a dependence on Twin sheave on Ropewalk Drought. On the [mill](mill/Balance.md), the automatic Relief collection can pay less than waiting for a better load. Inspect the last crossings and the blinded crews from the grid frames. For balance, try a different order before comparing raw win totals. The trial results reset on exit.

[Six moving regional fittings](regions/) · [Campaign balance](balance/) · [Release criteria](../../EXPANSION.md)
