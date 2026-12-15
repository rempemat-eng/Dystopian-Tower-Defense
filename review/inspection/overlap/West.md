# Ropewalk and Rag mill · clearance review

I checked the existing [Ropewalk](../../logic/canal/) and [Rag mill](../../logic/mill/) Fit and quadrant views against the geometry assembled by Godot. Those reference frames predate the repairs in `4ca9299`. Both yards remain behind the trial gate.

## Ropewalk

| Area | Finding and change |
|---|---|
| West capstan | The rotating cheeks and spokes cut into the pedestal and its inlet. Raised the drum onto a bearing and lowered the elbow into the fixed section. |
| Cart recovery | The cart travelled to the far side of the capstan, through the drum. It now swings in from the road to a striped landing on the approach side. The landing is reserved against crew placement. |
| Transfer table | The inside wheel lips overlapped the carriage beams by 15 mm. Narrowed the beams, retaining their contact with the journals. Checked both sets of rails, ties, bogies, end stops, return chain and lock leaves. |
| Glider portals | Steps from both ladders stopped short of the decks. Added bearing rails and completed the walkways. The existing portal test measures 0.363 m above the dredger boom. |
| West pans | Turned the crossarms to separate the two wire runs around the bend and carried the service drops to their matching terminals. Replaced a supply support inside the pump cabinet with a short wall fitting. The pan approach now stops on its own landing. |
| Work yards | Kept grass and stones out of the service runs, machinery, fence and control footprints. Stopped the tracks before the reel bed, stacked crates and pump sheds. Added bearing pads below the raised east shed and crates. Checked the winding drum against the tower bracing and the west reels against their supports. |
| Cistern | A supply saddle started inside the vessel. Terminated the inlet at the wall and seated its saddle on the plinth. Added stand-offs behind the WATER board. Checked the level indicator, hatch and spacing to the recovery portal. |

## Rag mill

| Area | Finding and change |
|---|---|
| Pulper | The wash handwheel grazed the shell. Rotated the take-off clear of the tank and ladder while keeping the door approach open. Moved tyre marks off the east wall. |
| Both shops | Lower louvres disappeared into the sawtooth roofs. Raised the vent faces on deeper curbs. Checked flues, hood lights, door openings and aprons. |
| Service shed | Moved the west shed and its placement footprint 0.33 m north so its front steps clear the sorting road. |
| Drying frames | The collected hems ran into the rollers. Brought the cloth out to the tangent, cleared the end caps, moved the latches ahead of the roll and raised all three drive signs clear of the mechanism. |
| Paper stock | The bands overlapped and some rolls hovered above the pallets. Re-spaced the stacks, offset the upper bands and raised the chocks above the deck. |
| Receiving bay and ponds | The old spout left just 0.05 m above the unscaled Felt press. Raised it 0.216 m. Ended feeds at vessel walls so supports stay outside. Checked gate footings, the level gauge, pond crossings, rail and submerged return. |

## Verification and limits

- `test/frontier/canal/yard_clearance_test.gd` passed 226 checks. The nearest fixed vertices within the tested vehicle height bands were 1.201 m from the Ropewalk route at the unloading kerb and 1.291 m from the Rag mill route at the receiving footing. These distances are from the lane centre, before subtracting vehicle width.
- The capstan test checks the rotating envelope, both cart shoulders at 0.1 m intervals and 51 points per pull. The closest sampled cart centre came 1.803 m from the cutting post. The drying test follows all three hems through a change of position in 19 frames.
- Ropewalk's gauge and 112 pilot checks passed, as did 328 Rag mill checks. Standard order 1A0 cleared both stops with 8 water at Ropewalk and 13 at Rag mill. Neither road layout nor dispatch data changed.
- This is a geometry and scripted-play inspection. The road scan tests vertices of the fixed batches and permits flush surfaces and overhead crossings. It cannot certify every triangle interior, every legal crew combination, every transient cable pose or every apparent overlap from a particular camera angle.
