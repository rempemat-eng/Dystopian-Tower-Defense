# Ten notes from the west yards

The replays start on the first wave and reach the original inspection clocks on Standard. Use the same 120 px cells on the new PNGs. The traffic clocks stay fixed while the camera pans. Neither yard writes to the campaign profile.

| Inspection | Before | Current | What to check |
|---|---|---|---|
| Rag mill · 45.20 seconds | [NW](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/0931985/review/logic/mill/NW-Clear.png) | [NW](../logic/mill/NW-Clear.png) · [HUD](../logic/mill/NW-HUD.png) | Sandstone at the rim, clear shed doors and the new blind equipment. |
| Ropewalk · 30.05 seconds | [NW](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/0931985/review/logic/canal/NW-Clear.png) | [NW](../logic/canal/NW-Clear.png) · [HUD](../logic/canal/NW-HUD.png) | West flight deck, air gap over the post and two running rails on each track. |

**Rag mill.** The original camera already measured 35°. The shallow roof pitches and unbroken sheet metal hid the shed fronts. The [west yard notes](mill/) show the three camera tilts, both states of the drying rows and the six scenery corrections. The seventh change is the [campaign Ledger](desk/). It keeps the same crew keys, costs, equipment control and camera across all four proving stops.

**Ropewalk.** The two apparent parked Gliders were active flights 160 and 161. Check **B11 and B9** in the new Play view. The [two decks](../frontier/canal/#west-bank-inspection) give the aircraft somewhere to take off and land. The nearest point on the entry arch has 36 cm clearance over the dredger. The eight table wheels now run on four centred rails. A separate inspection caught the animation treating the Line gang operator's head as a pulley with zero radius. The winch now turns independently. From Fit a flying wing can still briefly overlap the winch canopy in projection.

## Campaign follow-up

Replayed the existing [last two dispatches](../frontier/balance/) from wave one before making any further balance changes. Closing balances are water and unspent scrap. Arrivals count vehicles, so the water taken can be higher.

| Stop and order | W9 arrivals | W10 arrivals | Close |
|---|---:|---:|---:|
| Pass · Standard Tow | 2 | 3 | 11 / 16 |
| Pass · Standard Sun | 2 | 3 | 11 / 58 |
| Pass · Tow, withhold the final Spillway | 2 | 4 including the collector | Lost · 0 / 1 |
| Works · Drought Beacon | 0 | 3 | 7 / 6 |
| Works · Drought Cable | 3 | 5 | 2 / 62 |

Tow and Sun previously took four hits on nine and none on ten. Beacon previously finished with 13 water. The adjusted final escort now costs Beacon six water, while the narrower Cable win survives. These checks reproduce the previous tuning. There is still variation by order, and Standard Beacon remains generous. No second balance change was made.

[Departure and clear](../feel/gate/Whistle.png) · [Last debit](../feel/gate/LastLoad.png) · [Result](../feel/gate/Receipt.png) · [Recorded mixer output](../feel/audio/Dispatch.wav)

The clear receipt locks to the completed wave. The last debit lands before results, with the depot gauge at zero for 680 ms. Rechecked 18 receipt assertions, 456 audio cues, 63 mechanical effects, 202 final-machine checks, 45 signal checks, 180 camera controls and 2,680 tilt assertions. The mill and lock desk runs add 300 checks, including picking and marker alignment across 29°, 35° and 48°. These are scripted Linux runs. Listening on Mac speakers and validating frame pacing on Mac hardware remain open.

```sh
godot --headless -s test/finale_replay.gd -- 0 1 Tow Sun
godot --headless -s test/finale_replay.gd -- 0 1 Tow --hold
godot --headless -s test/finale_replay.gd -- 3 2 Beacon Cable
godot --headless -s test/frontier/desk_test.gd
python3 -B test/frontier/verify_grid.py review/logic/canal review/logic/mill
```
