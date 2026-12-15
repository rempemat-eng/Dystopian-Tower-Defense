# Eight depots · One instrument

A pump fitter can now reach the whole case from the apron. The [castings](../../../src/sight_glass.gd) are shared by the four existing maps and the four proving grounds. The gauge carries local stock, with a physical float inside two guide shoes. Its position tracks the same reserve used by the dispatch desk.

| Hardware | Physical measure in the game |
|---|---|
| Glass | 0.15 m wide × 0.85 m travel |
| Instrument case | 0.35 m wide × 1.13 m tall |
| Enamel issue plate on the campaign instrument | 0.176 m × 0.093 m, 61 mm figures |
| Lamp | A 0.136 m lens under five cage bars |

The early four have their own shallow footings. The bottom tap runs behind each pedestal to the original valve, pile coupling, pipe or shore manifold. There is a small 06 on the case. The large stock board and the fuel can overlay came off. The lettered readout and clickable controls belong to the Ledger. The two fuel lines and amber glass still distinguish a fuel shift at the Works.

## Three-quarter inspection

All eight images are direct 1920 × 1080 frames at Standard tilt, 300% zoom and High detail. The controls are hidden for a clear view of the actual mechanism. The original four are shown here because each had a different supply branch to adapt. See the linked inspection grids for the [lock](../../logic/canal/), [mill](../../logic/mill/), [diesel quay](../../logic/dock/) and [boiler store](../../logic/thaw/).

| Location | Before | After |
|---|---|---|
| Deadwater Pass | [![Weigh lane](before/deadwater.png)](before/deadwater.png) | [![Paired taps at the scale](after/deadwater.png)](after/deadwater.png) |
| Limekiln Cut | [![Scale office](before/limekiln.png)](before/limekiln.png) | [![Under the old scale roof](after/limekiln.png)](after/limekiln.png) |
| Salt Exchange | [![Yard coupling](before/salt.png)](before/salt.png) | [![Pile shoe and coupling](after/salt.png)](after/salt.png) |
| Low Tide Works | [![Shore manifold](before/coast.png)](before/coast.png) | [![Physical sight glass at the quay](after/coast.png)](after/coast.png) |

The before frames use the last eight-stop review at `b5d128a`. The after frames use `c92dae3` with the new sight glass fitted. Other scenery can change in later grid captures. The lamp can be seen from a distance. The numbers and gauge divisions need a close view.

```sh
godot --headless -s test/receiving_test.gd
godot --headless -s test/frontier/feel/shift_test.gd
godot --windowed --resolution 1920x1080 -s test/stand_proof.gd -- /tmp/stands
```

The campaign receiving suite covers water and fuel, three tilts, four zooms, the lamp, measured travel, footings and projected receipt clearance. The regional suite checks the separate red lamp, moving float, debit, local sound and shift controls on all four proving grounds.
