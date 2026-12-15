# Screen and scenery

The camera, Standard tilt, High preset and 1920 × 1080 viewport are fixed for each pair. The old build is `b5d128a`. The two F8 frames are actual live states with no screen edits. Wave one still has physical lane and hazard paint.

| Inspect | Old | New | Fade HUD |
| --- | --- | --- | --- |
| Works, between waves | [Idle chips](before/Works.png) | [Clear banks](after/Works.png) | [Fit](after/Clear3.png) |
| Works, C during a wave | [Pump](before/Pump.png) | [Named banks and timing](after/Pump.png) | Orders keep the bars open |
| Works, C before launch | [Early press](before/Banks.png) | [Early press](after/Banks.png) | A refusal wakes the desk |
| Salt, between waves | [Idle pads](before/Salt.png) | [Empty site](after/Salt.png) | [Fit](after/Clear2.png) |
| Salt, crew held | [Ground numbers](before/Footings.png) | [Clickable numbers and matching prompt](after/Footings.png) | A purchase keeps its price in view |
| Title and settings | [Menu](before/Title.png) · [Settings](before/Settings.png) | [Benchmark](after/Title.png) · [Fade HUD](after/Settings.png) | Menus stay open |

The field notes share one canvas frame, short colour bar and pointer. Empty numbered footings are selectable by clicking the physical footing or the number. A dry bank gets no idle number. Pump selection reveals three named actions. Tide seconds use the same upward rounding in the header, bank and cursor hint.

F8 toggles the setting. With the pointer in the playfield, an idle desk waits 1.4 seconds and fades over 240 ms. A key, either bar edge, a decision or a stock loss restores it. A live call for off-screen danger stays visible. The campaign stores the option with the profile. The separate Regional Line shares it between dispatches in the current session.

To reproduce, run `godot -s test/refine_proof.gd -- /tmp/desk all title fade` and then `godot -s test/refine_proof.gd -- /tmp/desk 3 pump` on a native graphical display.
