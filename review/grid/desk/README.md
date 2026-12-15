# The inland Ledger

[Previous mill HUD](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/0931985/review/logic/mill/NW-HUD.png) · [Current wave ten](../../logic/mill/NW-HUD.png) · [First purchase](Duty.png) · [Refit](Watch.png) · [Guide](Help.png) · [Pause](Pause.png)

![Rag mill with a Shift bell selected](Watch.png)

Both yards now inherit the campaign Ledger. The top rail shows the number of each vehicle, its individual draw before departure and the actual remaining traffic in a wave. Hover for names and amounts. Click the scrap nut for income sources. The bottom rail uses the campaign roster, unaffordable cost mark, valve and remaining count. The local crews and machines have their own stencil silhouettes. The refit, local orders, hold and result screens retain the standalone controls.

**F** operates the local equipment, **W** opens the Spillway and **T** cycles Standard, Overhead and Low. The rigs use the campaign surveyor and its 35°, 48° and 29° presets. Both desks check the actual camera pitch, stage scale, ground picking and the projection of a point 1.15 m above a build site at Fit, Play and maximum zoom. The original Standard setting already used 35°. Raising the clerestories and exposing the service doors changed how the mill reads from that angle.

These inspection images come from the first trading period. Repeat with `godot --windowed --resolution 1920x1080 -s test/frontier/mill/ledger_frames.gd -- /tmp/ledger`. Use the separate grid sets for the scheduled convoys.
