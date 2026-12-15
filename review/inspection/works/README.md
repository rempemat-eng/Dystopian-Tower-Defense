# Trial yard inspection

These four stops and two Back shifts still run separately from the campaign. The fixes preserve their road layouts, dispatch books, prices and progress rules.

## Behind the ferry

Try Dry Dock 12 at Low tilt and 300% zoom with the ferry raised. Pick the Checkweigher with **6**, then point to footing **02**. Previously only the dial cleared the lift. The whole preview and the rear number plate should now be visible. Clicking the sign or the underlying pad hires the crew in the same place. Once hired, the crew sits behind the machinery and ordinary occlusion resumes.

| Before | After |
|---|---|
| [![Only the dial clears the raised lift](DockBefore.png)](DockBefore.png) | [![Checkweigher preview and raised plates](Dock.png)](Dock.png) |

Both frames come directly from the 1920 × 1080 game viewport at High on Linux. The first is an intermediate inspection after the trestle plates at 03 and 10 had already been lifted. The second includes the corrections at 02 and 04. Low here describes camera tilt.

## Six local surveys

Each crop contains the level-one model **before payment**. The original local trade stays available on **5** when the Back shift puts its special crew on **6**.

| Left | Right |
|---|---|
| Ropewalk · Line gang | Back shift · Stop block |
| Rag mill · Shift bell | Back shift · Rag picker |
| Dry Dock 12 · Checkweigher | The thaw line · Condenser |

| Initial survey | Revised survey |
|---|---|
| [![Early placement previews at native scale](SurveyBefore.png)](SurveyBefore.png) | [![Revised placement previews at native scale](Survey.png)](Survey.png) |

Open either sheet for unscaled 540 × 324 crops. The first row shows the change from a toothed towpath edge to a worn verge. In the middle row, the survey clears the rollers at Sort and Turn. The actual blinds still affect targeting.

The framing and placement points match across both sheets. The Dock crop repeats the corrected 300% view from above. The five other captures use Standard tilt at 210% zoom. Both sheets use High-quality graphics.

## Checks and limits

- **[Ropewalk](../../logic/canal/)** — A severed cart rolls sideways. Its receipt, hit area, line and capstan pull now follow the visible cart. Water carts no longer emit engine smoke at the cut point. The clearance test sweeps the Chain tractor, both carts and the Lock dredger around the towpath. The closest coupling gap measured 0.229 m.
- **[Rag mill](../../logic/mill/)** — Sort and Turn rollers can hide a new foundation from a low camera. Surveys clear them, while the 328 mill checks include blind travel, the Covered dray, the repair stop and the Felt press. The Back shift guide retains both Shift bell branches alongside the Rag picker.
- **[Dry Dock 12](../../logic/dock/)** — 288 checks cover moving supports, Sling carrier and Floating workshop clearances, the Checkweigher and all four rear numbers. Each sign is tested at Fit, Play and 300% at all three tilts. Spillway aiming now explains why the high deck stays dry.
- **[The thaw line](../../logic/thaw/)** — The Condenser uses its real foundation in the preview. A voluntary Spillway draw reduces the gauge without a false raid lamp. Interrupt orders for the Service van and Travelling boiler stay above ordinary scrap receipts.
- **All four** — The desk checks use the real control handlers for purchases, affordability, pausing, guide, refits, sale, Spillway aiming and wave transitions. The loss test sends two vehicles through together, including a Picker towing a wreck. The receipt keeps the decisive vehicle and counts the stolen scrap. Some dispatches are fast-forwarded for these assertions. No Mac performance conclusion follows from these Linux runs.

Reproduce the control and geometry checks from the project root after import.

```sh
godot --headless -s test/frontier/desk_test.gd
godot --headless -s test/frontier/contracts_test.gd
godot --headless -s test/frontier/canal/gauge.gd
godot --headless -s test/frontier/mill/check.gd
godot --headless -s test/frontier/dock/gear_test.gd
```
