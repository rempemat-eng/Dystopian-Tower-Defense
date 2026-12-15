# Dustline · Dispatch build

[Campaign replays](../frontier/balance/) · [Motion sequences](motion/) · [Dispatch and depot](gate/) · [Twelve seconds of sound](audio/Dispatch.wav) · [Play both inland trials](../frontier/) · [Regional fittings](../frontier/regions/)

The four-stop campaign keeps its roads and save format. The new desert stops run separately from source. Their records, local crews, dispatches and the snow and water vehicle models stay out of the Mac package until Matt has tested the build.

## The last two waves

| Stop and shift | Vehicles reaching the depot on waves nine and ten, before → now | Final water / scrap, before → now |
|---|---:|---:|
| Deadwater Pass · Standard Tow | 4 and 0 → 2 and 3 | 12 / 19 → 11 / 16 |
| Deadwater Pass · Standard Sun | 4 and 0 → 2 and 3 | 12 / 7 → 11 / 58 |
| Deadwater Pass · Drought Tow | 5 and 0 → 3 and 4 | 5 / 114 → 4 / 86 |
| Low Tide Works · Drought Beacon | 0 and 0 → 0 and 3 | 13 / 17 → 7 / 6 |
| Low Tide Works · Drought Cable | 3 and 5 → 3 and 5 | 2 / 61 → 2 / 62 |

At the Pass, the flights now trail five separate groups on nine. Three pairs follow the Toll collector on ten. Tow must choose when to spend its last Spillway. Withholding it lets the collector drain the tank. At the Works, two more Tenders follow the Gate tug in Drought. Its flood gives them room to pass. The same escort on Standard wiped out Lock, so the extra Tenders stay on Drought.

The Cut and Exchange kept their dispatches. The Kiln rake reaches 87% of the road against Standard Lift and blankets the merge. On Drought the Rail jack's run lets three Gliders past Cargo, which previously held the entire ninth wave. [All twenty matched orders](../frontier/balance/Finales.csv) kept their outcomes, fourteen wins and six defeats. Their baseline matched 195 earlier wave records.

**Where this still falls short.** On all twelve stop and difficulty combinations the final dispatch carries the most health and threatens the most water. Individual defences change that equation. Five of six Standard Pass orders can still survive without the final Spillway. Glass falls one wave earlier on Drought. A player prepared for flight can still find wave nine harder. The play comparisons cover Standard and Drought. Relief got the dispatch check only for the live four.

## What to watch and hear

| Moment | In the game |
|---|---|
| [Hit, rollover and loose plates](motion/Contact.png) | Load shifts over the struck axle. The hull rocks onto its cage. Pieces bounce and slide in road coordinates, even as the camera moves. |
| [Stroke](motion/Stroke.png) · [Return](motion/Return.png) · [Reel](motion/Reel.png) | Ten crew actions follow shot timing and recovery. The Road comb winds in along its working lead. |
| [Wave start and clear](gate/Whistle.png) | The gate opens to two descending bells. The receipt stamps the completed wave and its gross earnings. The bells answer in reverse. A new dispatch can start immediately. |
| [Last arrival](gate/LastLoad.png) · [Receipt](gate/Receipt.png) | The empty gauge and final debit stay on the road for 680 milliseconds. The profile settles immediately. The siren yields to the valve closing and pump winding down. |
| [Audio with timing notes](audio/) | The reel uses the game mixer. A boss warning can interrupt traffic noise. A wreck has a separate chain landing. |

The motion photographs use controlled firing drills and original pixels at inspection zoom. The grid photographs below use the actual final dispatches. Individual return strokes are harder to resolve at Fit.

## Inland grid review

| [Ropewalk · Lock dredger](../logic/canal/) | [Rag mill · Felt press](../logic/mill/) |
|---|---|
| [![Ropewalk at 30.05 seconds](../logic/canal/Fit-Clear.png)](../logic/canal/Fit-Clear.png) | [![Rag mill at 45.20 seconds](../logic/mill/Fit-Clear.png)](../logic/mill/Fit-Clear.png) |
| [30 shifts](../frontier/canal/Balance.md) · Active clears on Relief, Standard and Drought were 4/5, 4/5 and 2/5. Neither Drought win used Slack rope. | [18 shifts](../frontier/mill/Balance.md) · All three active orders cleared each difficulty. Drought finishes with 6, 1 or 3 water. One order fares worse under Relief's early salvage sweep. |

All 24 passive inland runs lost. In earlier mill tests the east bend alone could win with 17 water. Now a Covered dray stays concealed through a closed crossing. That unattended defence loses by wave five. At the canal, carts ride the actual table, a wreck on the transfer goes to an apron, and a click across the empty diagonal cannot open the Spillway. The two measured coupling gaps exceed 22 cm. [Grid conventions and reproduction](../logic/)

In the [Back shift](../frontier/return/) the Stop block catches Pinch cabs and the Rag picker strips Felt carriers. Nine of twelve orders won. Both stops have a clear on each difficulty. The canal pays too freely in these short Standard orders. The [regional models](../frontier/regions/) run on the Works road under common light. There is no winter map in this build. The Bowser's desert guards still overlap internally. The overlap was hidden in the 300% inspection.

## Verification and handoff

* The gameplay, balance, road orders, tide, HUD, alerts, dispatch, camera effects, motion, audio, profile and hostile-input checks used for the pass succeeded on Linux. These were targeted suites. The complete historical test runner was not repeated.
* The inland interface now has 236 checks. Tests caught a menu switch that cycled contracts instead of changing shifts. Keyboard and button entry, changing difficulty, trading, the fourth-wave result and restart now have coverage. A separate 212 checks cover the new fittings and cab rules. The local suites passed 112 checks for the canal, 289 for the mill and 218 for regional running gear.
* Accelerated time could finish an audio test while the mixer still had pending buffers. Playback and shutdown checks now use the mixer's real-time clock. All 456 audio checks passed at normal speed and with `--fixed-fps 60`.
* A clean source export imported and booted both trials. Use [these controls](../frontier/) to play. For the campaign and inland regression runner use `INLAND=1 bash test/check.sh`.
* The four-stop Mac package uses the live files at `6ed906b`. Later commits affect only trials, tests and review material. The universal app passed arm64 and x86_64 signature, bundle, license and Retina checks. The exported pack booted for 90 frames on Linux. It is ad hoc signed, lacks Apple notarization and has not run on Mac hardware here. [Mac checklist](../../README.md)

`Dustline-1.4-dispatch-macOS.zip` SHA-256
`1febe049f0fe5c34c304083e236c5693a3db215e1edbf9669d86fc95162ee13a`
