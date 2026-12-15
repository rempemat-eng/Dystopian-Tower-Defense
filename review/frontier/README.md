# Beyond the weighbridge

**Keep one unit in the tank through wave ten.** The two desert branches hold water. Dry Dock 12 holds diesel for the tide pumps and The thaw line holds heating oil. They run separately from the Godot 4.7.2 source tree. No trial writes to Continue, Day or Night, or the campaign records. The four-stop Mac build stays unchanged pending hardware and grid review.

[West yard corrections](../grid/) · [All native grid views](../logic/) · [Campaign and depot audio](../feel/audio/) · [Ledger controls and camera](../grid/desk/)

| [Ropewalk](canal/) | [Rag mill](mill/) |
|---|---|
| [![The transfer table mid-crossing](../logic/canal/Fit-HUD.png)](../logic/canal/Fit-HUD.png) | [![Wrapped freight and the final press](../logic/mill/Fit-HUD.png)](../logic/mill/Fit-HUD.png) |
| Every ground vehicle needs the transfer table. Cut a tractor loose before it boards, then decide whether to pocket the load or use it to stall the next train. The Lock dredger can seize it for a fast crossing. | Crews look across two roads through alternate rows of drying blinds. Expose a wrapped dray on the return or keep the short court open so the Felt press cannot pick up four layers. |
| [Ten grid captures](../logic/canal/) · [30 shifts](canal/Balance.md) | [Ten grid captures](../logic/mill/) · [18 shifts](mill/Balance.md) |

| [Dry Dock 12](dock/) | [The thaw line](thaw/) |
|---|---|
| [![Ferry landing and pump road](../logic/dock/Fit-HUD.png)](../logic/dock/Fit-HUD.png) | [![Frozen south bank and boiler train](../logic/thaw/Fit-HUD.png)](../logic/thaw/Fit-HUD.png) |
| Hold the lift while a truck comes down. Spend the brake on a Sling carrier to cut its draw in half, or save it for the workshop's two-second stop. A Checkweigher set to Strongest can interrupt the workshop. | Steam screens one pond. Switch the return to keep the busy bend clear or put a Condenser where it can work in steam. A Service van can vent both ponds. If the boiler finishes its job the frozen shoulder becomes a fast lane. |
| [Ten grid captures](../logic/dock/) · [37 measured shifts](dock/Balance.md) · [Workshop stop](dock/Workshop.png) | [Ten grid captures](../logic/thaw/) · [Heating oil receipts](thaw/Balance.md) · [Boiler opening](thaw/Boiler.png) |

**Two short warning windows.** The crew needs to read a depot debit, an open workshop or an active steam valve even when scrap is coming in. Compare the [old receipt](dock/BeforeWarning.png) with the [new order at the same instant](dock/Workshop.png). A [van vents](thaw/Valve.png). A [boiler thaws](thaw/Boiler.png). The order offers a wash only on a working grate with a charge and enough stock.

## Play from the project root

Import the project once, then run one stop. Closing the window ends the session.

```sh
godot --headless --import
godot -s test/frontier/canal/play.gd
godot -s test/frontier/mill/play.gd
godot -s test/frontier/dock/play.gd
godot -s test/frontier/thaw/play.gd
```

Press **D** to change difficulty before the first trade. **C** cycles Duty, Dry shift without the Spillway and Overtime. In Overtime a local final machine returns every fifth wave after ten. Pause between waves and press **O** to bank the result for that session.

At Ropewalk and Rag mill press **N** instead for the [four-wave Back shift](return/). Its sixth slot hires a Stop block to slow a Pinch cab or a Rag picker to unwrap a Felt carrier. This short shift uses its own roster and goals. Press **N** before buying to return to Duty.

| Control | Action |
|---|---|
| 1–6, click, right click | Choose a crew, hire at a marked site, cancel |
| Select a post, Q or E, Tab, R | Buy a branch or its final fitting, change priority, sell |
| Space, X, P, Enter while paused or finished | Send a wave, switch speed, hold, restart |
| F | Work the capstan, switch blinds, hold the lift or divert steam |
| W, then click the road | Spend one reserve unit to power the Spillway when charged. Check the price next to W for a free wash. |
| Click a wreck, V, J | Collect now, take loose loads between waves, buy back one reserve unit from wave seven |
| Arrows or middle drag, wheel, Home | Pan, zoom, return to Fit |
| H, G, T, M | Local guide, graphics, camera tilt, mute |

## Before these join the line

The [ten-wave runs](canal/Balance.md) exposed a dependence on Twin sheave on Ropewalk Drought. On the [mill](mill/Balance.md), the automatic Relief collection can pay less than waiting for a better load. Inspect the last crossings and the blinded crews from the grid frames. For balance, try a different order before comparing raw win totals. The trial results reset on exit.

At the dock, spending slot 02 on another Ratchet instead of the scale held one more fuel on Standard. It left five slings short of the local star. Early buying still carries some crews comfortably through Relief. On the snow road the winning Drought orders finished with 12 and 5 heating oil. A good early investment can leave both sites with little use for scrap in Overtime. These are replay observations. No human difficulty or Mac frame pacing result is implied.

Three returning vehicles now wear regional running gear on the road and the wrecked Bowser retains the local tank. The desk tests run through both refit branches, Overtime, Dry shift, loss, pause, restart and reserve-specific receipts. Both regional shifts currently reuse campaign music, the harbour score for the dock and the Exchange score for snow.

[Six moving regional fittings](regions/) · [Campaign balance](balance/) · [Release criteria](../../EXPANSION.md)
