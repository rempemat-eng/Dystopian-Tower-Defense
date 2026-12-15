# Haul Board · people and controls

Each strip uses two native 752 × 528 Godot views of the packed vehicle. The left camera looks down at 35°. The right camera moves around the same model to inspect the hardware and crew contacts. The matte floor, light and grade come from the crew inspection stage. These views are deliberately closer than Play.

## Runner

The rider leans from the hip, braces both boots on the pegs and grips the steering bar. A short cloth tail, leather gauntlets and smoked goggles replace the old cylindrical neck wraps and black hands.

![Runner and steering bar](Runner.png)

## Breaker

The brakeman sits outside the cab with both feet on the running board and both hands on the crossbar. Two short sighting rods rise from the rail buffers. Their ends and the oxide roof mark the low shunter from above.

![Breaker and braking station](Breaker.png)

## Picker

The lower driver grips the wheel. The winch hand holds two levers and the lookout braces binoculars against the goggles. The lookout's head moves less than the driver's so the glass stays steady.

![Picker and lookout](Picker.png)

## Auger

The cab stays sealed against grit. Small wipers sit on a separate layer of glass under the visor. Four collapsed triangles where the two halves of the roof met have been removed.

![Auger and shuttered windscreen](Auger.png)

## Bowser

A short ochre cab with an ivory visor sits beside the exposed pump. The driver is visible through the side opening. The deck hand can reach the raised filling valve and the rear ladder has a landing.

![Bowser and filling valve](Bowser.png)

## Road boss

The black coach keeps its narrow brass trim, light centre stripe and offside signal flag. A small raised order board above the roof distinguishes the boss from a shunter in the queue.

![Road boss and order board](RoadBoss.png)

## Last Draw

The tractor carries a dark, open steel shield around the pump hand. Both gloves rest on the handwheel. The new catwalks run to the ladders and the tank bands count the loads from front to back.

![Last Draw and pump platform](LastDraw.png)

## Limits and checks

The open stations have eight visible people between them. Movement is a small head turn and nod, driven by steering and the game clock. The fingers, boot soles and cloth are fixed to the working pose. The Auger and Road boss keep their dark protected cabins. At Play, clothing and the sighting rods become colour and edge cues. Use the buffers, pennant, boom and tank outline to recognise the jobs.

The seven models now share a 6.75 MiB library with 384,890 triangles, up from 347,148. The working poses and hardware account for the difference. Vehicle lengths and trailer clearances are unchanged.

The [bake instructions](../../convoy/Rolling-stock.md) rebuild all seven. These checks use the packed meshes, including the motion pivots.

```sh
godot --headless -s test/dry_road/cab_test.gd
godot --headless -s test/dry_road/runner_test.gd
godot --headless -s test/dry_road/breaker_test.gd
godot --headless -s test/dry_road/drawbar_test.gd
godot --headless -s test/trial_rig_test.gd
godot --headless -s test/trial_clearance_test.gd
godot --windowed -s test/dry_road/cab_proof.gd -- "$PWD/review/roll/cabs"
```
