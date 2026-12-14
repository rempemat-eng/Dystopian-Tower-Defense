# Dustline | Cold review

**Overall 3/5.** I would remember the emergency lighting in the harbour, a Picker reversing my decision to leave a wreck, and the first time a Tender went around the queue. I would also learn the timetable by the third stop. The game has a visual identity worth keeping. The repetition and the difficulty of diagnosing a bad run are what put it behind the strongest premium tower defence games.

This is an independent desk review of the incoming **2b06f5a** build. I examined its game captures, read the player-facing screens, followed the input and simulation code and checked the 120-run matrix. I did not consult its previous ratings. The audio assessment covers the arrangements, timing and mixer logic. I did no listening test or human playtest on a Mac. These scores describe what a player might perceive, regardless of how an asset was made. They are frozen before fixes so the same reviewer cannot quietly promote a feature for receiving a patch.

**Scale** · 1 distinctive craft · 2 deliberate, minor compromises · 3 ordinary or visibly rough · 4 conspicuously unfinished or formulaic · 5 placeholder or unusable.

## Ten things most likely to break the illusion

| Rank | What a new player could notice | Why it matters and what to change |
|---|---|---|
| 1 | **The fourth Glider debut.** On every road the first Glider appears in wave 4. Every high route starts in wave 8. Every finale occupies wave 10. | The geography promises more surprise than the dispatch schedule delivers. Keep the road rules stable, smooth the late pressure and make the changing route clear before launch. A fresh cadence would need separate replay testing. |
| 2 | **Four bosses, one Drought exam.** At every stop the same two-second spill check threatens 36 plates and an eight-second rush. At 2× the reaction window is one real second. | A player can learn to wait for a generic alarm and miss the local machine entirely. Make the first warning and its consequence unambiguous on all four boss portraits. The repeated opening remains a design weakness. |
| 3 | **A quiz on information the board hides.** At the Works the boss says FLOOD IN while the clock says TIDE and the nearest banks say DRY, WET and RISE. The pump card introduces a “pocket”. | In the Gate tug capture three countdowns compete with the one that matters. Give the urgent event one home, reserve detailed timings for aiming and use “bank” throughout. |
| 4 | **A rehearsal can remove the climax.** Across six Standard Pass clears, 29 leaks occurred in wave 9 and zero in wave 10. Every passive Cut build won Relief, against two of four at the Pass. | A late boss should test the defence that survived the previous wave. Check leaks by wave, tighten the Cut's Relief setting and verify the price of a blind Stovepipe position. |
| 5 | **Thirty-two clicks packaged as a challenge.** Air, Glass and Plate already made 34, 35 and 34 personal pickups in regular Standard Pass clears. | The challenge takes away both ways of reducing this chore. Put the quota and progress together and explain when to enable the crew in ordinary runs. A counter alone cannot improve the underlying task. |
| 6 | **An optional goal can be dead for minutes.** A single flatbed rebuild or escaped Tender spoils a star. The results page identifies the miss long after the incident. | Show the local goal on pause, including what has already escaped or been rebuilt. In these Standard replays the four stops produced 2, 3, 0 and 0 three-star finishes out of six clears each. That warrants a human check, especially on the last two. |
| 7 | **The first lesson sells the same answer twice.** The Pass and Works both say “Pick Stovepipe below or choose another tower.” Stovepipe can fire across obstructions without paying for placement. | Teach the first bend through its packed turns. Point out a specific flooded crossing at the Works. Match the range preview, upgrade text and guide to what a blocked shot costs. |
| 8 | **The words sometimes overpromise.** The Salt drill says “A working flatbed blocks all pickups.” Its reservation belongs to just one wreck. Three local boss hints also take precedence over the Drought warning. | Tell the player which load is locked. Check the active difficulty before returning a machine's usual tooltip. These are cheap fixes with a disproportionate effect on trust. |
| 9 | **The campaign can feel like four isolated contracts.** All stops open immediately and one regular Works clear triggers the harbour sequence. The title truck and Pass signs say 04 while the route and closing valve call the Pass 01. | Preserve the freedom to travel. Give a clearer sense of where the line begins and ends, align the numbers and label cross-mode records. The best emotional material is concentrated in the final seconds. |
| 10 | **The game asks for precision while performance is unproven.** A short hook, an aiming reticle and a crowded road all need predictable response. The Linux software timings cannot establish that on either Mac architecture. | Keep the HUD and warning positions stable as quality falls. Check input and frame pacing at 2× on actual Retina hardware. Record the chip, display, tier, wave and long frames alongside the average. |

### Reading the evidence

These are **script outcomes**. The active driver checks the road four times a simulated second, can aim a spill at exact coordinates and uses the first available crane lift or flooded pass. Standard starts with the road crew off. The personal pickup counts above use Pass saves minus reels and crew. There is no crane at the Pass. None of the 72 active runs recorded a theft. The 18 active Salt runs recorded 57 rebuilds. That gap is a good reason to watch an unfamiliar player try both counters before declaring them equally legible. One failed star in a replay says little about what an expert could achieve.

The frozen [run ledger](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/2b06f5a/review/Runs.csv) and [wave ledger](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/2b06f5a/review/Waves.csv) contain the figures for this review. Count the two bonus objectives separately. A three-star run needs a win, the listed reserve and its own local goal together. The Cut checks only wave 10 leaks. The Works checks Tender leaks throughout the run.

## Whole-game scorecard

### World, pacing and progression

| Area | Score | Critical read |
|---|---:|---|
| Water main, liveries and premise | 2 | The valve on a radiator, a grate and a working main carries the idea with very little prose. The destination takes too long to acquire human stakes. |
| Deadwater Pass | 2 | The reservoir and eastern depot orient the road. The repeated deep bends encourage the same coverage trick. |
| Limekiln Cut | 1 | Two grades, one bright weighbridge and white dust make a traffic problem visible in the landscape. |
| Salt Exchange | 1 | Pink pans and seven numbered islands communicate the land constraint before the player touches a card. |
| Low Tide Works | 2 | Green water beside a wet service road makes passing lanes credible. A wet shoulder and a Spillway pool take a second look to distinguish. |
| Scenery and industrial motion | 2 | Heat, quarry belts, the lifting hook and moving light give a reason to look beyond the road. Repeated fences and hard edges show at the perimeter. |
| Road layout and placement | 2 | Free sites versus scarce concrete pads make planning genuinely different. The cost of placing behind machinery needs a clearer preview. |
| Wave names and direction | 3 | “Sun in the cab” is evocative. “High wire”, “Mirror light” and “Storm petrels” all introduce air traffic on the same beat. |
| Campaign arc | 3 | The illustrated route suggests an accumulating journey. The only mandatory link between two clears is the player's choice to follow it. |
| Relief | 3 | Crew, free water and a longer rescue window are good teaching aids. The passive Cut results undermine the order of difficulty. |
| Standard | 3 | Distinct winning layouts exist. A long safe stretch and a wave-nine spike make pressure uneven. |
| Drought | 4 | Escort spacing changes how long a wreck is safe. The repeated high-stakes boss check overwhelms that subtler lesson. |
| Stars and records | 3 | Different local goals help. Best water, best stars and hardest clear can all come from different runs. |
| Pass challenge | 4 | A manual quota rewards repetition, especially for a player already collecting almost everything. |
| Cut challenge | 3 | Locking the fan shifts the value of short sight lines, but removes a satisfying adjustment between waves. |
| Exchange challenge | 2 | Closing pad 02 forces a new opening with the existing kit. The effect is immediately visible. |
| Works challenge | 3 | A missing pump gives the tide more authority. It also removes the player's best response to the map's own surprise. |
| Workshop and unlocks | 2 | One swappable fitting is an understandable constraint. Unlocks encourage revisiting easier roads. |
| Stock | 3 | Its card asks a first-time player to understand Sorting tray before they have fitted a Tow hook. |
| Wide spill | 2 | A wider, shorter wash poses a clear question about bend geometry. |
| Safety cable | 3 | Its value depends on a particular level-three refit and trading away prepaid crossings. Easy to equip for no benefit. |
| Backflush | 2 | Double duration against two precious water is a legible wager. |
| Quick winch | 2 | The reduced payout leaves a reason to intervene on valuable wrecks. |
| Reserve tank | 3 | One discount trades against later repairs. The main decision often comes down to arithmetic at the result threshold. |

### Traffic, salvage and equipment

| Area | Score | Critical read |
|---|---:|---|
| Convoy spacing and overtaking | 1 | A short gap between a Bowser and a Picker changes a whole exchange. Different chassis can use the same road differently. |
| Slows, shunts and heat | 3 | A finite delay budget makes sense. Reading remaining resistance on several tiny vehicles at once is demanding. |
| Wreck value and crush | 1 | A useful obstruction gains value while the thing that can ruin it is visibly coming down the road. |
| Hooks, towing and rescue | 2 | The line between two moving objects explains ownership well. At double speed an unfamiliar player gets little thinking time. |
| Crew and automatic reels | 3 | Distinguishing three clear seconds from a local 2.25-second cable needs more than the labels CREW and REEL. |
| Spillway and grates | 1 | Spending the resource under attack to save a load, hold a queue or interrupt a warning binds three systems together. |
| Crosswind fan | 2 | A single bearing can cover the merge or a useful approach. The guide strongly nudges the same merge solution. |
| Yard crane | 2 | A guaranteed full payout versus keeping the jam is an excellent trade. A script can still do well by grabbing the first legal load. |
| Sump pump and tide | 2 | Drying one bank while the tide moves elsewhere is a strong local decision. Multiple timers make prediction harder. |
| Scrap, sales and marks | 2 | A wreck can buy a meaningful fraction of a refit. Knowing how much an individual mark earned is harder. |
| Depot repair | 3 | Rising prices create a real trade with upgrades, but waiting to buy water near the bell can feel like buying a star. |
| Target priorities | 3 | Specialty rules and existing locks can overrule the visible selection. “First” needs a qualification for several towers. |
| Runner | 2 | The shoulder sprint gives a tiny silhouette a distinct use. It can vanish among larger bodies. |
| Buggy | 3 | Its brake chute is a good idea hidden inside the first jam from wave three onward. Before then it is basic traffic. |
| Bowser | 1 | The same recognisable vehicle creates the wreck you want and crushes the one ahead. |
| Picker | 2 | Cable timing and stolen cargo give the purple rig purpose. Recovery is much easier for the script than its presentation suggests. |
| Glider | 3 | The high shortcut rewards checking coverage, though its campaign timetable is conspicuously regular. |
| Auger | 2 | The striped ground makes a disappearing target predictable. Distinguishing reveal from resurfacing needs close attention. |
| Lime tipper | 2 | Its chalk cloud explains missed long shots. The exact three-metre cutoff remains hard to judge. |
| Recovery flatbed | 2 | Returning a Buggy in the same queue slot is a good physical payoff. The scope of the pickup lock is poorly described. |
| Amphibious tender | 1 | The floats, visible detour and wait for a re-entry gap sell the local rule without a separate movement chart. |
| Toll collector | 2 | Re-armouring from a wreck brings the first road's salvage decision back at the finish. |
| Kiln rake | 2 | Twin stacks and chalk across both grades read well. Earlier fan placement can do much of the work. |
| Rail jack | 1 | Its claim on an actual valuable load makes the player's crane and the enemy's lifting gear direct rivals. |
| Gate tug | 2 | A winch that opens all gates belongs here. High tide can hide how much the machine changed. |

### Towers, branches and level-three payoffs

| Tower or path | Score | Critical read |
|---|---:|---|
| Ratchet | 3 | A clear starter and familiar fast shooter. Its signature only arrives after refitting. |
| Redline → Double clutch | 3 | An extra hit on every fourth shot has a good name and little presence in a busy queue. |
| Sky dish → Downwash | 2 | Air kills damaging the road below reward finding crossings between two routes. |
| Spark gap | 2 | The bright posts stand apart and the queue shows the effect of the slow. |
| Twin posts → Bus bar | 3 | A third jump is useful but too close to the second jump to feel like a finale. |
| Cold start → Black ice | 2 | A jam becomes the condition for spreading the slow. The player can plan around that. |
| Stovepipe | 3 | The barrel reads immediately. Blast, buried hits and free fire across machinery made too many placements forgiving. |
| Bell mouth → Rumble strip | 2 | A wider blast that helps hold the next shot's targets rewards shaping a pack. |
| Peep sight → Core drill | 2 | A direct-hit trade that later opens buried targets to neighbours has a real support use. |
| Tow hook | 2 | Its orange rig and reeling cable are strong. Combining marks, slows and income on one card makes “Mark” undersell it. |
| Parts bin → Sorting tray | 3 | The extra value is useful. “Two passes prepaid” requires knowing the first two steps of the wreck pricing formula. |
| Vice grip → Cable shear | 1 | Cutting the opposing winch is a memorable solution to a problem the player has already handled by hand. |
| Burning glass | 2 | The sustained beam explains the lock. An interrupted ramp is harder to read than a missed shot. |
| Petal array → Split lens | 2 | Holding the same target to earn a fork rewards keeping a long view. |
| First light → Flashbulb | 3 | Separate air and ground multipliers, a first-hit slow and a second Glider make a difficult card to evaluate quickly. |
| Axle counter | 1 | A piece of railway equipment makes the player think in arrivals instead of seconds. The restricted pad supply gives the count consequences. |
| Double treadle → Weigh ticket | 2 | Heavy vehicles tripping the counter twice fits the machine. Plate stripping has a narrow window of value. |
| Return line → Track circuit | 2 | Sending the pulse back along the queue is a good spatial trick. The buried exception is another rule to remember. |

### Screens, motion, sound and delivery

| Area | Score | Critical read |
|---|---:|---|
| Title and first dispatch | 2 | The close-up cab and sunset make an effective invitation. The route number competes with the starting location. |
| Lessons | 3 | Safe rehearsals let players try risky actions. Repeated opening copy and a misplaced absolute in the Salt exercise weaken confidence. |
| Route illustration | 1 | The pipeline crosses four distinct times of day and also acts as the selector. |
| Route controls | 3 | A dense row of abbreviations and three equally gold goal icons can make the difference between objectives and earned stars unclear. |
| Workshop screen | 2 | Individual part drawings carry a lot of personality. At small scales the card copy carries too much of the decision. |
| Main HUD and local tools | 4 | The Works uses several competing corners and assumes a first-time player knows what a crew does. |
| Forecast and warnings | 3 | Portrait counts are useful, but a receding number tells little about the order of arrivals. Several clocks can compete. |
| Build and upgrade dock | 3 | Large distinct silhouettes help. Assessing two paths and the next refit requires reading densely set small text. |
| Quick help and field guide | 2 | Before-and-after models and operation tips earn their space. Comparing base guide values with current wave health takes care. |
| Ledger | 2 | Separate losses help identify a problem with the salvage plan. The main way in is clicking an apparently passive counter. |
| Pause, settings and checkpoint | 3 | The pause copy explains rollback. One slot and returning to the title to switch contexts feel restrictive. |
| Results and best tower | 3 | Support contributes to the award. The last leak and a points total are weak explanations of a failed defence. |
| Typography and control hints | 3 | Barlow looks right on a tank plate. Repeated slashes, compressed capitals and tiny labels flatten the hierarchy on secondary panels. |
| Vehicle and tower models | 2 | Colour and silhouette survive the change of palette. Small roof fittings are easier to appreciate in the guide than on the road. |
| Firing, impacts and debris | 3 | Recoil gives the big blast weight. Overlapping flashes, floating scrap and hit marks still compete with warnings. |
| Build, advance and upgrade animation | 3 | The upgraded equipment is clearer than the short transition into it. Wave introductions add another moving strip over traffic. |
| Weather and ambient effects | 2 | Each site has a recognisable atmosphere. Rain and airborne dust must remain subordinate to active ground effects. |
| Music | 2 | Paired arrangements share a clock. Distinct meters and the return of the pump motif are thoughtful. The 96–108 second loops recur often over a full stop. |
| Foley and alarms | 3 | Priority and ducking are sensible. Synthesised hits share a limited palette, and two urgent events can still leave the second one inaudible. |
| Harbour sequence and credits | 1 | “Which light?” gives the final wide shot a reason to exist. The credits let the harbour stay on screen. |
| Accessibility and scale | 3 | Marker alternatives and scaling help. Compact text and hover-dependent details still ask a lot of a trackpad user. |
| Runtime and Mac readiness | 4 | Both architectures are packaged. Neither an export check nor a Linux software capture demonstrates smooth Mac input, audio or rendering. |

**Release judgement.** Protect the industrial silhouettes, road interactions and ending. Prioritise the places where copy teaches the wrong rule, the places where the player cannot see a goal slipping away and the places where short timings outrun the hardware. I would keep the repetition, manual challenge and unanswered Mac questions visible in the release notes even after a clean automated run.

## RC1 response to the ten concerns

The 89 scores above describe the incoming build. They stay on the record. The 12 ones, 40 twos, 33 threes and four fours add up to a game with a distinctive setting and visible rough edges. Here is the disposition of each concern after testing.

| Rank | What changed for RC1 | What a player can still notice |
|---|---|---|
| 1 | Late convoys were redistributed and incoming health now climbs each wave in all twelve combinations. | Air debuts and high routes still share a timetable. A health curve cannot replace a varied introduction. |
| 2 | The opening Drought warning gets the centre strip and states the plate cost. The vehicle notes explain the first response before local tactics. | The same reaction still works four times. At double speed the opening is tough on a trackpad. |
| 3 | One equipment strip, one deadline and numbered bank indicators. Inspect a bank for its timing. | The last map still needs several seconds of attention to read pump state, flooding and traffic together. |
| 4 | The Pass and Salt have heavier final trains. Quarry assistance tapers. Firing over cover halves blast radius. | Pass and Cut remain vulnerable to rehearsed boss play. The penultimate train causes more leaks in the scripted clears. |
| 5 | The pickup count takes the crew slot during the hand-only challenge. The normal crew control is visible from wave one. | Thirty-two separate pickups can still feel like work. The quota is unchanged. |
| 6 | Pause now reports the local objective and the water goal. A failed objective remains visible. | There is no play-by-play review of the moment the star was lost. |
| 7 | The Works teaches a second Ratchet that covers the banks. Stripes show where a Stovepipe loses blast area. | Most lessons still show one solution. |
| 8 | The guide and drill identify the flatbed’s reserved load. The Works uses “bank” throughout player instructions. | Short hover explanations can still be missed on a busy road. |
| 9 | The Pass signs now read 01. The route marks records across modes and offers direct Continue. | Players can still jump to the last stop and see the ending on their first clear. |
| 10 | Three tested quality levels, sustained-load fallback, retained scenery and bounded effects lower the rendering cost. | Actual frame pacing, input and audio on Intel and Apple silicon Macs remain unverified. |
