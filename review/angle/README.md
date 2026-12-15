# Main 06 · Sight lines

The rail and deck faces have more room at **35°**. Fit and Play use the same orthographic basis for painted marks, solid geometry and pointer input. Play remains at 165% and Fit remains at 100%. Horizontal world scale, road lengths, crew ranges and timing are unchanged.

The following live Medium frames use the opening orders and receipts from the [previous test ledger](../v1.3/rc/Balance.csv), with the wave advanced to the middle of the [previous profiler window](../v1.3/rc/Frames.csv). The earlier review images are useful framing references. These are separate captures, so the individual vehicle positions can differ.

## Deadwater Pass · Breaker yard

[Earlier camera](../v1.3/rc/PassPlay.png)

![Pass at the crossing](PassPlay.png)

[See the full Pass at Fit](PassFit.png)

## Limekiln Cut

[Earlier camera](../v1.3/rc/CutPlay.png) · [Full quarry at Fit](CutFit.png)

![The two grades and weighbridge](CutPlay.png)

## Low Tide Works

[Earlier camera](../v1.3/rc/WorksPlay.png) · [Full coast at Fit](WorksFit.png)

![Bank 2 from the upstream approach](WorksPlay.png)

## Crew proof

Each row uses the offline study on the left, the live 300% camera at 3840 × 2160 in the middle and the 165% Play camera at 1920 × 1080 on the right. The game calls the normal purchase and upgrade paths on three sites. The budget, orientation and sites are staged. Open a plate at its original size to see the native pixels. The study captions are preserved for comparison. See the field guide for updated rules.

[Original Pitch pot](../v1.3/rc/Crew02.png)

![Pitch pot and both capstones](Crew02.png)

## Salt Exchange

[Earlier camera](../v1.3/rc/ExchangePlay.png) · [Full rail yard at Fit](ExchangeFit.png)

![No free track on the Exchange](ExchangePlay.png)

## All ten crews at the new pitch

Each plate includes the issue model and both first-choice branches at their final level.

| Crew | Prior study | Current comparison |
|---|---|---|
| Ratchet | [Before](../v1.3/rc/Crew01.png) | [After](Crew01.png) |
| Pitch pot | [Before](../v1.3/rc/Crew02.png) | [After](Crew02.png) |
| Stovepipe | [Before](../v1.3/rc/Crew03.png) | [After](Crew03.png) |
| Long sight | [Before](../v1.3/rc/Crew04.png) | [After](Crew04.png) |
| Bottle rack | [Before](../v1.3/rc/Crew05.png) | [After](Crew05.png) |
| Cloudburst | [Before](../v1.3/rc/Crew06.png) | [After](Crew06.png) |
| Road comb | [Before](../v1.3/rc/Crew07.png) | [After](Crew07.png) |
| Tow hook | [Before](../v1.3/rc/Crew08.png) | [After](Crew08.png) |
| Standpipe | [Before](../v1.3/rc/Crew09.png) | [After](Crew09.png) |
| Night watch | [Before](../v1.3/rc/Crew10.png) | [After](Crew10.png) |

All 60 game crops matched their native sources. The 30 reference images and all pixels outside the replacement crops matched the earlier plates exactly. Unchanged captions retain the wording of the visual study.

**Where the change shows.** For each close frame we measured the middle 220 × 220 pixels and took the difference between the 90th and 10th percentile of 8-bit luma (.2126 R + .7152 G + .0722 B). The median span across 30 samples rose from 59 to 96. The median dark end fell from 64 to 32 while the light end went from 125 to 121. All thirty spans increased. The same check on a central 60 × 60 patch at Play rose from 58 to 92. Perspective and the mix of road, deck and bodywork in those patches changed. These numbers describe the frames, not perceived quality.

**Limits.** The concept column still has a wider tonal range, with a median span of 140 over its central 360 × 360. Soft offline shadows and hand-staged highlights have no exact real-time equivalent here. Pitch pot’s tank cap catches more red than I would like. The low Long sight refit is easiest to distinguish by its fittings when zoomed in. The 35° view gives back the sides of the machinery, at the cost of less space between roads in the depth direction.

## Ledger and crew controls

[Settings after transfer, before](fixes/SettingsBefore.png) · [After, with retained plates](fixes/SettingsAfter.png)

The workshop, register and Settings shared a bounded mesh cache. Filling it could release a plate while the canvas still referenced it. The canvas now holds its own references through the frame. The focused rendered sequence passed 170 checks, including deliberate cache turnover. A separate headless review measured 3,400 labels on 25 screens at 90%, 100% and 115% and passed 953 checks. The contact sheet below is reduced for comparison. The Settings links above are original pixels.

![Ledger layout at the three scales](Ledger.png)

The Crew van strip opens Pause like the P key. It used to accept clicks through the strip onto the road. A failed checkpoint write also used to leave the pending Continue and Overtime record in memory. A later Settings write could commit them. Both now revert together on failure.

### Timing

A purchase now settles the counter immediately, including halfway through an incoming credit. Income still ticks up. A lost unit of water leaves a short half-height impression on the empty part of the gauge. Deliberate water expenditure leaves no such mark. Build, upgrade, sale, salvage, theft, crush, drop and leak messages have 750 ms of presentation time at either speed. Combat traces remain tied to simulation time. Upgrade and repair no longer play a button click over the dedicated mechanical cue.

## Snags at the lower camera

Both sides of each comparison use the revised pitch. The first set exposed problems invisible or less obvious at the steeper angle.

| Site | First capture | Correction | Look here |
|---|---|---|---|
| Pass | [Fit](PassFit.png) | [Fit](fixes/PassFit.png) | The cliff on the bottom edge now folds back to the ground. Covers show where the main passes under the wash. |
| Cut | [Fit](CutFit.png) | [Fit](fixes/CutFit.png) | Close the foreground and carry two buried mains across the siding below the haul road. |
| Exchange | [Fit](ExchangeFit.png) | [Fit](fixes/ExchangeFit.png) | A road ended abruptly south of the tanks. All four approaches now have fill under them and reach their gates or the edge. |
| Works | [Play](WorksPlay.png) | [Play](fixes/WorksPlay.png) | The rear roof of P04 used to hide arriving traffic. Lowering it and separating the Glider cue from the bank flag puts both decisions back in view. |

[Works after, Fit](fixes/WorksFit.png) · [Pass after, Play](fixes/PassPlay.png) · [Cut after, Play](fixes/CutPlay.png) · [Exchange after, Play](fixes/ExchangePlay.png)

The matched frames show the first geometry corrections. Later refinements to the scree texture coordinates and submerged coast footings followed the captures. These images also predate the separate road-marking review.

[Original fleet, all vehicle classes and four final machines](Fleet.png). The final pair shows a wreck settling onto the road and under tow. The original shadow ignored the change of heading as the line tightened. It now follows the frame. This reference records the existing bodywork before the Haul Board donor study.
