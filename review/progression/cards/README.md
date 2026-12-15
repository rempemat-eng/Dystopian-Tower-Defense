# Main 06 · Field cards

Before a wave, dispatch files one short note for each new crew and each vehicle on the incoming manifest. The clock waits while the notes are open. The order shows why the crew or vehicle is here, which matchup matters and one useful move on the road.

| First duty at the Pass | Field guide on the route map |
|---|---|
| [![Road comb](Crew.png)](Crew.png) | [![Gritter](Gritter.png)](Gritter.png) |
| [![Runner](Runner.png)](Runner.png) | [![Last Draw](LastDraw.png)](LastDraw.png) |

Use the arrows to read adjacent cards. Enter or Space advances through a new packet. Esc files the entire packet. Reopen the field guide from the line map and press Tab to switch between crews and vehicles. Type the start of an issued name to find it. Unknown names and locked jobs have no index entry.

The Pass frames use the actual opening manifest after marking the lesson complete in a temporary profile. The route examples use a full in-memory index of 19 crews and 30 vehicles. All four captures come directly from Godot at 1920 × 1080. No saves are loaded or changed.

- [Roster and copy checks](../../../test/frontier/line/card_copy_test.gd) read the dispatch books, crew registers and alternative orders.
- [Layout and input checks](../../../test/frontier/line/card_ui_test.gd) measure each line with its game font and walk every index position.
- [Reproduce the captures](../../../test/frontier/line/card_proof.gd) with `godot --windowed --resolution 1920x1080 -s test/frontier/line/card_proof.gd -- /tmp/cards`.
