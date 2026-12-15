# The Dry Road  /  proving shift

**Settings → Dry Road Trial → On** adds **The Dry Road** to the title screen. Pick five crews and a difficulty. Defend the Pass for ten waves in one sitting. Press **H** for each load and its counter. The toggle starts off. Disabling it during a trial lets you finish that run.

[Setting](Setting.png) · [Title](Title.png) · [Crew register](Register.png) · [Moving models](../convoy/Rolling-stock.md)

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
