# Dustline 0.7 · Salt Exchange

The third stop puts seven numbered foundations on a salt causeway. Spend one on an Axle counter and it fires when traffic arrives. Hold the traffic too far upstream and the lamps stay dark. This is the first road where I wanted to let a few riders through my best firing position.

[Controls and Mac checklist](README.md) · [Design audit](AUDIT.md) · [Campaign plan](PLAN.md) · [One-page PDF](review/Plan.pdf)

![Salt Exchange on the last train, with the Toll collector moving off the bend and onto the causeway](review/Late.png)

*No free track, wave ten. Fuse has six towers and one vacant pad. This run finished with 7 water, 158 scrap and the Axle counter as its best tower.*

## What the replays say

Each cell below shows **active wins out of six** followed by **passive wins out of four**. All runs used the stock workshop fitting.

| Stop | Relief | Standard | Drought | Standard water, mean | Standard clear without Stovepipe |
|---|---|---|---|---|---|
| Deadwater Pass | 6/6 · 2/4 | 6/6 · 0/4 | 4/6 · 0/4 | 9.3 | Sun, 6 water |
| Limekiln Cut | 6/6 · 4/4 | 6/6 · 0/4 | 4/6 · 0/4 | 7.8 | Bus, 6 water |
| Salt Exchange | 6/6 · 2/4 | 6/6 · 0/4 | 2/6 · 0/4 | 8.3 | Cargo and Ray, 7 each |

No single tower appeared in every winning Standard defence at any stop. Across 18 active Drought orders, **10 won normally, zero won without spilling and zero won without salvage**. A second pass over all 18 Standard orders with the crew switched on cut player-directed collections from 638 to 311. All 18 still won. Those totals include crane lifts as one decision apiece. A lift also needs a hotkey or button press.

**How hard is Salt?** Its restricted locations make a bad purchase more expensive, and it had the fewest Drought clears. The six tuned Standard builds left slightly more water here than at Limekiln. Its passive failures came in waves 6–8. I would call this the hardest stop to improvise on, with less evidence for a strict difficulty order once the openings are known. There are no first-time human or Mac performance results in these figures.

## Three roads

![Survey with all three open stops and one locked coupling](review/Route.png)

**Deadwater Pass** keeps noon heat, red stone and the reservoir. Holding a wreck across the canyon road pays for later towers. A high ridge flight punishes a defence concentrated below it.

**Limekiln Cut** stays at blue hour. Kilns, conveyors and cold stone pick out the two grades. A train crossing into the Tipper’s chalk at the scales can break a long lock. Aim the fan before dispatch or arrange a short shot.

**Salt Exchange** sits in hard dawn glare. Crosswind drags salt between pink pans. Rail points connect working gantries and a container yard. The western bend feeds a counter quickly, the causeway has little room for overlapping circles and the eastern pair of pads protects the depot. Low Tide Works remains a locked illustration. No fourth road was built.

![Pad 2 at the inside of the first bend, with seven foundation marks](review/Opening.png)

![Mirror light on the salt road, with the first wing crossing above the approach](review/Early.png)

## Counting the train

**Design proposal, implemented.** A trackside axle switch stores one count for each new ground vehicle in range and discharges through the pad’s reach on the third. The player can spend a prime bend on a reliable stream of arrivals or put the switch downstream of a jam and wait for the line to break. Double treadle changes who trips the signal, while Return line changes who gets caught.

The detector needs no sight line or aim priority. Stalling, backing into range and rebuilding the same chassis cannot generate another count. An installation during a wave ignores traffic already in its field. Lamps reset at the bell.

![Both Axle counter branches and the recovery flatbed, using the in-game models](review/Machines.png)

*Inspection render with enlarged models in the same Godot camera. Top row runs from the base signal through both branches. The alternating flatbeds show the ramp and work beacon. The following three panels are from the live Fuse run.*

| Fitting | Cost | Damage and reach | Behaviour |
|---|---|---|---|
| Axle counter | 110 | 74 · 4.35 m | Every third new ground arrival. Skips buried Augers and Gliders. |
| Double treadle | 105 | 125 · 4.80 m | Bowsers, visible Augers and the boss count twice. An extra count carries. |
| Weigh ticket | 155 | 196 · 5.15 m | Strips up to four plates before the hit. Remaining armor can still stop that hit. |
| Return line | 105 | 125 · 4.80 m | Also catches ground traffic up to 3 m behind the trigger, once per victim. |
| Track circuit | 155 | 196 · 5.15 m | Buried Augers now count and take the pulse, including the return path. |

![Two refit choices on the level one detector](review/Axle-1.png)

![Double treadle at level two](review/Axle-2.png)

![Weigh ticket with the additional gauge at level three](review/Axle-3.png)

The earlier maps retain their five-tower rosters. Their current balance evidence covers those five. Replaying either with the detector would need separate tests, particularly on the two approaches to the scales.

## Who gets the wreck?

A **recovery flatbed** approaches from behind and stops within 1.55 m of a free load. For 2.5 seconds, ownership prevents a pickup, reel, Picker or crane from taking the same wreck. A heavy cannot push the operator while it works. Wet the flatbed or destroy it to release the original value. Water wins a tie on the last repair tick.

On success the flatbed consumes one wreck and sends a full-health Buggy from its own road position. It keeps the vehicle ID, queue slot, counted sensors and spent delay budget. The game pays no second bounty and leaves no duplicate vehicle on the road.

![The wave-two drill pauses the weld for a player decision](review/Flatbed.png)

**Yard crane** banks one free wreck per wave for 42 scrap. A lift spends no water and removes the obstruction immediately. A hooked, towed or rebuilding wreck cannot use the lift until it is released. Failed attempts retain the charge. Ordinary salvage remains available, including clicking before a Picker finishes hooking.

![A real practice lift with the Bowser suspended above the valve](review/Crane.png)

*Practice uses the live rules on a copy of the run. The player spends water, frees the load and chooses the lift. The exercise then restores the build phase. The three Salt stars are for holding the depot, retaining 9 water and denying all rebuilds.*

![Fuse result with the actual contribution award, water, ledger and missed goals](review/Result.png)

## Why Stovepipe kept winning

I reran three active orders against the original e583bcd combat rules, disabling one effect at a time. Numbers are water remaining. A loss names the wave that broke the defence. The secondary-hit experiment kept braking, armor contact and exposure.

| Change to Stovepipe | Air · Pass | Yard · Pass | Pier · Cut |
|---|---|---|---|
| Original | 9 | 12 | 6 |
| Remove the 35% jam bonus | 9 | 1 | 6 |
| Suppress secondary HP damage | Lost 8 | Lost 9 | Lost 7 |
| Remove reveal, keep buried damage | 9 | 13 | 6 |

Air’s secondaries removed 63,250 HP against 53,573 on direct hits. Pier got 80,191 against 80,009. The shared advantage was hitting several vehicles and reaching beyond the original aim point. The jam multiplier mattered greatly to Yard. Auger exposure alone explained little in these tests. Selling a high-damage opener or changing its firing order can change the following queues, so these figures describe three specific orders.

I kept the blast role. **First light** now interrupts ground locks for aircraft, reaches 2.2 m farther against them and delivers the full opening multiplier on successive air hits. Flashbulb can catch another Glider within 3 m and inside the extended reach. Sky dish still brings Downwash. On the Pass, Air still leaked six Gliders in wave nine. Plate sold the Ratchet, used First light and leaked one Auger and no Gliders in that wave. Sun beat the map without either Sky dish or Stovepipe. The same is true of Bus at the Cut.

![Deadwater Pass in wave ten on the Air order](review/Pass.png)

## Earlier roads and difficulty

**Cut.** Blind siding’s health multiplier went from 7.42 to 6.63. Last firing got a stronger tail and the local boss starts from 590 base health. Lift fell from 16 to 15 water at wave eight, previously 16 to 12. The old Stock order with the default bearing now fails on ten carrying 424 scrap. High uses the fan and continues to a sixth tower, clearing with 11 water and 66 scrap. A good five-tower bearing still wins on Ridge with 514 spare. This remains a weakness of the economy.

**Under load.** Wreck claims, boss windups and the inspected target reserve space first. Ordinary bars, dust, traces and receipts recede when close together. Default aim markers appear on inspection. Deeper contact shadows and reduced damage flashes keep the machines distinct from the surface. The two images use the same priority rules.

![Last firing with traffic on both grades and the boss just beyond the scale](review/Weighbridge.png)

**Crew.** Press V to delegate safe salvage. A three-second clear window restarts when a heavy, eligible flatbed or Picker approaches within 5 m behind. Occupied and reeling loads stay with their current operator. Tow went from 21 to 13 manual pickups. Latch went from 30 to 18. Crew timing can change both the next buying window and the length of a jam.

**Relief** uses 53% health, the automatic crew, train preview, three-second hooks and one free spill. Eight passive clears out of twelve leave room for mistakes. **Drought** opens with 15 water and extra escorts. In an early control, five of six winners did better by ignoring the Spillway. Now the boss winds up after 19.5 m for two seconds. Cover that moment with water or face 36 extra plates and an eight-second rush. An expired early spill cannot help. A late one stops the rush but leaves the plates. Extra escorts also make extra scrap, so Salt’s last five Drought trains carry 13% more health. Both Salt Drought wins use the same Stovepipe opening and opposing detector branches.

## Structure and verification

The refactor preceded Salt. Game and Combat do not switch on a stop number or map ID. Definitions register their traffic controller, local rules, scenery, equipment, roster, goals and dispatch sheet. The two-grade admission controller and fan run through those hooks. Local saves can validate their own state. Obsolete aliases, challenge tags, a disused panel helper and a stray replay map were removed.

The core still exposes old fan controls for callers. A new road using existing parts needs a definition, scenery and local rules. A new machine, soundtrack, route painting or interactive lesson still needs its own presentation work. Version 3 saves carry stop IDs, per-stop records and lesson flags. A bad off-pad coordinate invalidates Continue without losing campaign progress.

- Godot 4.7.2 ran **4,108 checks across 39 suites**, then startup. The separate 90-run matrix passed 265 checks across 817 played waves. The 36 Drought controls and 18 crew runs are additional.
- An isolated structural comparison matched the 25 old Standard replay fixtures before tuning. After integration, the 40 Pass and Cut Relief and Standard logs matched milestone A byte for byte. Cut dispatch, First light and difficulty changes are intentional differences from 0.6.
- The final visual pass fixed clipped detector text at 115%, a range shown with two roundings and a Buggy tooltip whose original dispatch count became stale after rebuilding. Tests also cover invalid tower types, repair ownership, shunting, re-entry, boss armor, Gliders, Augers, charge resets, practice isolation and returning to a saved pad.
- A Linux Compatibility renderer ran the exported game pack. The virtual display could not enable V-Sync, so no frame-rate claim follows from this run. All 30 wave-end water and scrap pairs in the rendered Fuse, Latch and Air runs matched the matrix. The 0.7.0 Mac ZIP passed both architecture and ad hoc signature checks, Retina and resource verification, and a 90-frame pack smoke test. It is not Apple-notarized. Native launch, frame pacing, Retina input and speaker balance remain untested.

**Still weak.** Wreck value and heavy stagger make Stovepipe a very strong general purchase. Several Salt wins still leave more than 200 scrap, and the two Drought wins are close relatives. A flatbed loss shares a ledger category with a theft. Overlapping alarms at 2× and the precise timing of the Drought warning deserve hands-on testing. The [audit](AUDIT.md) separates the revisions from these open questions.

## Balance matrices

Each cell is **water / unspent scrap** after that wave. Zero water ends the run. A dash means the wave was never reached. **P** marks an order with no actions during waves. It can still build between waves and benefit from Relief’s default crew. Active orders buy, set priorities, aim if applicable, dispatch the crane, toggle reels, salvage and spend water using the same policy across modes. They can miss a repair or an air lane. The orders are tuned fixtures, not a sample of new players.

The four passive Salt rows repeat Cargo, Points, Ballast and Ray as Mirror, Turnout, Siding and Flint. Points and Press differ at the axle branch. The other stop orders retain the existing regression fixtures. See [purchase orders](test/defense.gd), [matrix runner](test/matrix.sh), [wave detail](review/Waves.csv), [final ledgers](review/Runs.csv) and [control runs](review/Controls.csv). The crew figures count player-directed pickups as saved minus reels minus crew.

### Deadwater Pass

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/140 | 20/141 | 20/180 | 20/226 | 20/237 | 20/262 | 20/306 | 20/148 | 19/112 |
| Air | 20/100 | 20/169 | 20/195 | 20/166 | 20/161 | 20/302 | 20/300 | 20/260 | 20/183 | 19/27 |
| Glass | 20/130 | 20/150 | 20/226 | 20/275 | 20/224 | 20/230 | 20/340 | 20/336 | 20/169 | 19/174 |
| Yard | 20/120 | 20/213 | 20/229 | 20/161 | 20/314 | 20/173 | 20/294 | 20/309 | 19/207 | 18/81 |
| Sun | 20/65 | 20/211 | 20/141 | 20/182 | 20/207 | 20/279 | 20/351 | 19/317 | 18/92 | 17/111 |
| Plate | 20/145 | 20/150 | 20/188 | 20/224 | 20/219 | 20/204 | 20/311 | 20/236 | 19/202 | 18/128 |
| Legacy · P | 20/120 | 20/140 | 20/208 | 20/204 | 20/209 | 20/279 | 20/266 | 19/275 | 17/262 | 17/270 |
| Foundry · P | 20/155 | 20/169 | 20/195 | 20/188 | 20/231 | 20/245 | 20/333 | 14/223 | 1/251 | 0/121 |
| Twin · P | 20/155 | 20/169 | 20/195 | 20/188 | 20/161 | 20/230 | 20/346 | 20/300 | 18/286 | 18/249 |
| Broker · P | 20/120 | 20/147 | 20/227 | 20/263 | 20/268 | 20/237 | 20/339 | 14/311 | 1/233 | 0/88 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 20/120 | 20/131 | 20/204 | 20/180 | 20/234 | 20/260 | 19/299 | 17/363 | 12/86 | 11/187 |
| Air | 20/100 | 20/175 | 20/201 | 20/178 | 20/167 | 20/278 | 19/288 | 17/270 | 10/211 | 9/140 |
| Glass | 20/130 | 20/132 | 20/202 | 20/245 | 20/176 | 20/188 | 19/286 | 12/287 | 6/107 | 5/76 |
| Yard | 20/120 | 20/222 | 20/240 | 20/175 | 20/159 | 20/200 | 19/310 | 18/248 | 13/70 | 12/129 |
| Sun | 20/65 | 20/217 | 20/147 | 20/188 | 19/201 | 18/279 | 17/315 | 13/301 | 7/54 | 6/73 |
| Plate | 20/145 | 20/132 | 20/158 | 20/200 | 20/201 | 20/180 | 19/299 | 18/242 | 14/205 | 13/89 |
| Legacy · P | 20/120 | 20/71 | 20/85 | 19/178 | 16/143 | 13/145 | 0/80 | – | – | – |
| Foundry · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 18/204 | 8/211 | 0/127 | – | – |
| Twin · P | 20/155 | 20/103 | 20/184 | 20/161 | 20/267 | 18/204 | 11/141 | 0/104 | – | – |
| Broker · P | 20/120 | 20/99 | 20/121 | 20/99 | 4/205 | 1/207 | 0/84 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Tow | 15/120 | 15/132 | 15/224 | 15/201 | 14/280 | 14/212 | 13/323 | 11/292 | 7/33 | 6/128 |
| Air | 15/100 | 15/175 | 15/201 | 15/190 | 15/215 | 15/254 | 14/255 | 13/287 | 9/46 | 8/183 |
| Glass | 15/130 | 15/150 | 15/220 | 15/263 | 15/212 | 15/230 | 14/328 | 4/350 | 0/39 | – |
| Yard | 15/120 | 15/211 | 15/230 | 15/166 | 15/150 | 15/185 | 14/320 | 8/271 | 5/114 | 4/162 |
| Sun | 15/65 | 13/203 | 13/253 | 13/174 | 12/169 | 11/241 | 9/293 | 3/290 | 0/50 | – |
| Plate | 15/145 | 15/132 | 15/176 | 15/260 | 15/279 | 15/282 | 14/304 | 13/245 | 12/38 | 11/150 |
| Legacy · P | 15/120 | 15/72 | 15/87 | 15/183 | 12/150 | 9/154 | 0/90 | – | – | – |
| Foundry · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 15/206 | 6/214 | 0/117 | – | – |
| Twin · P | 15/155 | 15/103 | 15/184 | 15/161 | 15/267 | 15/206 | 10/145 | 0/98 | – | – |
| Broker · P | 15/120 | 13/99 | 13/123 | 13/103 | 0/155 | – | – | – | – | – |

### Limekiln Cut

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 20/132 | 20/136 | 20/257 | 20/223 | 20/279 | 19/274 | 18/273 | 17/271 | 16/102 | 15/135 |
| Pier | 20/102 | 20/226 | 20/220 | 20/227 | 20/283 | 19/199 | 18/328 | 17/306 | 16/175 | 15/111 |
| Latch | 20/102 | 20/161 | 20/220 | 20/191 | 20/202 | 19/273 | 18/320 | 17/322 | 16/88 | 15/183 |
| High | 20/152 | 20/162 | 20/200 | 20/257 | 20/268 | 19/275 | 18/304 | 17/300 | 16/116 | 15/159 |
| Bus | 20/67 | 20/191 | 20/274 | 20/215 | 20/256 | 19/348 | 18/286 | 17/271 | 16/95 | 16/204 |
| Prism | 20/147 | 20/136 | 20/207 | 20/263 | 20/274 | 19/285 | 18/284 | 17/332 | 16/73 | 15/196 |
| Needle · P | 20/157 | 20/161 | 20/220 | 20/203 | 20/274 | 20/187 | 20/166 | 20/220 | 20/294 | 20/237 |
| Brake · P | 20/102 | 20/136 | 20/233 | 20/266 | 20/192 | 20/180 | 20/190 | 20/271 | 20/353 | 20/307 |
| Blast · P | 20/102 | 20/226 | 20/214 | 20/197 | 20/259 | 20/310 | 20/202 | 20/268 | 20/331 | 20/232 |
| Chain · P | 20/132 | 20/136 | 20/239 | 20/187 | 20/243 | 20/220 | 20/262 | 20/183 | 20/228 | 20/347 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 19/131 | 19/135 | 19/268 | 19/246 | 18/302 | 17/195 | 16/320 | 15/270 | 14/131 | 7/116 |
| Pier | 20/102 | 17/223 | 17/229 | 17/230 | 16/292 | 15/208 | 14/319 | 13/303 | 9/172 | 7/76 |
| Latch | 20/102 | 20/167 | 20/238 | 20/221 | 19/238 | 18/207 | 14/247 | 13/259 | 10/101 | 9/311 |
| High | 20/152 | 20/162 | 20/200 | 20/257 | 19/268 | 18/287 | 14/319 | 13/297 | 12/101 | 11/66 |
| Bus | 20/67 | 19/190 | 19/273 | 19/214 | 18/255 | 17/323 | 13/234 | 12/348 | 7/135 | 6/178 |
| Prism | 20/147 | 20/154 | 20/219 | 20/287 | 19/298 | 18/291 | 13/298 | 10/242 | 8/96 | 7/195 |
| Needle · P | 20/157 | 20/107 | 20/185 | 20/164 | 20/268 | 17/224 | 0/143 | – | – | – |
| Brake · P | 20/102 | 20/82 | 20/95 | 17/186 | 14/175 | 14/134 | 0/98 | – | – | – |
| Blast · P | 20/102 | 20/172 | 20/135 | 20/164 | 12/266 | 12/225 | 0/141 | – | – | – |
| Chain · P | 19/131 | 19/81 | 19/94 | 19/103 | 19/207 | 11/208 | 0/98 | – | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Lift | 14/131 | 14/153 | 14/171 | 14/264 | 13/338 | 12/249 | 11/362 | 10/249 | 9/124 | 7/204 |
| Pier | 15/102 | 12/247 | 12/253 | 12/272 | 11/219 | 10/250 | 9/259 | 8/369 | 4/130 | 3/222 |
| Latch | 15/102 | 15/161 | 15/232 | 15/204 | 14/233 | 13/218 | 9/229 | 8/351 | 6/75 | 0/183 |
| High | 15/152 | 15/162 | 15/206 | 15/275 | 14/181 | 13/214 | 6/298 | 5/270 | 4/92 | 0/218 |
| Bus | 15/67 | 14/214 | 14/195 | 14/274 | 13/223 | 12/252 | 8/243 | 7/357 | 5/113 | 4/307 |
| Prism | 15/147 | 15/148 | 15/225 | 15/287 | 14/316 | 13/189 | 7/267 | 3/318 | 2/77 | 1/248 |
| Needle · P | 15/157 | 15/107 | 15/185 | 15/164 | 15/268 | 12/224 | 0/129 | – | – | – |
| Brake · P | 15/102 | 15/82 | 15/95 | 3/180 | 0/142 | – | – | – | – | – |
| Blast · P | 15/102 | 15/172 | 15/135 | 15/164 | 0/232 | – | – | – | – | – |
| Chain · P | 14/131 | 14/81 | 14/94 | 14/103 | 3/202 | 0/125 | – | – | – | – |

### Salt Exchange

**Relief**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 20/107 | 20/169 | 20/251 | 20/245 | 20/181 | 20/272 | 20/318 | 20/315 | 20/168 | 19/69 |
| Cargo | 20/62 | 20/213 | 20/201 | 20/257 | 20/230 | 20/246 | 20/264 | 20/284 | 20/205 | 19/269 |
| Ballast | 20/97 | 20/183 | 20/261 | 20/263 | 20/235 | 19/241 | 18/243 | 17/272 | 16/139 | 15/235 |
| Points | 20/97 | 20/177 | 20/249 | 20/227 | 20/230 | 20/290 | 20/278 | 20/302 | 20/129 | 19/193 |
| Press | 20/97 | 20/177 | 20/249 | 20/227 | 20/230 | 20/290 | 20/278 | 20/302 | 20/135 | 19/175 |
| Ray | 20/127 | 20/272 | 20/232 | 20/289 | 20/316 | 20/242 | 19/280 | 18/297 | 17/172 | 16/278 |
| Mirror · P | 20/62 | 20/189 | 20/255 | 20/167 | 20/208 | 20/269 | 20/279 | 20/286 | 20/217 | 20/299 |
| Turnout · P | 20/97 | 20/153 | 20/183 | 20/119 | 20/208 | 20/239 | 20/317 | 20/264 | 20/229 | 0/224 |
| Siding · P | 20/97 | 20/159 | 20/207 | 20/191 | 20/186 | 20/187 | 20/177 | 20/253 | 20/217 | 0/188 |
| Flint · P | 20/127 | 20/248 | 20/166 | 20/205 | 20/190 | 20/182 | 20/142 | 20/188 | 20/226 | 20/299 |

**Standard**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 19/106 | 19/186 | 19/274 | 19/187 | 19/270 | 18/373 | 17/281 | 16/227 | 8/190 | 7/158 |
| Cargo | 20/62 | 20/207 | 20/195 | 20/251 | 20/224 | 20/240 | 19/258 | 18/331 | 17/187 | 10/283 |
| Ballast | 20/97 | 20/177 | 20/255 | 20/257 | 19/229 | 18/235 | 17/261 | 16/314 | 7/143 | 6/227 |
| Points | 20/97 | 20/183 | 20/243 | 20/227 | 20/224 | 20/320 | 16/288 | 15/326 | 14/187 | 10/244 |
| Press | 20/97 | 20/183 | 20/243 | 20/227 | 20/224 | 17/317 | 15/269 | 12/305 | 11/144 | 10/216 |
| Ray | 20/127 | 20/272 | 20/220 | 20/277 | 19/310 | 18/236 | 16/243 | 13/362 | 9/76 | 7/151 |
| Mirror · P | 20/62 | 20/129 | 20/123 | 20/86 | 17/184 | 0/137 | – | – | – | – |
| Turnout · P | 20/97 | 20/99 | 20/178 | 20/146 | 14/239 | 11/175 | 1/170 | 0/79 | – | – |
| Siding · P | 20/97 | 20/99 | 20/178 | 20/146 | 9/236 | 9/176 | 0/48 | – | – | – |
| Flint · P | 20/127 | 20/194 | 20/138 | 20/111 | 20/99 | 6/190 | 5/115 | 0/138 | – | – |

**Drought**

| Build | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Fuse | 14/106 | 14/210 | 13/333 | 13/216 | 13/299 | 12/223 | 11/310 | 10/274 | 0/148 | – |
| Cargo | 15/62 | 15/225 | 15/231 | 15/311 | 14/302 | 14/248 | 13/263 | 12/291 | 0/162 | – |
| Ballast | 15/97 | 15/195 | 15/291 | 15/206 | 14/301 | 13/240 | 12/247 | 11/416 | 10/118 | 0/338 |
| Points | 15/97 | 15/201 | 15/285 | 15/188 | 15/320 | 9/273 | 8/321 | 7/351 | 6/152 | 5/330 |
| Press | 15/97 | 15/201 | 15/285 | 15/188 | 15/320 | 13/277 | 12/333 | 11/371 | 10/156 | 9/348 |
| Ray | 15/127 | 12/272 | 12/244 | 12/325 | 11/382 | 10/247 | 4/377 | 2/405 | 0/101 | – |
| Mirror · P | 15/62 | 15/129 | 15/123 | 15/86 | 6/181 | 0/83 | – | – | – | – |
| Turnout · P | 15/97 | 15/99 | 15/178 | 15/146 | 6/236 | 0/99 | – | – | – | – |
| Siding · P | 15/97 | 15/99 | 15/178 | 15/146 | 5/237 | 0/136 | – | – | – | – |
| Flint · P | 15/127 | 15/194 | 15/138 | 15/111 | 14/98 | 0/117 | – | – | – | – |
