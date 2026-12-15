# The Dry Road  /  proving shift

**Settings → Dry Road Trial → On** adds **The Dry Road** to the title screen. Pick five crews and a difficulty. Defend the Pass for ten waves in one sitting. Press **H** for each load and its counter. The toggle starts off. Disabling it during a trial lets you finish that run.

[18 balance runs](Balance.md) · [Setting](Setting.png) · [Title](Title.png) · [Crew register](Register.png) · [Moving models](../convoy/Rolling-stock.md)

The campaign still has its own Buggy, Toll collector, waves and vehicles. A trial has no reserve slot, workshop advantage, unlocks, stars, discoveries or checkpoint. Returning to the title leaves Continue pointing at your campaign.

| Look for | What changes on the road | Your move |
|---|---|---|
| Runner · 1 water | Takes the shoulder around a jam | Cover the exit with Ratchet |
| Breaker · 2 | Buffers close for one second at its first eligible queue, then nudge one light vehicle ahead | Flood the car during compression |
| Picker · 2 | Stops to hook a loose tank, then tows it | Take the wreck first or spill over the cable |
| Auger · 3 | Goes underground in the marked gallery | Cover the far end |
| Bowser · 3 | Crushes loose wrecks | Take exposed scrap early |
| Road boss · 4 | A two-second signal lets one following Breaker try a shoulder pass on one of three wide stretches | Stop or wet the flag car, or occupy the shoulder |
| Last Draw · 20 → 12 → 4 | The rear tank and cab can take damage separately. Each lost tank cuts the draw by eight and leaves a salvageable load | Use the rear target to cut the loss. Stopping the cab drops every attached tank |

The original Glider still crosses the Pass. Leave room for a crew that can reach it. The Road boss cannot send two escorts or hand an order to a new car halfway through a call. A dropped tank is a wreck, never a second bounty or a new arrival.

The balance runner takes a mode number and optional order names. For example, run `godot --headless -s test/dry_balance.gd -- 1 Tow Air` at the project root. The three modes use 0, 1 and 2 in menu order.

## Running on the Pass

[First deployment](Order.png) · [Counter book](Counters.png) · [One-second buffer](Buffer.png) · [Two-second flag](Escort.png)

![Last Draw with both loads at Play](LastDraw.png)

[Same turn at 300%](Pins.png) · [One trailer left at the crossing](OneLoad.png)

These are native 1920 × 1080 frames from the Standard Tow order, using the public setting, crew register and starting budget. The two-tank frame is at 165%. **One load** shows the callout drop from 20 to 12. The replay ended with 11 water and 35 scrap. Run `godot --windowed --resolution 1920x1080 -s test/dry_frames.gd -- /tmp/dry-frames Tow` to repeat the seven in-game captures.

**What went wrong in testing.** The Breaker could start a shove outside the gate before a Spillway order was legal. It now waits until its centre is on the playable road. The first pass check used rounded body sizes and only seven longitudinal positions. Sampling the actual packed bounds every 10 cm found a margin as small as 8 mm. Moving the permitted escort 5 cm farther out increased the sampled minimum to 58 mm. The rear axle of a double tank now keeps the crossing closed after its cab leaves. A Runner's can shelf overlapped the swept tyre, so both cradles moved back between wheel and rider.

The trial initially borrowed campaign Drought advice and changed campaign boss portraits. The order register, Relief preview, help and hover now distinguish the trial cars from local machines. The inspection strip and hints read current attached loads. Stars are zero even in the trial's internal result. Pausing works, but you cannot save or resume a trial.
