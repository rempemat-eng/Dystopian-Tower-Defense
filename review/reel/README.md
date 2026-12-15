# Tow hook · the return line

![Before at left and revised winch at right](ReturnLine.png)

A Runner slips past a wrecked Bowser at the crossing. Its passage adds six scrap to the value of the wreck. The player can take the load early or let the Tow hook finish winding.

| Wave tick | Seconds | What to watch |
|---|---:|---|
| 1011 | 16.85 | The wire hangs below the arm. The player can still take 18 scrap. |
| 1083 | 18.05 | The wreck now pays 24. The wire is taut and the brass sleeve has nearly reached the drum. |
| 1104 | 18.40 | The pull cleared the lane at tick 1098. A short piece of steel travels along the retracting wire. |
| 1116 | 18.60 | One payment heads for the counter from the reel. The amount holds above the old wreck site. |

The first column uses the previous effects canvas. The second uses the same simulation state, camera and clock with the revised effects. Each panel is a 432 × 308 native crop at (718, 387) from a 1920 × 1080 frame, separated by four pixels. No resampling or sharpening.

Deadwater Pass, Standard, wave 2, Tow order from [pass_orders.gd](../../test/pass_orders.gd). Medium graphics, Standard tilt, Play 165%. The existing replay issues each order and plays both waves from the initial purse. All captures use the live fleet. Manual salvage still starts at the wreck. Changing speed leaves the payout readable for the same time.

Run `godot --headless -s test/fx_test.gd` to check the wire at each tilt and zoom, payout attribution and selling during the receipt.
