# Dustline 0.6 · Two stops on the water main

At **Deadwater Pass**, a wreck is worth more the longer it sits in moving traffic. At **Limekiln Cut**, the same roadblock can make two queues arrive at the scales together. A Stovepipe likes that crowd. A Burning glass behind a chalk cloud loses its shot.

[Run and controls](README.md) · [Design audit](AUDIT.md) · [Campaign plan](PLAN.md) · [One-page PDF](review/Plan.pdf)

![Limekiln Cut with both grades active and the Toll collector on the upper bend](review/Last-firing.png)

*Last firing, wave ten. The fan is clearing the scales. A tipper on the rail grade is outside its reach. The new pump truck carries the same water-main badge as the menu convoy.*

## The line

![The illustrated route with six stars, two best results and two locked stops](review/Route.png)

Pick either of the first two couplings. Each records best stars, highest water and the hardest difficulty cleared. Those records can come from different runs. A retry cannot farm workshop currency. The last two couplings show the route ahead and have no playable levels.

**01 · Deadwater Pass.** Red cliffs, noon heat and a turquoise reservoir frame one long, exposed road. The west bend earns scrap, the water gap breaks up placement and the late ridge approach demands a second line. The old skull flag and spiked truck have been retired. A numbered depot marker, a flanged water seal and a tanker with a pump manifold connect the Pass to the wider system.

![The rebuilt menu truck, pressure flange and Block 04 depot sign](review/Menu.png)

![Deadwater Pass at noon with the new numbered depot board at the entrance](review/Pass.png)

**02 · Limekiln Cut.** Cold evening stone, pale windblown fines and furnace light. A conveyor feeds paired kilns. A crusher turns above the scales and ore carts run past a settling pond and crane. The high and rail grades have separate entrances and a common exit. Decide where the first queue should stop and which road needs a clear shot. A Glider crosses above the plant and takes the higher route from wave eight.

![The two approaches to Limekiln Cut under fire early in Sling shift](review/Early.png)

**03 · Salt Exchange, proposed.** Pink dawn on shallow brine pans, salt blowing through a rail exchange and overhead gantries. The short causeway has few tower pads. Lift a wreck with the yard crane before a flatbed can rebuild it or leave it as cover.

**04 · Low Tide Works, proposed.** Coastal rain, green water, intake gates and rotating lamps. Pump one flooded shoulder dry to push amphibious tenders into the queue, knowing that riders can use the newly exposed lane. Neither proposed stop has a game definition.

## What changed at the Pass

- **Road pressure.** Breaker yard now gives an earlier look at the high flight path. Dust ceiling replaces 21 Gliders with 13 in flights of five, five and three. Heavier ground trains fill the breaks. Yard, the direct-hit and recovery build that previously kept 16 water, now finishes at 12. Two Gliders and a Buggy get through in wave nine. The wave still favours anti-air.
- **Tow proposal, implemented.** Arm the reel on a Tow hook and it spends 2.25 seconds winding in one loose wreck in range, newest first. A Picker interrupts the line, so placement takes care of routine work while the player can still cash out a threatened load or switch the reel off to keep a jam.
- **Support counts.** The medal gives one point per actual HP removed, 360 per second of movement lost to a tower slow, 250 per paid mark scrap, 1,000 for rescuing a load and 180 per scrap reeled. Braking credit caps at three seconds per vehicle and excludes time already lost to another constraint. A second rescue of the same load earns nothing. Hover over the winning model for the weights. Tow won its own run with 14 of 35 recoveries on the reel. A Spark gap won Lift.
- **Map data.** Each run compiles a separate definition with its roads, shoulders, flight lines, ground markers, grates, equipment, palette, obstructions, dispatch sheet and star goal. Both definitions share simulation and controls. Each industrial site has its own scenery builder. All nine Pass replay logs were byte identical before and after the data refactor.

## Workshop and dispatch

![Unlocked workshop with stock plumbing, a wide spill and a safety cable](review/Workshop.png)

One slot, free swaps before departure. **Wide spill** at two stars buys 50% more radius for half the duration. **Safety cable** at four replaces a Sorting tray’s two prepaid wreck crossings with 1.5 more seconds to interrupt hooks within its reach. A stock loadout remains available. Existing profiles migrate to the Pass on Standard. The latest build checkpoint also holds the map, mode, fitting, fan angle, wreck grades, tower credit and reel settings.

**Standard** starts at 20 water. One spill costs one water and a Picker takes 2 seconds to hook. **Relief** previews the next train, allows a 3-second interruption window and makes the first spill of the run free. **Drought** starts at 15 water and adds an escort to the first Bowser of each wave that has one. Two goals are common to both stops, a clear and at least 10 water. The local star asks for 20 recoveries on the Pass or a clean final wave on the Cut.

## The Cut under load

![A lime tipper shedding a chalk trail ahead of a Bowser and the crossed sight marker](review/Chalk.png)

The lime tipper lays a deposit behind its gate every 0.6 seconds while moving. For 3 seconds each 1.65 m cloud blocks a direct ground shot over 3 m if the shot crosses it. The firing check can break a heat lock. Close shots, Glider targets and Stovepipe arcs still work. A crossed eye marks a connected trail. The ambient kiln haze has no combat effect.

![The wave-two practice drill for clearing the scales](review/Drill.png)

Before train two a real tipper drives over the weighbridge on a practice copy. Press **G** or select the fan, cover the ring and click. The bearing transfers back to the real build. Water, towers and money stay untouched. Training can be skipped independently on either map.

![The crosswind sector with the pavement highlighted before Blind siding](review/Fan.png)

**High** and **Rail** show ground traffic and tipper counts before dispatch. Aim between waves. The 9.5 m fan prevents deposits and removes the shoulder sprint in its arc. It cannot stop a Runner from overtaking. Its 55° opening leaves a choice between the approach, the bridge and the first exit bend.

1. **Gate check** splits Runners and Buggies to show how two lines share one scale.
2. **White load** brings in the first tippers with exposed Bowsers behind them.
3. **Sling shift** puts Pickers among the first sustained salvage trains.
4. **High wire** sends Gliders over the plant while ground traffic competes for the bridge.
5. **Runaway grade** opens the fast shoulder with staggered groups of Runners.
6. **Under the belt** sends Augers through marked, loose stone on both approaches.
7. **Scale queue** pairs heavy arrivals and puts the next refit within a few wrecks’ reach.
8. **Blind siding** puts twelve tippers into the shift and lifts the Glider track.
9. **Night freight** alternates short flights, buried traffic and salvage under pressure.
10. **Last firing** sends the Toll collector from the high grade into a working queue.

The build and wave arrangements, *First draw* and *Wheel slip*, share a 45-bar score in 12/8. Wheelsets and steel play across the triplets. A blown pipe carries the quieter shift. The music changes with the map and crosses between arrangements in time.

## Standard replay method

The [driver](test/defense.gd) spends the normal 160 opening scrap and uses stock equipment. Active runs check the road once per second after an initial reaction delay, leave safe loads for the reel, collect loose wrecks between waves, set priorities and spend water on jams, cables or a ram. They can buy during the last two waves at 15-second intervals. Passive runs buy between waves, never change priority or aim, never enable the reel and never intervene. All traffic runs at 60 simulation ticks per second.

Each cell shows **water / scrap** after that wave and any loose-load collection, before the next round of purchases. A zero is the instant the depot runs dry. A dash means the run ended. These are engineered replays. They measure specific strategies and do not predict first-time player win rates.

### Deadwater Pass · active

| Wave | Tow | Air | Glass | Yard | Bowl |
|---|---|---|---|---|---|
| 1 | 20 / 120 | 20 / 100 | 20 / 130 | 20 / 120 | 20 / 100 |
| 2 | 20 / 131 | 20 / 175 | 20 / 132 | 20 / 222 | 20 / 175 |
| 3 | 20 / 204 | 20 / 201 | 20 / 202 | 20 / 240 | 20 / 201 |
| 4 | 20 / 180 | 20 / 178 | 20 / 245 | 20 / 175 | 20 / 178 |
| 5 | 20 / 234 | 20 / 167 | 20 / 176 | 20 / 159 | 20 / 167 |
| 6 | 20 / 260 | 20 / 278 | 20 / 188 | 20 / 200 | 20 / 278 |
| 7 | 19 / 299 | 19 / 288 | 19 / 286 | 19 / 310 | 19 / 288 |
| 8 | 17 / 363 | 17 / 270 | 12 / 287 | 18 / 248 | 15 / 260 |
| 9 | 12 / 86 | 10 / 211 | 6 / 107 | 13 / 70 | 1 / 163 |
| 10 | 11 / 187 | 9 / 140 | 5 / 76 | 12 / 129 | 0 / 15 |

Tow starts with a winch and area fire. Air buys early Glider coverage. Glass chains a Spark gap into an upgraded Stovepipe and a focused beam. Yard favours direct hits and recovery. Bowl moves Air’s purchases west. It lets all 13 Gliders through in wave nine and falls in ten. Air and Glass use no Tow hook.

### Deadwater Pass · passive

| Wave | Legacy | Foundry | Twin | Broker |
|---|---|---|---|---|
| 1 | 20 / 120 | 20 / 155 | 20 / 155 | 20 / 120 |
| 2 | 20 / 71 | 20 / 103 | 20 / 103 | 20 / 99 |
| 3 | 20 / 85 | 20 / 184 | 20 / 184 | 20 / 121 |
| 4 | 19 / 178 | 20 / 161 | 20 / 161 | 20 / 99 |
| 5 | 16 / 143 | 20 / 267 | 20 / 267 | 4 / 205 |
| 6 | 13 / 145 | 18 / 204 | 18 / 204 | 1 / 207 |
| 7 | 0 / 80 | 8 / 211 | 11 / 141 | 0 / 84 |
| 8 | — | 0 / 127 | 0 / 104 | — |
| 9 | — | — | — | — |
| 10 | — | — | — | — |

### Limekiln Cut · active

| Wave | Lift | Pier | Latch | High |
|---|---|---|---|---|
| 1 | 19 / 131 | 20 / 102 | 20 / 102 | 20 / 152 |
| 2 | 19 / 135 | 17 / 223 | 20 / 167 | 20 / 162 |
| 3 | 19 / 268 | 17 / 229 | 20 / 238 | 20 / 200 |
| 4 | 19 / 246 | 17 / 230 | 20 / 221 | 20 / 257 |
| 5 | 18 / 302 | 16 / 292 | 19 / 238 | 19 / 268 |
| 6 | 17 / 195 | 15 / 208 | 18 / 207 | 18 / 287 |
| 7 | 16 / 320 | 14 / 319 | 14 / 247 | 14 / 319 |
| 8 | 12 / 265 | 12 / 307 | 13 / 247 | 13 / 291 |
| 9 | 11 / 126 | 8 / 176 | 10 / 89 | 12 / 95 |
| 10 | 10 / 115 | 6 / 60 | 9 / 306 | 11 / 64 |

Lift starts with a Spark gap between the grades. Pier uses overlapping Stovepipes at the scales and beyond. Latch buys Cable shear and recovery. High opens with a second Ratchet on Redline. The first four were chosen for distinct openings. They finish with 6–11 water. Lift, Pier and High have no Tow hook.

### Limekiln Cut · passive

| Wave | Needle | Brake | Blast | Chain |
|---|---|---|---|---|
| 1 | 20 / 157 | 20 / 102 | 20 / 102 | 19 / 131 |
| 2 | 20 / 107 | 20 / 82 | 20 / 172 | 19 / 81 |
| 3 | 20 / 185 | 20 / 95 | 20 / 135 | 19 / 94 |
| 4 | 20 / 164 | 17 / 186 | 20 / 164 | 19 / 103 |
| 5 | 20 / 268 | 14 / 175 | 12 / 266 | 19 / 207 |
| 6 | 17 / 224 | 14 / 134 | 12 / 225 | 11 / 208 |
| 7 | 0 / 143 | 0 / 98 | 0 / 141 | 0 / 98 |
| 8 | — | — | — | — |
| 9 | — | — | — | — |
| 10 | — | — | — | — |

### Which way should the fan point?

| Wave | Latch | OffAxis | Fixed | Ridge | Stock |
|---|---|---|---|---|---|
| 1 | 20 / 102 | 20 / 102 | 20 / 102 | 20 / 152 | 20 / 152 |
| 2 | 20 / 167 | 20 / 167 | 20 / 167 | 20 / 162 | 20 / 162 |
| 3 | 20 / 238 | 20 / 238 | 20 / 238 | 20 / 200 | 20 / 206 |
| 4 | 20 / 221 | 20 / 221 | 20 / 221 | 20 / 257 | 20 / 263 |
| 5 | 19 / 238 | 19 / 238 | 19 / 238 | 19 / 268 | 19 / 274 |
| 6 | 18 / 207 | 18 / 207 | 18 / 207 | 18 / 287 | 18 / 269 |
| 7 | 14 / 247 | 14 / 230 | 14 / 230 | 14 / 319 | 14 / 319 |
| 8 | 13 / 247 | 1 / 304 | 0 / 178 | 13 / 291 | 13 / 315 |
| 9 | 10 / 89 | 0 / 35 | — | 12 / 230 | 12 / 260 |
| 10 | 9 / 306 | — | — | 8 / 491 | 11 / 524 |

**OffAxis** changes just one Latch order. In wave seven the high approach gets the fan instead of the weighbridge exit. Both end the wave on 14 water. Latch banks 247, enough for a 120-scrap Stovepipe and its 115-scrap refit. OffAxis has 230, misses the refit by five scrap and loses in wave nine. **Fixed** leaves the fan untouched throughout Latch and loses in eight. The converse matters too. **Ridge** stops buying after its fifth tower. It keeps 8 water with the scripted fan plan and 11 with the original angle in **Stock**.

An early test had the fixed fan losing Ridge. Correcting the dust emission and merge movement reversed that result. Only the corrected runs appear in these tables.

### Transferring the four Pass plans to the Cut

| Wave | Tow | Air | Glass | Yard |
|---|---|---|---|---|
| 1 | 20 / 122 | 20 / 102 | 20 / 132 | 20 / 122 |
| 2 | 20 / 153 | 20 / 173 | 20 / 160 | 20 / 200 |
| 3 | 20 / 209 | 20 / 238 | 20 / 287 | 20 / 265 |
| 4 | 20 / 276 | 20 / 235 | 20 / 191 | 20 / 239 |
| 5 | 19 / 186 | 19 / 181 | 19 / 232 | 19 / 184 |
| 6 | 18 / 226 | 18 / 257 | 18 / 305 | 18 / 236 |
| 7 | 17 / 330 | 17 / 187 | 11 / 294 | 17 / 279 |
| 8 | 15 / 339 | 0 / 142 | 0 / 59 | 0 / 234 |
| 9 | 14 / 84 | — | — | — |
| 10 | 13 / 263 | — | — | — |

We reused every purchase order and site number on the Cut with the active fan plan. All intended pads are legal. The geography of equal-numbered pads differs. This tests how well shopping lists travel between different layouts. Three plans fail in wave eight. Tow survives with 13 water, one over the intended band. The Cut is harder to adapt to, though recovery is still unusually efficient on both roads.

### Accounts for completed runs

| Build | Kills | Marks | Salvage | Share | Gross | Spent | Spills | Time at 1× |
|---|---|---|---|---|---|---|---|---|
| Tow | 787 | 125 | 732 | 35.8% | 2,047 | 1,860 | 4 | 781.75 s |
| Air | 783 | 0 | 684 | 36.6% | 1,870 | 1,730 | 4 | 767.75 s |
| Glass | 783 | 0 | 660 | 35.8% | 1,846 | 1,770 | 4 | 777.5 s |
| Yard | 791 | 67 | 708 | 36.0% | 1,969 | 1,840 | 4 | 761.5 s |
| Lift | 837 | 0 | 750 | 37.7% | 1,990 | 1,875 | 6 | 812 s |
| Pier | 830 | 0 | 732 | 37.3% | 1,965 | 1,905 | 6 | 781.5 s |
| Latch | 836 | 58 | 834 | 39.1% | 2,131 | 1,825 | 6 | 789.75 s |
| High | 840 | 0 | 756 | 37.8% | 1,999 | 1,935 | 6 | 792 s |
| Ridge | 837 | 0 | 756 | 37.9% | 1,996 | 1,505 | 6 | 793.25 s |
| Stock | 840 | 0 | 786 | 38.7% | 2,029 | 1,505 | 6 | 793.25 s |
| Cut Tow | 842 | 129 | 834 | 37.8% | 2,208 | 1,945 | 6 | 827.5 s |

Gross includes opening stock and nine clear payments of 27 each. The last row is the transferred Tow order. There were no sales. Time excludes menus, planning and drills. Full orders and assertions are in the [Pass](test/balance_test.gd), [Cut](test/kiln_balance_test.gd) and [transfer](test/transfer_test.gd) tests.

## Result and quality review

![Limekiln Cut victory with a Spark gap medal, sources of scrap and three earned stars](review/Win.png)

The Lift replay in the exported game matched the simulation at 10 water and 115 scrap. Its Bus bar removed 55,006 HP and accounted for 351.2 vehicle-seconds of lost movement. One second held on three different vehicles counts as three. The three stars are for this clear alone.

**Junction checks.** Both approaches use distance to the same seam. An arriving vehicle waits behind a 2.72 m gate. Longest wait goes first with vehicle ID breaking ties. The two queues cannot push across the gap. After the scales they share a lane and a passing shoulder. A towed wreck reserves trailer space. A chassis carries its used delay budget across the join. A loose wreck affects only its own grade before the join and both lines afterwards.

**Bugs found and fixed.** A passing bike could jump 0.93 m in one tick as the rail approach turned onto the common road. Its heading and shoulder offset now turn together. The tow floor used the wrong entrance distance on the lower grade and could push a wreck forward. A stopped tipper emitted dust based on intended speed. It now reads actual movement. The guide referred to the wrong lake, pause labels used the Pass on both maps, and a narrow result stamp cut “Wave 10” down to “Wave 1”. New checks cover the real crossing, both approaches, dropped tows, cable spacing, shunts, queue ordering, budget exhaustion, wind boundaries, line of sight, restores and type widths.

**Still weak.** Gliders still account for all six vehicle leaks in Air’s ninth wave. Every primary winning line uses Stovepipe. The five-scrap threshold in the fan comparison is a sharp difficulty jump. One recovery tower removes 14 clicks in the Tow run, leaving 21 manual pickups. The extra 524 scrap in Stock is real headroom. Further balance work needs observed play, particularly around Blind siding. Relief and Drought have rule and integration checks, without the same full balance matrix. Colour, timing and mix need a native display and speaker pass.

**Verification.** Godot 4.7.2 Standard, Compatibility renderer. The suite runs 3,136 checks plus startup. The review images are 1280 × 720 captures of the game pack extracted from the final universal macOS ZIP, rendered on Linux with Mesa. Both Mac slices, code pages, resource seal, Retina setting, licenses and ZIP integrity were checked. The pack booted for 90 frames and ran through a full quarry win on Linux. The app is ad hoc signed and unnotarized. Apple hardware, native audio, Gatekeeper and Mac frame times remain unverified.

**Mac ZIP SHA-256** `e1f4c559e86324daa579809aba634a303ee7bac320d593438faa0736fbfebda5`
