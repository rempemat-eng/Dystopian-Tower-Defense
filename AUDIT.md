# Deadwater Pass · design audit

**Overall 3/5.** I’d keep the road and the playable idea of congestion. I would not call the economy or encounter design finished. A good six-tower layout can still ignore the salvage decisions, never touch the spillway and carry 20 water through all ten waves. The game asks for far more attention when the layout is bad than when it is good.

The previous review treated a named asset, a working rule or an extra effect as sufficient evidence of craft. That made the scale nearly meaningless. Here **1** means exceptional work that gives the game its identity. **2** means specific and convincing. **3** means competent but replaceable, weakly communicated or easy to ignore. **4** means shallow enough to need redesign. **5** means filler I would remove. Scores are judgments of the shipped result, including problems left after reworking it. A test pass gives no points for taste.

I used a separate gameplay critique, inspected the implementation and rendered frames, and replayed builds that deliberately ignored the active systems. These are scripted trials and editorial judgments. No player panel or native Mac listening session was involved.

## Revisiting the seven disputed scores

The first column of numbers is the player's assessment of 0.3. The second is my assessment of 0.4.

| Item | 0.3 | 0.4 | Verdict |
|---|---|---|---|
| Picker | 4 | 3 | A stationary hook, interruptible cable and recoverable tow are readable. Towers frequently solve the problem unaided. In the four-tower test ten tows produced zero escapes with a load. |
| Toll collector | 4 | 3 | Clear warning, plates and a ram tied to traffic. The whole fight can still turn on one opening spill followed by a long health drain. |
| Overdrive | 4 | Cut | Universal speed buff removed. No timer, input or hidden bonus remains. |
| Wreck salvage | 3 | 3 | Giving up a roadblock to beat the next heavy is a real choice. Collecting practically every wreck immediately is still lucrative in automated play. |
| Third levels | 3 | 3 | Ten different behaviors now exist. Some offer a new solution, others disguise extra throughput behind another fitting. |
| Auger | 3 | 2 | Three marked approaches make the dive predictable from the map. The green segments still blend into a busy queue. |
| HUD | 3 | 3 | The plates and controls belong to this world. The dense refit strip is less successful than the build dock. |

## Evidence that changed the build

- **The four-tower exploit.** In the first 0.4 pass, one Downwash and three Core drills cleared all 468 enemies without in-wave input. The player kept 20 water and 360 scrap. Peep sight kept too much crowd damage and the Gliders arrived in small batches.
- **Retest.** Peep sight now halves splash and retains the double direct hit. Dust ceiling sends the same 21 Gliders in three flights of seven. The identical four towers now lose three water on wave nine. Unattended, the truck escapes with 90 HP. Interrupting the first warning with one spill wins with 16 water. Both runs use 1,370 scrap. See [the paired replay](test/balance_test.gd).
- **Wreck economics.** In the intermediate build, a bot clicking every quarter second earned 759 salvage with this four-tower order. Cutting the starting value from 12 to 6 and increasing the reward per crossing from 3 to 4 reduced that to 382. Four crossings now yield 22. The bot still won with 547 unspent because its order list ended at four towers. The busywork incentive remains.
- **Counterexample.** Replaying the mixed order with purchases only before waves and no manual actions during them still wins with 20 water and 319 scrap. The active run in the report spends during wave ten too. Its lower final balance cannot by itself establish that the economy is tight.
- **Hidden telegraph.** A queue near spawn triggered a warning with the entire truck offscreen. Warnings now wait for the combat visibility boundary. The first one can still occur close to the left edge.

## Road, decisions and pace

| Item | Score | Reason |
|---|---|---|
| Fixed freight road | 2 | The inner bends and the water gap create valuable repeated coverage. The first bowl is unusually forgiving. |
| Free placement | 2 | Small changes affect how many bends a tower covers. Tall neighbors can obscure one another. |
| Ground spacing and shunting | 1 | A heavy physically pushes a stalled queue back into motion and shortens its own exposure. This is the strongest idea here. |
| Rider overtaking | 2 | A bike’s move onto the shoulder visibly breaks the convoy order, though every rider uses the same side. |
| Jam damage bonus | 2 | The 35% bonus gives brake lights tactical meaning. The exact boundary is hard to read. |
| Delay cap | 3 | A twelve-second lost-progress budget prevents endless slowing, but there is no obvious signal when resistance starts. Queuing can continue. |
| Choice of first, last, strongest, weakest | 3 | Useful with concentrated threats. Specialist preferences and existing locks make the selected order look disobedient at times. |
| Spillway | 2 | Sacrificing one water to interrupt a ram rescued the four-tower run. A strong opening can make the button irrelevant. |
| Water as health | 3 | The spill is a useful second use. Smaller leaks rarely matter to a well-placed build until the lethal truck. |
| Scrap gained by crossings | 2 | The four progress marks connect a larger payout with actual traffic. Fast formations hide individual gains. |
| Heavy impact | 2 | A Bowser can make its own predecessor worthless, which encourages reading the next vehicle. |
| Recovery and end-of-wave collection | 3 | Prevents a last-frame click tax, but passive collection makes it easy to ignore unthreatened wrecks. |
| Manual theft counterplay | 3 | Two seconds is workable at normal speed. At double speed there is one real second to identify and click. |
| Tow hook income | 3 | Restricting valuable marks to larger chassis helps. In the active build marks still earned twice as much as salvage. |
| Ordinary bounties | 3 | Clear, functional and mostly interchangeable. Their small size makes every flying nut feel overly important. |
| Clear bonus | 3 | Predictable 25 scrap is a decent floor without much personality. |
| Shop prices | 3 | Midgame purchases compete, but the spread in income between strategies is enormous. |
| Selling | 3 | A safe partial refund with no resale loop. It is rarely worth relocating an established specialist. |
| Damage, reach and path preview | 2 | Comparing actual silhouettes and ground coverage before spending is useful. The cards take a moment to parse. |
| Heat lock | 2 | Petal array overtakes First light by the fifth sustained hit. Turning a bend now matters to that choice. |
| Pause and speed | 3 | Necessary conveniences. The short real-time hook window makes 2× less comfortable than its presentation suggests. |
| Campaign length | 3 | The measured target is met. Some of the extra duration comes from gaps between trains rather than fresh decisions. |

### The ten waves

| Wave | Score | Reason |
|---|---|---|
| First shift | 3 | Easy bikes teach tracking, but the last two groups repeat the lesson. |
| Water carriers | 2 | The first tankers arrive before Pickers, allowing the player to watch a wreck grow. |
| Hook and haul | 2 | Pickers at different positions change the time available to claim the wreck. |
| Crosswinds | 3 | An ordinary introduction to flying units. It mostly tests whether the starter was sold. |
| Loose ground | 2 | Augers and Gliders require opposite answers over the same pieces of road. |
| Shoulder run | 3 | The bypass is visible, but the repeated bike groups run together. |
| Tailback | 2 | Heavies braking into slower road trains make the biggest case for wide blasts. |
| Breaker yard | 3 | Pairs of tankers promise salvage dilemmas that often resolve behind overlapping labels. |
| Dust ceiling | 2 | Three flights now punch through a single specialist, with ground formations occupying the gaps. |
| The toll road | 3 | A meaningful opening ram can be followed by routine cleanup. The truck does not always feel like the climax. |

## Chassis and fittings

Each path row rates its gameplay and model together. A visual improvement counts only if it is recognizable at play size.

| Asset or upgrade | Score | Reason |
|---|---|---|
| Ratchet | 2 | The low red sled is easy to pick out. Rapid single-target fire is conventional. |
| Redline | 3 | Cooling fins imply speed, but the purchase still amounts to a cadence increase. |
| Double clutch | 3 | Every fourth shot can repeat. The second hit usually reads as ordinary damage. |
| Sky dish | 2 | The upright dish and long range are an effective visual promise of air coverage. |
| Downwash | 2 | Timing a Glider kill over a column damages surface vehicles. The small extra impacts are difficult to follow. |
| Spark gap | 2 | The cyan tripod gives the only blue tower a clear outline and a recognizable job. |
| Twin posts | 2 | Giving up some control for a jump creates a credible early alternative. |
| Bus bar | 3 | The third terminal matches the extra hop. This is still one more link in the same chain. |
| Cold start | 3 | A stronger single-target slow makes intuitive sense, but its interaction with resistance is poorly signaled. |
| Black ice | 2 | The surrounding cage and spread to nearby vehicles reward targeting a genuine queue. |
| Stovepipe | 2 | The chalk-painted feet and bowl are distinct. It is still unusually versatile against ground threats. |
| Bell mouth | 2 | Widening the bell and the damage radius gives the player a reliable answer to a long queue. |
| Rumble strip | 3 | Slowing the victims makes another blast more likely. That feedback loop is strong but visually quiet. |
| Peep sight | 2 | Half splash finally makes its doubled direct hit a real sacrifice. |
| Core drill | 2 | Revealing a submerged Auger lets nearby towers take part. The reveal is easy to miss. |
| Tow hook | 2 | The yellow gantry and cable explain the collection role. The label for a mark competes with the kill reward. |
| Parts bin | 3 | A strong economic purchase, with little immediate change to the fight. |
| Sorting tray | 4 | A second mark often lands on something the tower would mark anyway. The least persuasive reason to spend on level three. |
| Vice grip | 3 | The jaws stand out, but this overlaps the job of Cold start. |
| Cable shear | 2 | Actively intercepts working Pickers. Valuable at the right bend, rarely needed after a strong opening. |
| Burning glass | 2 | The purple support and yellow collector stay recognizable even among three upgraded neighbors. |
| Petal array | 2 | Sustained heat earns its place against tankers and the Toll collector. |
| Split lens | 2 | A fork after sustained contact rewards placing the reflector where a slow heavy leads a pack. |
| First light | 2 | The opener wins short engagements. Reacquiring the same vehicle cannot repeatedly claim it. |
| Flashbulb | 3 | A first-hit slow buys time but doubles down on the same short-engagement role. |

### Enemy models and behavior

| Asset | Score | Reason |
|---|---|---|
| Runner | 2 | The shoulder move is distinctive. The small rider can disappear behind floating numbers. |
| Buggy | 4 | An anonymous medium-health red car. It provides spacing and pressure but little character. |
| Bowser | 1 | A tanker changes the economics of the road before and after its destruction. |
| Picker | 3 | The purple paint and taut cable are readable. Losing an entire tow to an escape is rare. |
| Glider | 3 | A clear wing and height difference explain the bypass. Following every road bend looks artificial from the air. |
| Auger | 2 | The moving segmented spine and three predictable dives teach the terrain rule. |
| Toll collector | 3 | The truck and scrap plates sell its weight. Rapid damage flashes can wash the silhouette out during the ram. |

## World and visual effects

| Asset | Score | Reason |
|---|---|---|
| Map composition | 2 | The station, reservoir and depot orient the eye. The right half can spend too long empty. |
| Sand, clay and salt | 2 | Mineral patches give the open ground enough variation without obscuring the road. |
| Cliffs | 3 | Fractures and stacked ledges improve the silhouette, but the foreground slabs still repeat. |
| Road and tyre wear | 2 | The tracks curve into the yard and pump, implying traffic outside the combat path. |
| Soft ground | 2 | Edge chevrons and paired ruts distinguish all three zones. The clean ends look freshly painted. |
| Causeway | 2 | Narrow bars and joints identify the reservoir crossing at a glance. |
| Reservoir, pipe and intake | 2 | The concentrated pool of blue explains the objective visually. |
| Buoy and ripples | 3 | Small motion adds life, though the buoy competes with the active salvage icon at a glance. |
| Weigh station 04 | 2 | A recognizable painted number lends the lower bend a local landmark. |
| Wreck yard vehicle | 3 | Static salvage and collectible wrecks use different colors but the distinction needs learning. |
| Pump jack | 2 | Its movement is tied to a believable industrial setting. |
| Boiler and sparks | 3 | Attractive but ornamental. The warm glow can resemble a firing tower. |
| Derrick | 3 | The large angled silhouette reads more like an unavailable tower than a road installation. |
| Windmill | 2 | Its motion connects the menu to the last bend. |
| Utility poles | 3 | They frame the endpoint. Their closely spaced lines add noise beside late combat. |
| Cacti, brush and loose rock | 3 | Good scale cues with obvious reuse across the top edge. |
| Skull flags, emblem and icon | 3 | Cohesive, but skulls remain a stock shorthand for a wasteland. |
| Water depot | 2 | The droplet gives the road a destination. Its edge is cramped against the screen. |
| Contact and directional shadows | 2 | Better grounding, though close placements merge into one dark shape. |
| Heat shimmer | 3 | Deliberately restrained. At play size some of the motion looks like edge crawl. |
| Drifting dust | 2 | Localized wisps across exposed sand soften an otherwise hard grid. |
| Pixel pass | 2 | Cohesive edges across the scene. The fixed 720-line image is a compromise on larger displays. |
| Main menu | 2 | The low camera gives the lead convoy a presence the overhead view lacks. |
| Sunset sky | 3 | Strong silhouette framing, with repeated cloud strips and a conspicuously regular sun disc. |
| Model portraits | 2 | Same meshes as the board. The smallest fittings still depend on their labels. |

### Interface, typography and writing

| Item | Score | Reason |
|---|---|---|
| Resource plates | 2 | Recessed digits and a secondary water strip make the last few units of water easy to see. |
| Live convoy lineup | 2 | Decrementing counts are useful. Cleared portraits and tiny Gliders still take a moment to identify. |
| Build dock | 2 | Warm stamped tabs and visible models are a large improvement. Some numerals crowd the miniature. |
| Speed, mute, guide and pause | 3 | The four icon buttons save space, but the speaker state and speed triangle are easy to misread initially. |
| Workshop | 3 | Comparing models is useful. Three rows of condensed text in a short strip tax the eye. |
| Ledger | 3 | A useful reconciliation screen that is easy to miss behind an ordinary number. |
| Guide | 3 | Correct and comprehensive. A dense two-column read is a poor way to learn timing. |
| Pause menu | 3 | Straightforward controls, less personality than the stamped battlefield HUD. |
| Win and loss panels | 4 | They end a long run with a small receipt and little sense of consequence. |
| Barlow Condensed Medium | 3 | Consistent with the signs, but marginal at the smallest help size. |
| Barlow Condensed Bold | 2 | Strong numbers and short labels work well on narrow plates. |
| Barlow Condensed Black | 2 | The title’s dark offset layers and slant have enough mass for the roadside setting. |
| Title and location names | 3 | Readable and appropriate. Both lean heavily on familiar desert words. |
| Upgrade names | 3 | Bell mouth and Cable shear describe what changes. Sorting tray and Flashbulb need the explanatory line. |
| Wave names | 3 | Shoulder run and Dust ceiling are useful clues. First shift and The toll road are mostly labels. |
| Prompts and descriptions | 3 | Explicit costs help. Several tooltips ask the player to read three clauses during combat. |

### Motion and feedback

| Item | Score | Reason |
|---|---|---|
| Construction | 2 | A base settles before the mechanism rises, adding a convincing beat to placement. |
| Upgrade | 3 | The changed silhouette matters more than the brief pulse, which is easily lost in combat. |
| Sell | 3 | A readable refund. The tower disappears abruptly. |
| Aiming and recoil | 2 | Different return distances give the launcher and reflector noticeably different weights. |
| Stovepipe kick | 2 | One short vertical movement and a rebound leave the controls steady. Repeated impacts can still distract. |
| Ratchet fire | 3 | Efficient streaks, but the double hit has little visual distinction. |
| Spark discharge | 2 | The visible second and third origins let the player follow the chain. |
| Blast ring | 3 | Radius reads well in isolation. The arc persists after instantaneous damage. |
| Tow cable and marks | 2 | The colored line and marked target make support visible. A Picker’s hook can cross that same line. |
| Heat beam | 3 | Looks consistent with the world, but the displayed beam does little to explain the exact heat ramp. |
| Suspension and banking | 3 | Convincing at playing distance. The tyres still do not turn independently. |
| Auger dive and reveal | 2 | A pitched disappearance gives the terrain a visible effect even when no tower fires. |
| Brake lamps, dust and shunt | 2 | Red lights provide a practical clue for timing a spill. Red vehicle paint can swallow them. |
| Hook meter, tow and cut | 2 | The growing chain and moving load clearly distinguish the two theft states. |
| Wreck badge | 3 | Useful progress marks, but nearby payouts and a second wreck can cover them. |
| Boss warning and plates | 2 | A countdown and directional marks give warning before the truck moves. Plate loss in heavy fire happens very quickly. |
| Water wash | 3 | The location and duration are visible, but supplying a remote patch of road from the reservoir is abstract. |
| Hit flashes and health | 3 | Overlapping flashes can bleach a vehicle just when the player wants to identify it. |
| Debris and destruction | 2 | The short bounce after the blast gives the metal a believable landing. |
| Scrap flight and rolling numbers | 3 | The counter connection is clear. Most routine kills do not merit a cross-screen effect. |
| Wave start and clear | 3 | Legible dispatches with limited variation across a twelve-minute run. |

### Sound

These ratings assess the cue design, sequencing and playback rules. The automated checks measure generated samples and voice behavior. The mix on speakers remains unreviewed.

| Cue or system | Score | Reason |
|---|---|---|
| Menu | 2 | The chain, low impacts and distant horns give the convoy an audible entrance. |
| Select and invalid choice | 3 | Adequate mechanical clicks with little character across repeated purchases. |
| Build | 2 | The air release and latches match the two-stage animation. |
| Upgrade | 2 | A rising hoist has a distinct ending separate from construction. |
| Sell | 3 | A descending release is predictable confirmation. |
| Salvage payout | 2 | The uneven metal tray pattern suits the object collected. |
| Crossing increment | 3 | A second reward-like tick risks implying money already reached the ledger. |
| Hook and tow | 2 | The timed ratchet can stop with an interrupted hook. Simultaneous attempts share a warning voice. |
| Drop and crush | 3 | The different metal impacts help, but can overlap with ordinary destruction. |
| Theft | 3 | A generically falling cue for a comparatively rare result. |
| Jam and shunt | 3 | Useful at first. Similar horn events can become background noise in the late waves. |
| Boss warning | 2 | Paired pulses track the windup and follow the simulation speed. |
| Ram and plate impact | 3 | Useful differentiation in isolation. The callbacks compete with repeated nearby impacts. |
| Spillway | 2 | The extended splash is a distinct change from the otherwise metallic score. |
| Ratchet | 3 | Short enough for rapid playback, but repetitive by design. |
| Spark gap | 3 | Electrical sweeps communicate the class without much specificity. |
| Stovepipe | 2 | A low decay has a useful relationship to the recoil and camera kick. |
| Tow hook | 2 | The chain rhythm distinguishes it from the more frequent short impacts. |
| Burning glass | 3 | A repeated hiss is likely to fatigue the ear in a sustained lock. |
| Destroy | 2 | Staggered glass and metal impacts continue after the first strike. |
| Water loss | 3 | The pitch drop carries the warning, but may be confused with theft. |
| Wave signal and clear | 2 | The freight horn identifies a convoy and the latch closes it. |
| Victory and defeat | 3 | The returning horn is consistent. The ending cues alone cannot carry the result panels. |
| Voice management and mute | 3 | Reserved feedback channels are sensible engineering. Only one active hook gets its own continuous voice. |
