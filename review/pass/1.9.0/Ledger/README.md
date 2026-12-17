# Regional Line · Ledger review

The route folds at The thaw line. Open [stops 01–08](Regional.png) and [09–12](Return.png) using the two numbered tabs. Left and Right walk through the stops, including the fold. Page Up goes back to 08, Page Down goes to 09. Numbers 1–8 pick a position on the open sheet. A locked ticket names the stop to clear. [Chain ferry](Ferry.png) shows the Challenge contract.

The [crew order](FerryOrder.png) puts the first slot in hand on arrival at any of the upper stops. Place it yourself, select a different crew, or cancel placement. Training and the guide use the same equipment as the campaign.

| First issued | Field card | Training |
|---|---|---|
| First draw | [Wrecking ball](Card-ball.png) | [Fire rate, Heavy fall or Street sweep](Train-ball.png) |
| Chain ferry | [Quay runner](Card-ferry_hand.png) | [Range, First volley or Settle in](Train-ferry_hand.png) |

At First draw, look for the [Shutter lorry](Card-shutter.png) and the [Ward breaker](Card-ward.png). At Chain ferry, compare the [Line boat](Card-lineboat.png) towing a cuttable cart with the [Ballast king](Card-ballast.png) and its [released cart](Card-ferry_cart.png). Each gets a first-sighting action and a longer guide entry.

## Reproduction

These native 1920 × 1080 captures use a demonstration ledger with two stars on each stop to make every button and card available. The records are illustrative. To regenerate them, run `godot --windowed --resolution 1920x1080 -s test/frontier/line/line_proof.gd -- /absolute/path/to/output`.

The automated tests include the title, plate clicks through 12, direction keys, first-sighting records, crew orders, the 21-row Training register, the three contracts and the final settlement hand-off. For the transition test the game receives the final simulation tick with the last convoy spent. The full traffic runs are separate. No physical Mac was used to make these images.
