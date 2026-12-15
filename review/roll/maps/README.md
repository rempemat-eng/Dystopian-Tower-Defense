# Four shifts along Main 06

[Deadwater Pass](deadwater/) · [Limekiln Cut](limekiln/) · [Salt Exchange](salt/) · [Low Tide Works](coast/) · [Orders and wave records](../play/)

The same road, crew and convoy orders reproduce the four grid frames. The shift reports pair each original with the new map, show the first planning view at Play and Fit, then compare the first actual breach with an empty defence. The gate lamp, falling gauge marks and HUD receipt agree on the resource lost. Follow the arrows during planning. They fade once the fighting starts.

| Stop | Where the pressure comes from | Arrival with no defence | Standard clear | Drought clear |
|---|---|---|---|---|
| [Deadwater Pass](deadwater/) | Two visits to one crossing, one short flight over it | 41.3 s, −1 water | Tow 12 / 19 | Air 7 / 69 |
| [Limekiln Cut](limekiln/) | Two dusty approaches feeding the scale | 43.5 s, −2 water | Lift 7 / 75 | Pier 6 / 51 |
| [Salt Exchange](salt/) | Freight closures and scarce return pads | 63.5 s, −1 water | Fuse 12 / 89 | Cargo 8 / 47 |
| [Low Tide Works](coast/) | Tenders slipping a queue under the high road | 42.1 s, −2 water | Lock 10 / 52 | Cable 2 / 61 |

Each clear shows **water / scrap left**, selected to illustrate contrasting orders. These are deterministic scripted runs through the game. They cannot establish whether the first two minutes teach a new player enough. The live late waves use the same stop, plan, wave and tick as the preserved inspection set, including Points at Salt. Their simulation hashes matched all four reference frames.

## Full-size plates

| Pass | Cut |
|---|---|
| [![Dust ceiling](deadwater/Wave.png)](deadwater/Wave.png) | [![Night freight](limekiln/Wave.png)](limekiln/Wave.png) |
| Exchange | Works |
| [![Empty return](salt/Wave.png)](salt/Wave.png) | [![No moorings](coast/Wave.png)](coast/Wave.png) |

Each link opens a 1920 × 1080 PNG. Grid cells are 120 px square. Files here keep the original review coordinates available in [logic](../../logic/). The [Salt survey](../../grid/salt/) includes the HUD-free Play closeups of all three level crossings and both gate relocations.

## Repeat

Use an imported Godot project. Each shot comes from the game's window with the regular camera. No scaling or added sharpening. The raid test steps an undefended wave at 0.1 s intervals and waits 0.18 s for the debit animation. The proof driver ticks the detached HUD alongside the game and fails if the number is stale.

```sh
godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/store_proof.gd -- /tmp/line --campaign
godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/store_proof.gd -- /tmp/line --raids
```

These plates document the initial fleet rollout. The last attachment, drum-paint and pilot changes came after the late-wave exposures. See the [vehicle inspection](../fleet/) for the updated fittings. No map coordinates or dispatch timings changed between captures.
