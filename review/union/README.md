# Union crews on the Pass

Choose a crew name to open its three-column sheet. Each row pairs the original 35° Blender reference with the live Godot model seen at the same angle and scale. The right column and the contact sheet below use the same **340 × 236 native pixels** from Deadwater Pass, High, 1920 × 1080, Play 165%. Open any frame for the source pixels.

The camera is fixed on the service crossing. The test signs out one crew at a time, buys three posts and upgrades two of them through the real purchase path. Budget and aim are set for comparison. The interface is hidden. These are quiet placement views. Active traffic and further shadowing during movement are outside this comparison.

| Crew | Issue | III A | III B |
|---|---|---|---|
| [Ratchet](Crew01.png) | [![Ratchet, issue](play/01-0.png)](play/01-0.png) | [![Ratchet, first branch](play/01-1.png)](play/01-1.png) | [![Ratchet, second branch](play/01-2.png)](play/01-2.png) |
| [Pitch pot](Crew02.png) | [![Pitch pot, issue](play/02-0.png)](play/02-0.png) | [![Pitch pot, first branch](play/02-1.png)](play/02-1.png) | [![Pitch pot, second branch](play/02-2.png)](play/02-2.png) |
| [Stovepipe](Crew03.png) | [![Stovepipe, issue](play/03-0.png)](play/03-0.png) | [![Stovepipe, first branch](play/03-1.png)](play/03-1.png) | [![Stovepipe, second branch](play/03-2.png)](play/03-2.png) |
| [Long sight](Crew04.png) | [![Long sight, issue](play/04-0.png)](play/04-0.png) | [![Long sight, first branch](play/04-1.png)](play/04-1.png) | [![Long sight, second branch](play/04-2.png)](play/04-2.png) |
| [Bottle rack](Crew05.png) | [![Bottle rack, issue](play/05-0.png)](play/05-0.png) | [![Bottle rack, first branch](play/05-1.png)](play/05-1.png) | [![Bottle rack, second branch](play/05-2.png)](play/05-2.png) |
| [Cloudburst](Crew06.png) | [![Cloudburst, issue](play/06-0.png)](play/06-0.png) | [![Cloudburst, first branch](play/06-1.png)](play/06-1.png) | [![Cloudburst, second branch](play/06-2.png)](play/06-2.png) |
| [Road comb](Crew07.png) | [![Road comb, issue](play/07-0.png)](play/07-0.png) | [![Road comb, first branch](play/07-1.png)](play/07-1.png) | [![Road comb, second branch](play/07-2.png)](play/07-2.png) |
| [Tow hook](Crew08.png) | [![Tow hook, issue](play/08-0.png)](play/08-0.png) | [![Tow hook, first branch](play/08-1.png)](play/08-1.png) | [![Tow hook, second branch](play/08-2.png)](play/08-2.png) |
| [Standpipe](Crew09.png) | [![Standpipe, issue](play/09-0.png)](play/09-0.png) | [![Standpipe, first branch](play/09-1.png)](play/09-1.png) | [![Standpipe, second branch](play/09-2.png)](play/09-2.png) |
| [Night watch](Crew10.png) | [![Night watch, issue](play/10-0.png)](play/10-0.png) | [![Night watch, first branch](play/10-1.png)](play/10-1.png) | [![Night watch, second branch](play/10-2.png)](play/10-2.png) |

## What changed

The old fill lifted almost every vertical face, including places below the decking that the sky bake identified as sheltered. The new finish gives the baked visibility more influence, returns less light into joints, and keeps the top of each timber board warmer than the bare steel. Worn red paint and blue-green enamel now reflect different amounts of sky. A lower deck casts a little more contact shade around its feet. Rotating parts still use their own local texture coordinates.

[Earlier 35° comparison](../studio/Fidelity.md) · [New measurements](Fidelity.md)

Across the 30 close pairs, median absolute channel error moved from 24.5 to 21.7 on the 0–255 scale. Engine brightness went from 72.5 to 59.4, against 62.2 in the reference. Body pixels below 20 rose from 3.7% to 9.5%, against 11.5% in the reference.

The reference has softer shadows and a different sun bearing. The engine still has harder shadow edges. At Play scale the broad materials, side faces and open spaces between fittings carry more information than bolts or lettering. These figures measure the **close** pair only and do not imply identical appearance in play. No frame uses sharpening or image resizing.

## Repeat the comparison

Use the [35° capture commands](../../test/crew_fidelity.py) to produce the raw reference and engine files in the same temporary directory. Then run `python3 test/crew_fidelity.py /tmp/35 review/union --publish --sites` from the repository root. The script verifies each of the 30 embedded Play rectangles and each separate PNG against its native source bytes.
