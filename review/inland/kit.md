# The winter road and the diesel quay

Each photograph opens at native 1920 × 1080. The first Standard order on each stop shows the lead Runner in wave one, then the recovery team and the staffed posts in wave three. Both use Standard tilt, High detail, 300% camera and the interface hidden. The stock, hiring sites and vehicles all come from that shift.

| Dry Dock 12 · diesel | The thaw line · heating oil |
|---|---|
| [![Harbour Runner approaching the weigh station](kit/dock-Runner.png)](kit/dock-Runner.png) | [![Winter Runner passing the north pond](kit/thaw-Runner.png)](kit/thaw-Runner.png) |
| [![Picker and Bowser pass the check platform](kit/dock-Road.png)](kit/dock-Road.png) | [![Winter convoy on the cinder road](kit/thaw-Road.png)](kit/thaw-Road.png) |
| [![Berth piles at the outlet bend](kit/dock-Watch.png)](kit/dock-Watch.png) | [![Winter return stands at the east bend](kit/thaw-Watch.png)](kit/thaw-Watch.png) |

## Same jobs on different roads

| Job | Dry Dock 12 | The thaw line |
|---|---|---|
| Runner · slips a queue | An oilskin rider carries the dock docket in a sealed tube. A high breather keeps spray out of the starter. | The rider tucks behind a quilted apron with the oil flasks wrapped. Two chained tyres turn with the rims. |
| Bowser · crushes loose salvage | Three separate diesel drums share a metered pump. Look for the rubber fender below the cab. | One lagged tank feeds a warm return. Sight stakes mark the plough edge. The two rear axles carry four sets of chains. |
| Picker · hooks a loose wreck | Cork fenders and a spare sling ride low. White bands mark the safe winding width. | The recovery team works under canvas. A covered brake and four chain sets keep the truck hauling. |

The harbour crews bolt down onto paired piles. The inshore one carries a double horn for storm lashings. In the north, the pale little cylinder on each site is a local heater. Its insulated lines enter the buried return circuit. The check chain closes across the cleanout. Road comb carries its heater with the actual verge shed. The new Second call crews carry their own local fittings.

These are local issues in the gated build. They retain the original wheelbase, lane footprint, hook positions and gameplay. At the ordinary Play camera, look for the deck profiles, separate drums and covers. The chain links, seals and studs need a closer look. Low keeps the main forms and omits individual turns of rope, chain loops and pile studs.

## What the fit check caught

The side bin nicked the third pair of tyres, the winter saddle overlapped the inside chain, and a fully turned front wheel could touch its guard as the loaded truck pitched forward. We shortened the bin, moved the tank supports inboard and gave the suspension stops and steering lock. The truck still follows the same path. The tyre check now samples the centre, shoulders and chained sidewall during compression and steering in both directions. It also checks for drift while paused.

On Godot 4.7.2 for Linux, all 326 vehicle checks passed. All 1,536 installation checks passed through the three detail presets, upgrades, sales and restarts. The optional sweep also checked 72 installed Medium poses for contact above the footplates. It omits the shadow decal and the intentional joint at the sole. It samples real refits and does not certify every animation frame or Mac driver.

Run the checks and reproduce the six photographs from the project root with a graphical Godot session for the last four commands.

```sh
godot --headless -s test/frontier/regions/region_test.gd
godot --headless -s test/frontier/regions/berth_test.gd -- --sweep
godot -s test/frontier/regions/patrol.gd -- "$PWD/review/inland/kit" dock
godot -s test/frontier/regions/patrol.gd -- "$PWD/review/inland/kit" thaw
godot -s test/frontier/regions/patrol.gd -- "$PWD/review/inland/kit" dock --runner
godot -s test/frontier/regions/patrol.gd -- "$PWD/review/inland/kit" thaw --runner
```
