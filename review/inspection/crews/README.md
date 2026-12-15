# Crew inspection · Deadwater Pass

[Open the native sheet](Play.png) · [Capture script](../../../test/crew_sheet.gd) · [Placement examples](../../placement/) · [Firing and recovery sequences](../../feel/motion/)

The five columns show **stock, A2, A3, B2, B3**. Each row uses the same five legal plots at the crossing. These are unscaled 214 × 174 crops from the running game at 1920 × 1080, Medium, Standard 35°, Play 165%. The script lends visiting crews to the Pass, stages the budget and facing, buys the upgrades and hides the HUD. The placement and motion links above are earlier comparisons.

![All ten crews and both upgrade paths at Play](Play.png)

| Row | Crew | A2 → A3 | B2 → B3 |
|---|---|---|---|
| 1 | Ratchet | Feed drum → Double clutch | Side deck → Split shift |
| 2 | Pitch pot | Twin heads → Backdraught | Shutoff → Clean break |
| 3 | Stovepipe | Second pit → Aftershock | Listening set → Sounding line |
| 4 | Long sight | High stool → Still hand | Low rest → Through ticket |
| 5 | Bottle rack | Upper bank → Freight order | Call box → Last notice |
| 6 | Cloudburst | Upper pair → Second ceiling | Tracking dish → Low pass |
| 7 | Road comb | Roll up → Both verges | Gate chain → Axle stop |
| 8 | Tow hook | High line → Run back | Second drum → Right of way |
| 9 | Standpipe | Accumulator → Return main | Branch valve → Washdown |
| 10 | Night watch | Two lamps → Cross light | Radio shack → Roll call |

## What changed

- [Combat](../../../test/combat_test.gd) reproduced three failures. Buying both Ratchet upgrades between two jammed targets could drop the next shot with a script error. The post now records the previous jammed cab before any refit. Pitch pot could remember a spent jump after dousing or lend an unused jump to an ordinary burn after expiry. Each continuous burn now owns its own jump.
- [Workshop](../../../test/hud_test.gd) checks every displayed range at 90%, 100% and 115% UI scale. A 3.75 m Pitch pot previously advertised 3.8 m. The cards now show exact reach and distinguish cycles from shots. Tow hook warns when manual collection disables reeling.
- [Selection marks](../../../test/fx_test.gd) now share the Tow hook recovery check. A crew targeting a Picker advertises CUT CABLE only with the reel on and the wreck reachable. Road comb shows LAYING until the strip can actually take the next vehicle.

## What is still hard to read

The ten silhouettes separate cleanly on this background. The smaller second-level differences are subtle, especially the Standpipe controls and the capstan on Tow hook. The tank in the fourth column overlaps some crew feet in projection. The Road comb spans several sites in a single frame, so parts of neighbouring strips can appear in the crops. At Low Tide Works a deck can hide part of a low-road shed. Use Overhead to inspect that lane.

This is a fixed-pose check on Linux with software rendering. It does not cover every rotation, every overlap in a crowd, Mac frame pacing or the art of the gated local crews.

## Trial desk

The [trial controls](../../frontier/) used R for sale, so pressing the campaign reel shortcut could sell the selected post. The trial desk also lacked a way to turn the reel on. On a selected Tow hook, **R** or the new button beside Tab toggles reeling. **Delete** or **Backspace** (the usual Mac Delete key) sells any selected post. The [inland](../../../test/frontier/desk_test.gd) and [regional](../../../test/frontier/contracts_test.gd) input checks cover clicks, key repeat, targeting, pause protection, the refund and a restart without touching the campaign profile.

The separate trial check covered stock range and cadence, upgrade availability and the 65% refund across all 30 local configurations. Total spend on either path was 221 for Line gang, 219 for Stop block, 198 for Shift bell, 227 for Rag picker, 231 for Checkweigher and 209 for Condenser. These six are outside the campaign sheet above.
