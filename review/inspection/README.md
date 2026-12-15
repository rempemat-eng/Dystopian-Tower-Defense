# Dustline · Fleet, crews and road inspection

[Latest overlap audit and 18 images](overlap/) · [Surface comparisons](finish/) · [Pump repairs](crossing/) · [Hidden faces](FixedCaps.md)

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

[Deadwater Pass](../roll/maps/deadwater/Fit.png) has clearer grass around four crew sites. On [Limekiln Cut](../roll/maps/limekiln/Fit.png) the west main now clears a suggested foundation. [Salt Exchange](../roll/maps/salt/Fit.png) passed the initial crossing and footing checks. The [later machinery sweep](overlap/Salt.md) found and repaired additional conflicts. At [Low Tide Works](roads/) all six pump walks have access to the quay. The Fit views are location references from the previous fleet pass. Use the paired pump landing frames for the changes.

The four source-only stops stay outside campaign saves and the Mac export. The [yard report](works/) covers Ropewalk's displaced carts, the Rag mill blinds, the raised ferry on Dry Dock 12 and stock loss on The thaw line. The optional Dry Road roster still requires its switch in Settings.

## How the roads played

[All 120 orders](Balance.md) · [1,098 waves with water and scrap](Balance.csv)

For each campaign stop, the same six active and four passive orders ran on all three difficulties. These are scripted strategies with stock fittings. They can time a purchase or release the Spillway more precisely than a newcomer.

| Difficulty | Active wins | Passive wins |
|---|---:|---:|
| Relief | 24 / 24 | 7 / 16 |
| Standard | 24 / 24 | 0 / 16 |
| Drought | 14 / 24 | 0 / 16 |

Wrecks paid 35–39% of the available scrap across Standard winners at each stop. The orders finished with about 49–57 spare scrap at the median. On Drought at the Works, Beacon survived with seven water, Cable and Sluice with two each. Half the active orders lost on that road. On the Pass, the Tow order let two vehicles through in wave nine and three in the finale.

**One difficulty question for a first-time player** is the Cut. Standard winners there kept seven water at the median, compared with 10.5 at Salt and 13 at the Works. The six scripted strategies differ between maps, and the later orders already know where to put the crews. This is worth testing with unfamiliar players before adjusting the waves. No wave, price or local equipment tuning was applied to improve the results.

## Limits

The crew sheet uses live models on legal plots with a staged budget and facing. At Play zoom the second-level fittings on Standpipe and Tow hook still take a closer look. Dense objects can hide a built crew from a low angle. The survey deliberately keeps the preview visible. A sampled clearance sweep cannot exclude every overlap between samples or every placement between suggested sites.

Captures use the Linux Compatibility renderer and software OpenGL. The universal macOS archive passed both architecture checks and its exported game pack ran for 90 headless frames on Linux. Native frame pacing, Retina scaling, trackpad gestures and first launch still need a Mac. The build is ad hoc signed and unnotarized.

## Test record

[Checks by script](Checks.csv) records the gameplay inspection at [183b54a](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/183b54a). It lists 50,799 reported checks with zero failures across the core, strategy replays, proving shifts and 12 matrices. These counts include repeated cases at different camera settings. The Ropewalk coupling sweep and 12 Back shift orders passed separately, without a numerical assertion count. The four proving shift archives each passed their ten-frame integrity checks.

The run used Godot 4.7.2 Standard on Linux. We ran the suites in batches, rerunning affected groups after repairs. For slow replays, the official release template ran the test scripts as the temporary project’s main loop. The editor ran the UI, hostile input and startup checks. The debug runs also caught three effects fixtures missing the crew selection field. The fixtures now use the same selection state as the game.

To repeat the main checks from the project root, run `INLAND=1 bash test/check.sh` and `bash test/matrix.sh`. Optional long Overtime and Crew van replay sweeps are outside this run.
