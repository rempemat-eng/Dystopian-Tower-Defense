# Dustline 1.8.0 · Before the taps open

[Campaign proposal](../../next/FullGame.md) · [Unlock schedule](../../next/FullGame.md#issue-and-first-encounters) · [Training and rewards](../../next/FullGame.md#counting-what-the-player-earns) · [Release checks](../../next/FullGame.md#what-must-pass)

**Design review only.** The live campaign stays at eight stops, 19 active crews and 30 vehicles. The proposed return journey adds eight stops, three crews and eight machines. The plans show intended routes. The Godot sheets and clips use staged encounters to compare scale, shape and motion. Live traffic, placement, balance and clearance still need separate checks.

## What to look for

[Old and new Play crops](Changes.md) · [Eight convoy palettes](Livery.png) · [The scale check](Scale.md) · [Light and paint keys](../../next/plans/light-and-livery.png)

**First compare the bottom rows.** The close portraits fit each subject separately. The 165% views keep the same scale. Head of line now runs 30% longer than Last Draw. Look for the split plough, armed front and rear decks and two working couplings. Each section has a job, and losing it changes the train.

**Then watch the harbour.** Ballast king carries two detachable loads behind the armoured ferry tractor. Both leave on their own wheels. Quay runner has a staffed carriage on live rope. The gun pauses in transit. The brake house and drum sit behind its travel line.

**What’s still uncertain.** A close look helps distinguish the barrels on the moving Quay runner. The Shutter lorry’s open screen and the wider front axle of Head of line still need clearance testing on bends with moving traffic. The 38-model measurement compares parked footprints. It does not test swept paths. The second half still needs admission checks on each route.

**For Matt.** Judge whether the final train reads as the greatest threat in the bottom row and whether the Quay runner operator stays visible on the move. No release or profile action is needed for this review.

## Eight route plans

| Plan | Store at risk | Decision to look for |
|---|---|---|
| [09 · The long siphon](../../next/plans/09-the-long-siphon.png) | Water cistern | Cover the double bend or catch riders on the shortcut? |
| [10 · First draw](../../next/plans/10-first-draw.png) | Clinic medicine | Push the shutter aside or guard both doors? |
| [11 · Wind registry](../../next/plans/11-wind-registry.png) | Bore tank | Trap bikes where the sand closes in or cover the longer haul? |
| [12 · Chain ferry](../../next/plans/12-chain-ferry.png) | Berth diesel | Cover the first landing or move the carriage to the second slip? |
| [13 · Filter beds](../../next/plans/13-filter-beds.png) | Clean water | Take the wreck before the wash or keep the queue? |
| [14 · Snow gallery](../../next/plans/14-snow-gallery.png) | Heating oil | Fire along the upper turnout or guard the gallery exit? |
| [15 · Kilometre zero](../../next/plans/15-kilometre-zero.png) | Spring pump house | Follow the yard light or use Night watch to cover another approach? |
| [16 · Tap street](../../next/plans/16-tap-street.png) | Gravity tank | Interrupt the hose coupling or cover both taps? |

## Three crew comparisons

Start with the **Play row at 165%**. Then use the close view and the 1.75 m figure to check scale. Each sheet compares the proposed post to an existing crew.

| Proposed crew | Comparison | Motion with sound | All nine states | Scrap from Issue to a complete post |
|---|---|---|---|---|
| 22 · Wrecking ball | [Blade crew](kit/ball.png) | [Swing and recovery](kit/ball.mp4) | [Tooth drum or Long reach](kit/ball-refits.png) | [148 → 431](kit/ball-prices.csv) |
| 23 · Quay runner | [Line gang](kit/ferry.png) | [Transfer and volley](kit/ferry.mp4) | [Quick sling or Landing party](kit/ferry-refits.png) | [123 → 372](kit/ferry-prices.csv) |
| 24 · Bore gun | [Long sight](kit/bore.png) | [Shot and recoil](kit/bore.mp4) | [Long throw or Double track](kit/bore-refits.png) | [154 → 453](kit/bore-prices.csv) |

Issue → II → III leads to one choice. The sheets mark each step with the purchase key. Q1–Q3 show as L1–L3 on the road, and E1–E3 as R1–R3. The price links give proposed purchase costs, running totals, effects and resale. [Changed pixels at close and Play](kit/Visibility.csv) help identify subtle steps. The counts alone cannot show whether a fitting reads clearly.

## Eight Haul Board machines

| Stop | Comparison sheet | Action to check in the clip |
|---|---|---|
| 10 | [Shutter lorry](kit/shutter.png) | [The shutter rises across a firing lane](kit/shutter.mp4) |
| 10 | [Ward breaker](kit/salvage.png) | [Two wire nets fold under fire](kit/salvage.mp4) |
| 12 | [Line boat](kit/lineboat.png) | [A bridle tows the drum cart](kit/lineboat.mp4) |
| 12 | [Ballast king](kit/ballast.png) | [Two loads leave the carrier](kit/ballast.mp4) |
| 14 | [Clearing train](kit/clearing.png) | [The chute throws snow onto the shoulder](kit/clearing.mp4) |
| 14 | [Cornice](kit/cornice.png) | [The fences fall one shell at a time](kit/cornice.mp4) |
| 16 | [Manifold truck](kit/manifold.png) | [Two hoses connect to the main](kit/manifold.mp4) |
| 16 | [Head of line](kit/mainhead.png) | [The pump train comes apart at its couplings](kit/mainhead.mp4) |

## Existing campaign · 1.7.3

[Playable baseline](../1.7.3/README.md) · [Crew cards](../1.7.2/Roster.md) · [Firing cycles](../1.7.2/Reels.md) · [Clearance audit](../1.7.2/Crews-audit.md) · [Balance](../1.7.2/Shifts.md) · [Alternate builds](../1.7.2/Orders.md) · [Frame measurements](../1.7.2/Frames.md)

## What the Mac package contains

The eight playable stops use the same game code and art as 1.7.3. The extra models and animations run in a separate study scene. The [eight plans](../../next/plans/) pair with the step comparisons above. Each comparison pairs the current shipping reference with a new prototype under shared regional light. Use the [1.7.3 recordings](../1.7.3/README.md) for the revised shooter, materials and carriage. The [Mac build](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.8.0/Dustline-1.8.0-macOS.zip) leaves existing profiles and unlocks alone.

* [Campaign checks](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50112516324) completed successfully across 33 job entries, including the skipped optional replay. All 48 campaign and challenge records, 33 alternative orders and 48 training and omission receipts matched 1.7.2.
* [Single-crew controls](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50112516267) reproduced the same 312 [results](../1.7.2/Spam.md), including crew spending and survivor counts.
* [Universal archive](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50112516292) built from `a53a24e6`. The app is locally signed. Apple notarisation remains open.
* The [eight live play films and captures](../1.7.3/README.md#hear-the-shifts) remain the controls. No live stop, loadout or firing rule changed here.

The [kit check](../../../tools/check_return_kit.py) checks 27 price and refund records, 24 visible stage changes, eight layout drawings and 11 model and film pairs. This confirms the review files are complete. It cannot establish route clearance, actual combat balance or frame rate on a physical Mac. Those checks belong to the next stage.
