# Dustline · Fleet, crews and road inspection

[Convoy](fleet/) · [All 50 crew builds](crews/) · [Campaign maps](roads/) · [Trial yards and local crews](works/)

## What changes in play

Hold the pointer over a vehicle for a moment. The strip above the dock shows remaining health and the cost of letting that vehicle through. The amount follows the live load. It changes when Last Draw drops a trailer, includes stolen scrap on a tow and flags a raid that would empty the depot. Build instructions, raid warnings and transaction receipts have priority.

[![First Bowser on the Pass taking three water if it gets through](Bowser.png)](Bowser.png)

[Reproduce this frame](../../test/inspect_cab.gd) in Godot 4.7.2. The script starts a fresh Pass shift, hires one Stovepipe at the crossing, plays the first wave and tracks the first Bowser on wave two. The screenshot is a native 1920 × 1080 Medium frame at 165% zoom, Standard tilt. The truck has taken 36 damage. It still carries three water if it breaks through.

| On the road | What to try |
|---|---|
| [Glider altitude](fleet/) | Follow a flight over the junction. The pilot, hit and gauge now follow one flight path. A dock covering the asphalt below no longer hides a visible aircraft’s health. |
| [Wreck pickup](../../test/camera_test.gd) | At maximum zoom, click either end of the overturned Bowser, including on an incline. A price mark takes priority over an overlapping tank. |
| [Crew changes](crews/) | Refit Ratchet twice during a jam. It keeps firing. Pitch pot clears a spent fire transfer when the burn ends. The cards quote exact reach and the survey tells you when a strip is still deploying. |
| [Trial controls](works/) | Pick a Tow hook and press **R** to switch reeling. In the trial yards use **Delete** or **Backspace** to sell. All six local crews preview before purchase. |
| [Automatic graphics](../../src/quality.gd) | Repeated one-second stalls now count towards stepping down. A single stall or a long suspension leaves the preset alone. Turning automatic adjustment off keeps the selected preset. |

## Where to look

[Deadwater Pass](../roll/maps/deadwater/Fit.png) has clearer grass around four crew sites. On [Limekiln Cut](../roll/maps/limekiln/Fit.png) the west main now clears a suggested foundation. [Salt Exchange](../roll/maps/salt/Fit.png) passed the crossing and footing checks without a scenery change. At [Low Tide Works](roads/) all six pump walks have access to the quay. The Fit views are location references from the previous fleet pass. Use the paired pump landing frames for the changes.

The four source-only stops stay outside campaign saves and the Mac export. The [yard report](works/) covers Ropewalk's displaced carts, the Rag mill blinds, the raised ferry on Dry Dock 12 and stock loss on The thaw line. The optional Dry Road roster still requires its switch in Settings.

## Limits

The crew sheet uses live models on legal plots with a staged budget and facing. At Play zoom the second-level fittings on Standpipe and Tow hook still take a closer look. Dense objects can hide a built crew from a low angle. The survey deliberately keeps the preview visible. A sampled clearance sweep cannot exclude every overlap between samples or every placement between suggested sites.

Captures use the Linux Compatibility renderer and software OpenGL. The universal macOS archive passed both architecture checks and its exported game pack ran for 90 headless frames on Linux. Native frame pacing, Retina scaling, trackpad gestures and first launch still need a Mac. The build is ad hoc signed and unnotarized.
