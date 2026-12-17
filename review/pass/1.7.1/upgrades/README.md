# Field upgrades at the 35° camera

Every picture comes from an in-engine model. The left view in each tile shares one close scale. The right shows the same kit at 165% Play on a 1920 × 1080 screen. The prices and statistics use an untrained crew. Select the crew name for its full sheet.

**U twice** buys II and III. **Q or E** buys the first fitting and locks the branch for this post. **U** buys the next and final fittings. A sale returns 65% of the installed value rounded down. The next post starts at Issue. Training stays on the crew between shifts.

[Side-by-side refit bar](../desk/) · [All 189 prices, totals, base figures and sale values](Prices.csv)

## How the kit changes

[Two issues of the three reported pairs at native Play](../Pairing.png) · [Model changes at both scales](Visibility.csv) · [Image check](../../../../tools/measure_fittings.py)

**Gun nest** gets pan magazines and another course of sandbags. Q2 carries belted rounds on the outside of the gallery. E2 closes the open flank with steel shutters. **Blade crew** keeps its worn green identity plate on a steel skid. Q2 covers the second disc and connects its coolant. E2 mounts the oiler over the bar. **Standpipe** starts with the pressure gauges, then gains a pump. Look for the return loop on Q2 and the basket strainer on E2.

Each row has one common start and two exclusive branches. A player sees six of the nine models on one post. Select the crew name for the close and Play images.

| Crew | Issue | II | III | Q1 | Q2 | Q3 | E1 | E2 | E3 |
|---|---|---|---|---|---|---|---|---|---|
| [Ratchet](repeater.png) | Belt gun | Belt reel | Gun shield | Feed drum | Twin feed | Double clutch | Side deck | Range bar | Split shift |
| [Gun nest](nest.png) | Three gunners | Pan drums | Bag wall | Fourth chair | Belt tray | Full gallery | Long shift | Armour shutters | Night relief |
| [Long sight](sight.png) | Scoped rifle | Spotting scope | Hide skirt | High stool | Wind vane | Still hand | Low rest | Flank shield | Through ticket |
| [Stovepipe](mortar.png) | Tube mortar | Shell crib | Blast baffles | Second pit | Loading crane | Aftershock | Listening set | Listening horns | Sounding line |
| [Cloudburst](flak.png) | Twin flak guns | Clip bins | Optical bar | Upper pair | Clip bridge | Second ceiling | Tracking dish | Altitude dial | Low pass |
| [Bottle rack](rack.png) | Bottle rails | Ready bottles | Launch apron | Upper bank | Feed rollers | Freight order | Call box | Blast screen | Last notice |
| [Pitch pot](pitch.png) | Oil burner | Reserve tank | Hose reel | Twin heads | Pressure coil | Backdraught | Shutoff | Foam manifold | Clean break |
| [Road comb](comb.png) | Spike strip | Spike cassettes | Chain return | Roll up | Verge rollers | Both verges | Gate chain | Axle clamp | Axle stop |
| [Tow hook](winch.png) | Tow drum | Snatch block | Haul brake | High line | Counterweight | Run back | Second drum | Quick hook | Right of way |
| [Standpipe](standpipe.png) | Water cannon | Gauge manifold | Charge pump | Accumulator | Second hose | Return main | Branch valve | Intake screen | Washdown |
| [Line gang](gang.png) | Cable hook | Rope cutter | Crank wheel | Slack rope | Rail brake | Last trolley | Twin sheave | Twin grabs | Empty return |
| [Gritter](grit.png) | Grit chute | Salt hopper | Bucket lift | Feed screw | Spreader | Split chute | Scrap runners | Firebox | Hot sand |
| [Blade crew](blade.png) | Quarry saw | Spare disc rack | Coolant tank | Twin kerf | Twin guard | Through cut | Long bar | Chain oiler | Back stroke |
| [Rag picker](sorter.png) | Stripping rolls | Dye reel | Cloth rollers | Comb roll | Bale press | Double feed | Tally beam | Cloth chute | Baling press |
| [Stand scale](decant.png) | Weigh beam | Measure can | Dip pipe | Fast drum | Twin vents | Twin yoke | Hide rack | Drain wheel | Cross feed |
| [Checkweigher](scale.png) | Weighing jaw | Test weights | Dial face | Tare | Brake pistons | Overweight | Duplicate | Chain fall | Goods received |
| [Mooring post](capstan.png) | Mooring winch | Hemp coil | Bollards | Snub line | Cross bollard | Twin bitts | Float salvage | Cable drum | Barrel sling |
| [Night watch](watch.png) | Searchlight | Battery bank | Ladder lamp | Two lamps | Arc light | Cross light | Radio shack | Shutter screen | Roll call |
| [Condenser](condenser.png) | Cooling fan | Cooling coil | Header tank | Rain barrel | Vent stacks | Backwash | Cold return | Radiator bank | Drip tray |

The check compares unscaled model areas with labels and prices cropped away. It rejects any duplicate view among the nine, then checks all 152 purchase transitions for at least 100 changed Play pixels and 400 changed close pixels. A difference must be at least 32 of 255 in a colour channel. The smallest Play change is 303 pixels. These counts catch missing parts. They cannot tell whether a human recognises a fitting, especially when its moving head turns across a feed or hose. The price bar names the installed fitting at every step.

## Gunnery

| Post | Five prices | Q1 to Q3 | E1 to E3 |
|---|---|---|---|
| [Ratchet](repeater.png) | 16 · 21 · 28 · 46 · 89 | **Feed drum** Fires bursts of 14 shots. **Double clutch** Switches targets in a jam without losing speed. | **Side deck** Aims at aircraft 3 times faster. **Split shift** Hits a second target, favouring aircraft. |
| [Gun nest](nest.png) | 20 · 27 · 34 · 52 · 100 | **Fourth chair** Adds a fourth gunner. **Full gallery** Adds a fifth gunner and covers aircraft. | **Long shift** Keeps 3 guns that hit harder. **Night relief** Each gun strips a plate on every third shot. |
| [Long sight](sight.png) | 22 · 29 · 36 · 68 · 132 | **High stool** Fires at full speed in dust. **Still hand** Shot 3 pins heavies or strips an extra boss plate. | **Low rest** Seeks 2 cabs lined up in a row. **Through ticket** From shot 3, also hits a cab in line behind. |
| [Stovepipe](mortar.png) | 29 · 38 · 48 · 73 · 140 | **Second pit** Widens blasts by about 13%. **Aftershock** Hits a jam twice, ending at the back of the queue. | **Listening set** Bypasses the drill shield. **Sounding line** Exposes digging Augers to allied fire for 1.25 s. |
| [Cloudburst](flak.png) | 19 · 25 · 32 · 55 · 106 | **Upper pair** Hits up to 3 aircraft at once. **Second ceiling** Leaves a burst for the next aircraft to fly by. | **Tracking dish** Covers a longer flight path. **Low pass** Fires at shoulder riders when the sky is clear. |
| [Bottle rack](rack.png) | 38 · 50 · 62 · 84 · 161 | **Upper bank** Fires 3 shots after a lull. **Freight order** Saves a third shot for a second heavy. | **Call box** Saves shot 2 for a boss warning. **Last notice** Cancels one boss warning per wave across all racks. |
| [Pitch pot](pitch.png) | 21 · 28 · 35 · 62 · 119 | **Twin heads** Burns a 50% wider arc. **Backdraught** Sweeps the queue and spreads fire to the next cab. | **Shutoff** Stops the flame short of wrecks. **Clean break** Fires closer to wrecks without burning scrap. |

## Road gang

| Post | Five prices | Q1 to Q3 | E1 to E3 |
|---|---|---|---|
| [Road comb](comb.png) | 16 · 21 · 27 · 42 · 82 | **Roll up** Stops Pinch cabs sprinting. **Both verges** Catches shoulder riders and keeps them in lane. | **Gate chain** Flags the next cab in line. **Axle stop** Catches 1 heavy to stop its next shove. |
| [Tow hook](winch.png) | 24 · 31 · 40 · 55 · 106 | **High line** Holds cabs for 1.4 seconds. **Run back** Pulls light cabs back or pins them if blocked. | **Second drum** Fires fast with 0.43 s holds. **Right of way** Breaks a Picker’s hook or tow on a hit. |
| [Standpipe](standpipe.png) | 26 · 35 · 44 · 66 · 128 | **Accumulator** Fires twice after a lull. **Return main** A surge pushes twice along the same stretch. | **Branch valve** Puts out fires near the hit. **Washdown** Clears dust and lets a surge save 1 loose wreck. |
| [Line gang](gang.png) | 14 · 18 · 24 · 38 · 74 | **Slack rope** Brakes trucks after the cut. **Last trolley** Stops the truck for 0.7 seconds before braking. | **Twin sheave** Cuts 2 carts or snags 2 cabs. **Empty return** Collects a freed wreck if it’s in reach. |
| [Gritter](grit.png) | 16 · 20 · 26 · 39 · 75 | **Feed screw** Slows cabs for 3 seconds. **Split chute** Slows the queue behind the target. | **Scrap runners** Pays 5 scrap per cab slowed. **Hot sand** Clears dust and steam and keeps riders in lane. |

## Salvage and weighing

| Post | Five prices | Q1 to Q3 | E1 to E3 |
|---|---|---|---|
| [Blade crew](blade.png) | 23 · 31 · 39 · 62 · 120 | **Twin kerf** Cuts up to 5 plates at once. **Through cut** Deals full damage when the last plate comes off. | **Long bar** Drops the blade in 0.34 seconds. **Back stroke** Hits a nearby cab for half damage on the return. |
| [Rag picker](sorter.png) | 15 · 19 · 24 · 38 · 74 | **Comb roll** Strips felt faster. **Double feed** Strips 2 cabs in a single pull. | **Tally beam** Pays 7 scrap per cab stripped. **Baling press** Cuts each load by 1, down to a minimum of 1. |
| [Stand scale](decant.png) | 14 · 18 · 23 · 38 · 73 | **Fast drum** Brakes loads for 2 seconds. **Twin yoke** Cuts 2 loads in a single stroke. | **Hide rack** Pays 6 scrap per load cut. **Cross feed** Also seals one tank on a nearby Bowser. |
| [Checkweigher](scale.png) | 16 · 20 · 26 · 40 · 76 | **Tare** Brakes loads for 2.2 seconds. **Overweight** Brakes 1 follower or holds the lift for 2 seconds. | **Duplicate** Pays 3 extra scrap per recovery. **Goods received** Pays 10 extra and saves a wreck from one crush. |
| [Mooring post](capstan.png) | 15 · 19 · 24 · 40 · 77 | **Snub line** Brakes cabs for 2.6 seconds. **Twin bitts** Stops a cab for 1.6 seconds before slowing it. | **Float salvage** Pays 7 scrap per cab moored. **Barrel sling** Cuts each load by 1, down to a minimum of 1. |

## Signals

| Post | Five prices | Q1 to Q3 | E1 to E3 |
|---|---|---|---|
| [Night watch](watch.png) | 18 · 23 · 29 · 48 · 94 | **Two lamps** Marks for about 1 second. **Cross light** Marks a cab and an aircraft at once. | **Radio shack** Keeps marks for 1.5 seconds. **Roll call** Any hit on a marked Picker frees the wreck. |
| [Condenser](condenser.png) | 14 · 19 · 24 · 37 · 70 | **Rain barrel** Brakes harder and rinses longer. **Backwash** After 3 rinses, stops a valve or slows nearby cabs. | **Cold return** Slows cabs behind a jam by 47%. **Drip tray** Rinsed Bowser wrecks pay 6 more when collected. |

## Archived equipment

[Stop block](archive/block.png) and [Shift bell](archive/bell.png) are kept here for comparison. Both are out of the public shop. [See the unlock and refund notes.](../Unlocks.md)
