# One depot, two duties

**Stop raiders reaching the depot. Each one gets away with part of the supply. Lose the last unit and you lose the shift.**

The four original roads still defend water. After winning the water duty at Low Tide Works, flip the plate below stop 04 to protect diesel for its tide pumps. The berth uses a stencilled drum, amber sight glass and second delivery pipe. The Standpipe and Spillway use diesel to run the pumps. They still move water. No new map, crew, or enemy is required to learn the return duty.

![Switch on the route](fuel-berth.png)

## Before the wave

The top strip lists the number of vehicles above the amount **one** will steal. The preview uses the same stencil as the depot. On the [Pass](water-dispatch.png) each Runner takes one water. At the [fuel berth](fuel-dispatch.png) a Tender takes two drums of diesel. The display check samples every preview stamp in both first waves at native resolution.

## One arrival at each gate

| Approach | Draw |
|---|---|
| [![Runner approaching](water-approach.png)](water-approach.png) | [![One water drawn](water-draw.png)](water-draw.png) |
| [![Buggy approaching](fuel-approach.png)](fuel-approach.png) | [![Two fuel drawn](fuel-draw.png)](fuel-draw.png) |

These are 1920 × 1080 Medium frames at 35°, captured with [the receipt replay](../../test/receipts.gd). It stages a previous Works victory in a temporary profile to open the return duty. Both first waves run with ordinary starting resources and the preinstalled watch. A Runner takes one water at the Pass. A Buggy takes two fuel at the Works. Compare the top-left gauge, moving float, alarm, gate debit and receipt. Spending a unit on a pump moves the float without sounding the raid alarm.

## Receiving stands

High, Play 165%. Each stand shares the existing tank at the end of its road. The bottom draw, support frame and access vary by yard.

[Pass](Pass.png) · [Cut](Cut.png) · [Salt](Salt.png) · [Works on water](WorksWater.png) · [Works on fuel](WorksFuel.png)

## Persistence and balance

Profile version 9 reads older checkpoints as water. New checkpoints store the quantity under the duty’s unit and reject a mismatched label, both quantities together or a locked duty. Continue, Retry, the route plate, the guide and the report follow that choice. Best fuel and stars are separate by mode. A return clear cannot trigger the ending again or pay additional workshop stars.

[Lock replay](../../test/berth_replay.gd) checked all ten wave records, pickup counts, receipts and end summaries. With default fittings the two duties matched exactly.

| Mode | Water duty · remaining / scrap | Fuel duty · remaining / scrap |
|---|---:|---:|
| Relief | 12 / 9 | 12 / 9 |
| Standard | 10 / 52 | 10 / 52 |
| Drought | Loss, wave 10 · 0 / 40 | Loss, wave 10 · 0 / 40 |

The return tests carrying the same rule into a different industry. The convoy and its route are shared. Dedicated coastal vehicle artwork awaits fleet approval. Oil and medicine have counter designs only. Neither has a playable duty yet.
