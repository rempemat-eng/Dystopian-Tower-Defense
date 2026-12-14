# Dustline 0.3 · Deadwater Pass

**The best decision on the map is whether to cash in a wreck.** A Bowser has overturned on the bend. Its wreck is worth 24 scrap now. Leave it in the road and it bunches the convoy up for a Stovepipe. Every ground vehicle that crosses adds 4, up to 44. A purple Picker can take the lot. An eight-second timeout or the end of the wave pays only 12. Sometimes the right move is to take the money immediately and finish a tower downstream.

This was the one signature change proposed and implemented this round. It rewards reading traffic and knowing when a delayed payout buys more than another few seconds of control. There is one map. Its freight road is fixed from the entrance flags to the water depot. All switches, route controls and route incentives are gone.

![Wave ten in the exported game, with the Toll collector in the first bend](review/Convoy.png)

## What changed

- The first bowl gives long coverage, the reservoir cuts out valuable building space and the final hairpin rewards a second line of defense. Place towers anywhere with clearance. Preview the actual projected radius before buying.
- Five towers have two mutually exclusive refits each. Each path can be overhauled once more. The workshop shows the installed model, projected fittings, damage, cadence, range, price and resale value. Hover a refit for the range change on the ground.
- The field guide names all seven vehicles. Hover each convoy portrait for its count, health this wave, water cost and behavior. The lineup shows totals for the wave. The lower right counter tracks how many remain.
- The scrap ledger pauses play and separates bounties, marks, salvage, road bonuses, sales and spending. Tow hook marks now pay 2 or 4. Repeated marks cannot multiply the payout. The first nine clears pay 50 each. Selling returns 65% of the investment rounded down.
- The main menu stages the convoy at sunset. The in-game title has been removed. The top rail shrank from 62 to 48 pixels and the bottom dock starts at row 632. One Barlow Condensed family covers the title, labels and numbers.
- One orthographic battlefield combines painted 3D models, a restrained pixel grid, small surface marks and screen-space effects aligned with the camera. The field guide and workshop use portraits rendered from those same models.
- The hoist, return strokes, suspension, hit flashes, breakups, salvage ring, wave signal and purchase sounds have separate timing. No second map or additional campaign layer was started.

## Build evidence

| Check | Result |
|---|---|
| Simulation | 121 checks passed for placement, timing, targeting, upgrades, wrecks, wins and losses |
| Campaign stress | 112 checks passed for purchases, refunds, locks, movement, shot reach and event balances |
| Scene and input | 57 checks passed using the playable scene, including mouse, drag, keyboard, stacked wrecks and all branch models |
| Sound | 152 checks passed for generated cues and playback behavior |
| Total | **442 passed, 0 failed** plus a 90-frame startup check |
| Rendered playthrough | Replayed ten waves through the actual controls without overdrive or manual salvage, winning with 13 of 20 water |
| Active playthrough | Mixed defense using timed overdrive and salvage cleared 193 vehicles in 324 simulated seconds at 1×, with 20 water. The longest wave lasted 44.6 s. Peak traffic was 21 vehicles. |
| macOS | Godot 4.7.2 universal ZIP passed integrity, executable bit, Retina flag, license, resource seal and ad hoc signature checks on both architectures |
| Exported game pack | Started for 90 headless frames, then completed the rendered playthrough on Linux. All four images in this review come from that pack. |

The active run started with 160 scrap. Bounties added 1,027, marks 642, wrecks 404 and clear bonuses 450. Spending was 2,125, leaving 558. The script stopped buying after its order list ran out. That surplus is a useful balance warning.

Run `bash test/check.sh` with Godot on PATH. The repository includes [Mac build and verification instructions](tools/README.md). The reviewed macOS ZIP has SHA-256 `684d3ed0d9c32c9b8a70e18eadd00c9609ca2749116f0cde69f31898bfa75f81`.

## Findings and fixes

| Finding | What changed |
|---|---|
| Attacks could reach vehicles outside the playable view | A common visibility check now covers primary, blast and chain targets. |
| A chain appeared to jump from the tower again | The next target is measured from the first vehicle, within 3 m. The visual starts there too. |
| Air priority and beam locks could be misleading | Sky dish prioritizes reachable Gliders. Burning glass keeps a valid lock and drops it when the target leaves reach. |
| Upgrade descriptions blurred opening, peak and splash values | The panel reads the simulation snapshot. Direct bonus damage and heat peaks have separate values. |
| Upgrading could change remaining reload progress | A refit preserves the fraction of the current firing cycle. |
| Short strong slows could erase longer weak ones | Independent expirations restore the weaker effect for its remaining time. Only the strongest active slow applies. |
| Stacked Cold start could stretch the final wave to 131.2 s | Ground speed reduction fell from 75% to 65%. Tower progression now varies by role. A defense relying entirely on that path lost on wave six in the retest. |
| A rejected drag could spend on an older card | Release only deploys a successfully selected card. Invalid sites and purchases leave the balance untouched. |
| A hidden shortcut could buy the third level | The alternate key only works when the path choice is on screen. |
| Overlapping wrecks could take the wrong payout | Hit tests follow the front-to-back order. The underlying wreck is still collectible. |
| A wreck could obscure the placement prompt | Hovering the badge now explains the cash value and timeout, and suppresses the build preview. |
| Mark income crowded out other rewards | Parts bin pays 4 instead of 5. The ledger separates marks from kills, including on Bowsers. |
| A test could pass despite a Godot script error | The runner checks error output and each suite’s completion line as well as the process exit code. |

Additional checks covered non-decreasing travel, ground spacing, full wave resolution, exactly-once salvage, theft, cap, expiry, and settlement on the last kill. No permanent blockage or repeatable sale profit appeared in the tested runs.

## What still feels weak

**The early economy is forgiving once you know the first bend.** In a separate test that kept the starter and invested only in First light towers, the depot held with 17 water. Twin posts alone kept 5. An all-blast expansion lost on wave nine, when Gliders overwhelmed the starter. These results show useful differences between builds, but First light covers too many situations for its price. The mixed defense also had room to spare. These are scripted runs, not independent human difficulty testing.

**A dense convoy can hide details.** A badge can conceal part of the vehicle directly below it. Two wrecks at the same point can be collected in order, but the lower payout stays hidden until the upper one is gone. The two narrower upgrade cards use small type. In motion the bikes bank and the bodies pitch, while tyres remain part of the body mesh.

**The Mac build needs a native playtest.** The app declares macOS 13 or newer on Apple Silicon and macOS 11 or newer on Intel. It is ad hoc signed and has no Apple notarization, so Gatekeeper may block launch. These checks ran on Linux with Godot Compatibility and software OpenGL. They cannot establish native frame pacing, trackpad feel, Retina readability or thermal behavior. The synthesized sound mix was checked programmatically and has not been auditioned on speakers.

## Screens from the exported game

### Main menu

![The water convoy under a sunset, with the title and field guide](review/Menu.png)

### Upgrade panel

![Wave nine, choosing Bell mouth or Peep sight on a Stovepipe](review/Upgrade.png)

### Wreck and salvage

![Wave seven, a fresh 24-scrap wreck just ahead of the causeway](review/Salvage.png)

## Design and AI-slop audit

These are my subjective ratings of the result. **1** feels individually authored, **2** uses a familiar idea with a specific job here, **3** feels interchangeable, **4** feels ornamental or distracting, and **5** is generic filler. The scores judge design and execution. Sound scores reflect cue construction and timing, with listening still outstanding. The tables cover 132 features and assets after revisions.

### Cuts and revisions

| Earlier problem | Earlier score | Disposition |
|---|---|---|
| Changing routes during combat | 4 | Cut the mechanic, hidden state and associated rewards. |
| Oversized in-game branding | 4 | Cut the logo and title from play. The name lives on the title screen. |
| Separate stencil display face | 3 | Removed it and the unused font assets. The title uses the heavy weight of the HUD family. |
| Shared upgrade multipliers | 3 | Replaced the universal curve with explicit damage, cadence and range progressions for each tower. |
| Generic upgrade names and near-identical previews | 3 | Renamed the fittings and rendered both specialist and overhaul models on the cards. |
| Undifferentiated impact and transaction sounds | 3 | Rebuilt the cues around distinct mechanical actions and protected UI voices from combat. |
| Uniform road surface and incidental scatter | 3 | Reworked the crossing, brake marks, cliffs, station and reservoir infrastructure around the driving line. |

### Towers, specialist fittings and final overhauls

| Feature or asset | Score | Reason |
|---|---|---|
| Ratchet, stock model | 2 | The low, square profile and fast cadence make a legible starter, though the basic role is conventional. |
| Ratchet · Redline | 2 | Paired cooling fins and racing stripes signal a 25% cadence advantage over the other path. |
| Ratchet · Sky dish | 1 | A pale dish explains the extended reach, air priority and doubled Glider hit before the text does. |
| Ratchet · level 3 | 2 | The larger body retains either fitting and pushes cadence to 6.25 or 5 shots per second. |
| Spark gap, stock model | 2 | The bright blue coil previews the slow that the vehicle’s health bar then confirms. |
| Spark gap · Twin posts | 1 | Two copper terminals repeat the visual rhythm of the jump between queued vehicles. |
| Spark gap · Cold start | 2 | A crystal crown signals the stronger slowdown. Consecutive hits can still drag the pace. |
| Spark gap · level 3 | 2 | The taller assembly improves coverage and keeps the choice between one sticky target and two weaker slows. |
| Stovepipe, stock model | 1 | The broad glowing mouth maps cleanly to a ground blast that catches buried Augers and misses Gliders. |
| Stovepipe · Bell mouth | 1 | The flared lip mirrors the radius increase from 2.4 to 3.6 m. |
| Stovepipe · Peep sight | 2 | A raised sight picks out the direct-hit role, although it is tiny at normal zoom. |
| Stovepipe · level 3 | 2 | The heavier model emphasizes a 132-point blast or 264-point direct hit with only a small cadence gain. |
| Tow hook, stock model | 1 | Marking new vehicles instead of tunnelling into the leader connects attack selection to the salvage economy. |
| Tow hook · Parts bin | 1 | Its loose metal hopper raises the mark to 4 scrap, including on a tanker without a normal bounty. |
| Tow hook · Vice grip | 2 | Pincers keep a target in the queue longer while giving up the improved mark. |
| Tow hook · level 3 | 2 | The 5.1 m reach and faster marking open a second bend without increasing payout per victim. |
| Burning glass, stock model | 1 | A sun reflector that builds heat rewards long sight lines across a bend. |
| Burning glass · Petal array | 1 | Added collector petals express the higher 5× ceiling for sustained contact. |
| Burning glass · First light | 2 | Folding panels give an immediate 2× hit. This path is still an unusually safe investment. |
| Burning glass · level 3 | 2 | Its 5.5 m reach matters because a broken lock loses the accumulated heat. |

### Convoy

| Vehicle and model | Score | Reason |
|---|---|---|
| Runner | 2 | A tiny banking bike makes the speed difference visible as soon as a jam clears. |
| Buggy | 2 | The short red chassis fills the gap between bike and tanker. Its job is straightforward pressure. |
| Bowser | 1 | The ochre tank, zero ordinary bounty and overturned wreck tie appearance, combat and income together. |
| Picker | 1 | Purple paint gives a warning that the next vehicle can steal the wreck you are waiting on. |
| Glider | 1 | Its fabric wing sails over a jam and makes the limitation of a blast-heavy build easy to see. |
| Auger | 1 | A segmented acid-green body sinks into the road on a cycle, leaving a window for ground blasts. |
| Toll collector | 2 | The skull-plated truck from the menu returns as a one-crossing loss threat. Its movement is still simple. |

### Mechanics and waves

| System | Score | Reason |
|---|---|---|
| Fixed freight road | 1 | The three unequal turns present different amounts of usable firing ground on each side. |
| Free placement | 2 | Continuous placement rewards small adjustments near the bends. Scenery clearance can be hard to judge until the ghost appears. |
| Placement ghost and range | 2 | The projected ellipse uses the same ground scale as combat and shows the potential upgrade radius. |
| Ground queues | 1 | A slow Bowser physically changes the value of the blast tower behind it. |
| Lead targeting and specialist priorities | 2 | Air, heat and marking exceptions serve distinct roles and respect visibility and reach. |
| Slow overlap and expiry | 2 | The strongest effect wins without erasing the remaining duration of another tower’s work. |
| Heat lock | 1 | A long curve becomes a resource when sustained contact compounds damage. |
| Manual wreck salvage | 1 | Cash now, a larger payout later and a temporary road jam are competing uses for one object. |
| Traffic stripping | 1 | A visible crossing adds four once, making the risk legible without another meter. |
| Wreck expiry and cleanup | 2 | Twelve scrap softens a missed click and every wave starts with a clear road. |
| Theft | 1 | The Picker changes the correct collection time even if it never reaches the depot. |
| Marks | 1 | Marking before another tower finishes a target turns a support position into an income decision. |
| Bounties and clear pay | 2 | Small per-vehicle income funds emergency placements while a predictable 50 supports planning. |
| Prices, sales and refunds | 2 | Individual prices separate quick purchases from long investments. Selling recovers enough to reposition at a real cost. |
| Branch choice and overhaul | 2 | A visible irreversible choice has a clear opportunity cost. The final step is deliberately simpler. |
| Overdrive | 2 | A single five-second burst is familiar, but timing it for a queue or a Glider pack changes the outcome. |
| Water and failure | 2 | Different leak penalties justify prioritizing a heavy convoy over a few small leaks. |
| Wave 1 | 2 | Two short Buggy-led groups teach the first bend without a special rule. |
| Wave 2 | 1 | The first tanker gives the player a chance to learn wreck timing before theft appears. |
| Wave 3 | 1 | A Picker follows each tanker, challenging the habit formed in wave two. |
| Wave 4 | 2 | Gliders interrupt the ground queue and expose an all-blast opening. |
| Wave 5 | 2 | A leading Auger makes underground coverage matter before the mixed groups arrive. |
| Wave 6 | 2 | Back-to-back Pickers punish unattended wrecks as air and buried targets compete. |
| Wave 7 | 2 | A light opening gives way to multiple tanker groups. Holding the burst becomes tempting. |
| Wave 8 | 1 | Two opening Bowsers create an immediate choice between overlapping road jams and income. |
| Wave 9 | 1 | Seven Gliders split across the wave test whether the defense can cover a second air rush. |
| Wave 10 | 1 | The Toll collector arrives inside a moving column. Saving the burst for it leaves the opening exposed. |
| Speed, pause and focus loss | 2 | Double speed shortens cleanup and losing focus during a convoy protects the run. |

### Map, scenery and visual treatment

| Asset | Score | Reason |
|---|---|---|
| Deadwater Pass composition | 1 | The reservoir, station and depot give the road a destination and deliberately unequal pockets of usable ground. |
| Asphalt, shoulders and markings | 1 | Brake wear, worn paint and broken edges follow the curvature of the road. |
| Riveted causeway | 1 | Seams and hazard bars turn the straight beside the water into a recognizable landmark. |
| Sand, grit, cacti and cliff strata | 2 | Layered rims define the edges while the open interior stays readable. Repeated plant silhouettes remain visible. |
| Reservoir and connected pipe | 1 | The only pool of turquoise makes the protected resource clear at a glance. |
| Buoy and ripples | 2 | A slight bob and short highlights provide movement where no convoy crosses. |
| Red valve assembly | 1 | The wheel and intake give the reservoir a working edge and explain a blocked building site. |
| Weigh station 04 and rail yard | 1 | The hand-built enamel number, short rails and booth fix the lower edge in memory. |
| Stranded vehicle and scrap | 2 | A tipped blue shell sets the history of the first bend apart from active gold wrecks. |
| Pump jack | 2 | Its long moving beam frames the first turn without occupying the center of play. |
| Boiler | 2 | Heat and sparks tie the upper ridge to the industrial palette. |
| Derrick | 2 | The angled framework breaks the skyline between the boiler and mill. |
| Windmill | 2 | The turning silhouette anchors the far end and returns in the menu at a larger scale. |
| Utility poles and lines | 2 | A receding row draws the eye from the final bend to the depot. |
| Skull flags and entry chevrons | 2 | A repeated convoy emblem identifies the entrance without floating instructions. |
| Water depot and finish marker | 1 | The painted droplet echoes the water counter while the flag reads as a finish line. |
| Live wreck model and timer | 2 | The upended tanker and countdown are readable individually. A second badge can hide under the first. |
| Sunset composition | 1 | The glider, rotor, sun and lead truck share a single roadside camera with room for the title. |
| Pixel treatment and color grade | 2 | Fixed 720-line sampling, fine dithering and dark edges preserve the painted shapes. Wide displays reveal the resolution ceiling. |
| Model portraits | 2 | Actual fittings remain recognizable across the board, guide and workshop. Some silhouettes are small. |
| App icon and winged skull | 2 | The same cutout eyes tie the desktop icon to the flags and title badge. |

### Interface and writing

| Feature | Score | Reason |
|---|---|---|
| Main menu | 1 | The slanted title, warm sunset and single yellow action establish the setting immediately. |
| HUD and resource rail | 2 | The water droplet and scrap nut carry across the board, rail and labels without a persistent logo. |
| Lineup and enemy tooltips | 2 | A compact set of models previews the entire wave. Health, behavior and leak cost are a hover away. |
| Build dock | 2 | Cost and role sit beside each miniature and the same card supports click or drag. |
| Workshop | 1 | Real branch models and matching projections put the trade-off directly beside the selected tower. |
| Ledger | 2 | A paused receipt makes all six flows of scrap reconcilable back to the starting stock. |
| Field guide | 2 | Short mechanical sentences beside each vehicle let the player identify an unfamiliar threat quickly. |
| Pause and settings | 2 | The panel keeps shadow, window and sound controls off the map and preserves campaign context. |
| Victory and defeat | 2 | Remaining water, salvage and marks summarize the run. These screens are less distinctive than the title. |
| Barlow Condensed Medium | 2 | Compact body text keeps two choices on the dock. The smallest line is close to its practical limit. |
| Barlow Condensed Bold | 2 | Costs and counters retain a consistent condensed silhouette alongside the miniature portraits. |
| Barlow Condensed Black | 1 | Custom slant and offset ink layers turn the same family into roadside lettering. |
| Title and place names | 2 | Dustline and Deadwater Pass fit the dry road and contested water without a paragraph of lore. |
| Vehicle, tower and fitting names | 2 | Bowser, Picker, Stovepipe and Bell mouth point to objects or actions. Buggy and Glider favor recognition. |
| Guide copy, prompts and feedback | 2 | Payouts, times and costs replace flavor slogans. Invalid placements explain what occupies the site. |

### Animation and combat effects

| Animation or effect | Score | Reason |
|---|---|---|
| Construction | 1 | The plinth seats before the upper assembly rises and settles. |
| Upgrade | 2 | A short lift and warm pulse announce the new silhouette while preserving aim. |
| Sale | 2 | A disappearing base and a positive scrap label distinguish a refund from a purchase. |
| Tracking and return strokes | 2 | Each head tracks the next legal target and recoils on its own axis. |
| Ratchet fire | 2 | A short bright streak and small impact avoid masking rapid follow-up shots. |
| Spark gap discharge | 1 | A jagged two-step connection carries the effect from one vehicle to the next. |
| Stovepipe impact | 2 | A fading arc and projected shock ring communicate ground coverage at the moment damage resolves. |
| Tow hook cable | 1 | Moving links connect the tower to the mark rather than using a generic beam. |
| Burning glass focus | 2 | A hot center and ember edge make the sustained lock traceable through traffic. |
| Hit flash and health bars | 2 | A brief warm flash, blue slow state and mark symbol separate three kinds of information. |
| Breakup and debris | 2 | A bright first impact gives way to smoke and falling fragments. Dense groups can obscure the last sparks. |
| Suspension, banking and dust | 2 | Distance drives pitch and dust so congestion changes the rhythm. The wheels do not spin independently. |
| Glider motion | 2 | Height and banking make passing above a jam legible. |
| Auger dive | 1 | A pitched entry and rise make the temporary targeting rule visible in motion. |
| Salvage smoke, ring and pickup | 1 | A shrinking ring shifts toward warning colors before the value disappears. |
| Floating costs, marks and theft | 2 | Separate labels distinguish earnings, spending and a stolen wreck. Busy bends can still be crowded. |
| Overdrive response | 2 | Rising blue sparks and a draining meter show which five seconds are being doubled. |
| Wave arrival and clear | 2 | A short sliding dispatch gives way to a clear bonus and the next lineup. |
| Ambient movement | 2 | Timed grit, furnace sparks, pump motion and water highlights break stillness without a full-screen overlay. |

### Sound

| Cue | Score | Reason |
|---|---|---|
| Title | 1 | A dragged chain, offbeat low strikes and a distant answering horn belong to the approaching convoy. |
| Select | 2 | A second softer tick suggests a spring returning. |
| Invalid action | 2 | Two low plate taps distinguish a rejection from a normal click. |
| Build | 1 | Air release, a low landing and consecutive latches match the staged lift. |
| Upgrade | 1 | The hoist rises in steps and ends with a longer ringing lock. |
| Sell | 2 | A descending release ends in small metal impacts. |
| Salvage | 1 | Uneven strikes suggest parts spilling into a tray. |
| Passing vehicle | 2 | Three quick descending ticks mark added potential value without playing the collection sound. |
| Theft | 2 | A low falling cue accompanies the lost payout. |
| Overdrive | 1 | Accelerating mechanical clicks lead into a rising flywheel. |
| Ratchet | 2 | A short air pulse and return click leave space for the next cycle. |
| Spark gap | 2 | Two falling tones overlap a clipped electrical hiss. |
| Stovepipe | 2 | A low tail has weight without sustaining through the next volley. |
| Tow hook | 1 | Four declining chain ticks end against a metal plate. |
| Burning glass | 2 | Air noise and a rising tone signal heat. Repetition is the main listening risk. |
| Destroy | 2 | Separate glass ticks and late bounces extend the impact beyond its initial low strike. |
| Water lost | 2 | A drop in pressure and falling horn tie the warning to the depot. |
| Wave start | 1 | Two freight horns arrive slightly apart and repeat as a convoy signal. |
| Wave clear | 2 | A latch and short ringing chord clear space for building. |
| Victory | 2 | The road horn returns in a higher interval with a longer metal decay. |
| Defeat | 2 | The title horn loses pitch and pressure, ending in a final quiet impact. |
| Voice allocation and mute | 2 | Reserving four voices for feedback keeps rapid combat from occupying every slot. Speaker balance remains unverified. |
