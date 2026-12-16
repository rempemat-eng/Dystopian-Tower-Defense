# Dustline · Ledger copy

Write for someone looking between the road and the desk. Name the action, its cost and its consequence. A new player should understand a loss before seeing the field guide.

| Surface | House rule | Example |
| --- | --- | --- |
| Place names | Use the dispatch book spelling, even in a sentence. Capitals are a treatment on signs. | Deadwater Pass, Limekiln Cut, Ropewalk, Rag mill, Salt Exchange, Low Tide Works, Dry Dock 12, The thaw line |
| Dispatch, guide and lessons | Sentence case. Put the verb first. End a full sentence with a full stop. Keep fragments, controls and receipts unpunctuated. | Stop raiders at the depot. |
| Crews and vehicles | Use the roster name. Abbreviate only on the narrow manifest and repeat the full name on inspection. | Stand scale, Ice runner, Floating workshop |
| Stock | Water, diesel or heating oil in prose. WATER, DIESEL and OIL on instruments. Scrap pays crews. Losing the last unit of stock ends the shift. | −2 DIESEL · 08 LEFT |
| Counts and measures | Two digits for numbered sites and wave positions. Leave a space before s, ms and m. Keep % and ° attached. Use × for speed or counts. Keep the precision needed to describe the rule. | 03 / 10, 5 s, 20 ms, 3.75 m, 35°, 2× |
| Inputs | Show the key actually bound on this desk. Put the key before the action. Disabled actions explain what unlocks them. | F8 · Fade HUD |
| Drawing | Barlow Condensed for field notes. Use the heavy face for headings and the book face for instructions. Align comparable figures in fixed columns. Reserve a measured slot for the longest value. | BANK 2 · PUMP 10 s |

## Field notes

A physical plate identifies the plant up close. It never carries a price, countdown, hit area or moving receipt. Attach decisions to a projected point with a fine leader, a square steel frame and a short colour bar. Use chalk for names, blue-green for available ground, amber for approaching change and red lead for loss or refusal. Pair colour with words, numbers or a cross. Stock colours identify the contents of a store, not its condition.

Check all three UI scales and the longest local names. Include a disabled action, a warning, a two-digit timer, an empty store and a continued shift. Check button bounds, clipped glyphs and overlap before compressing type. Shorten the copy first. Use `test/ledger_proof.gd` for the campaign, `test/tide_signs_test.gd` for bank timings and `test/frontier/copy_test.gd` plus `test/frontier/line/route_test.gd` for the Regional Line.

## Depot and controls

Use **depot** for the destination on all eight stops. Name the contents in the same sentence when teaching the goal. The HUD counts water, diesel or heating oil. A reservoir is a landscape feature. A berth is a place at the quay. Neither replaces the depot in instructions or receipts.

Use **Auto scrap** for collection after three clear seconds. With loose scrap between waves, V takes it immediately and leaves the setting alone. Keep the scrap nut beside every price. Use red for a shortfall and state the missing amount on refusal. Q and E are the two refit paths. Legacy U and I remain aliases.
