# Dustline · Fewer rules to remember

**Design review for Matt · Regional Line 1.6 · No changes authorised by this document**

The best decision in a shift is still whether to bank the wreck or let it hold up the next tanker. Keep decisions like that one. Let the yard handle paperwork, give the same action the same result at every stop and let the road show why a shot failed.

The first column describes the game under review. The verdict and the next step are proposals. **Small** means copy, feedback or a local adjustment. **Medium** means a rule, its display and its tests change together. **Large** means a save conversion, new placement or combat logic, or a balance pass across stops. The cost column includes the design trade-off where one matters.

## Choices for Matt

| Decision | Recommendation | What we would give up |
|---|---|---|
| Who can disappear? | **Simplify** to one stealth enemy, the Covered dray, revealed by Night watch or by close fire. | Distinct reveal tricks. Preserve dust, steam and digging as visible threats. |
| What do specialist posts do away from home? | **Simplify** to one useful everyday job with a stronger result against their preferred target. | Some map-specific exceptions. Keep all 21 crews. |
| Can I buy back a leak? | **Cut** depot repairs and any free reserve pickups. | A late rescue and a scrap sink. Tune the last waves before removing it. |
| How many local tools do I learn? | **Automate** four of seven. Keep the crane, pump and lift brake. | Less fine control at the quarry, canal, mill and ponds. Keep the hazards. |
| What does Tow hook do? | **Simplify** to holding the most valuable cab. | Automatic reeling and its separate payout rules. |
| When do I collect scrap? | **Automate** safe wrecks at wave clear. Click during traffic to guarantee the current price. | Less incentive to click uncontested wrecks. Delay, theft and crushing still matter. |
| How much training? | **Simplify** 126 crew nodes and nine road-action fittings to 21 crew choices and nine fittings. | Less fine tuning and fewer ways to combine tiny bonuses. |
| Where can I build? | **Simplify** to one free-placement rule on visibly safe ground, with narrow foundations at restricted sites. | Perfectly repeatable pad numbers. Preserve the limited space and existing roads. |
| Which hidden rules survive? | **Keep** physical rules. **Cut** invisible exceptions that cannot fit on a crew or vehicle card. | A few clever interactions stop surprising expert players. |

## What a shift asks of the player

| Current mechanic | Verdict and proposed rule | Change cost |
|---|---|---|
| Regional Line and one depot per stop | **Keep** the same loss rule. Stops 1–6 defend water, 7 diesel and 8 heating oil. Zero ends the shift. | Small · keep reserve names and icons consistent through results. |
| Campaign difficulty | **Keep** one authored route with no difficulty picker. The first four stops have ten waves each, the next four have twelve. | Small · retain existing wave orders and old receipts. |
| Campaign stars | **Keep** one for a clear, two with at least 12 left, three with at least 18. Each new star earns two stamps. | Small · state both thresholds on the results card. |
| Challenge after clearing each stop | **Keep** a shorter return visit with one twist, awarding the fourth star and two stamps once. | Small · keep seven waves at stops 1–4 and eight at stops 5–8. |
| Infinite and Keep going | **Keep** one stamp each at 5, 10 and 15 waves held in one run. Keep going carries the remaining stock and posts into Infinite, starting its count at zero. | Small · keep the personal best and pay only newly reached milestones. No extra stars. |
| Quick play and returning to a stop | **Keep** one crew roster, one best result and one route order regardless of how play starts. | Small · preserve locked-stop explanations. |
| First shift, forecast and discovery cards | **Simplify** to one action per lesson, one counter and the amount at risk on each enemy card. | Medium · rewrite the hand-salvage, stealth and equipment lessons together. |
| Wave start, pause, speed, retry and leave | **Keep** player-controlled starts and retry from the wave boundary. | Medium · restore salvage, spent scrap, cooldowns and awards exactly once on retry. |
| Crew issue and loadout | **Keep** three opening crews, up to five slots on stops 1–2 and six thereafter. Unlocked crews travel back. | Small · show which posts can be rebuilt before selling the supplied Ratchet. |
| Training on two paths per crew | **Simplify** to one optional trade-off per crew, for example better aim against aircraft at the expense of road fire. | Large · replace 21 × 6 purchases, refund existing spend and retest every crew with training off and on. |
| Stamps and old awards | **Keep** the best result per stop. Preserve historical paid awards without offering old difficulty modes. | Medium · convert receipts once and cap repeat awards, including old clears with a lower reserve. |
| Training versus field refits | **Keep** permanent stamp choices between stops separate from buying a branch and its final upgrade with scrap in a shift. | Small · show one active training effect above both refits. |
| Nine road-action fittings | **Keep** three refundable options per action. Together with 21 crew choices this gives 30 entries. | Medium · reprice against attainable stamps and prevent old purchases paying twice. |
| Save import, reset training and reset campaign | **Keep** progress, old stamp value, unlocked crews and settings. Reset training separately from deleting progress. | Large · test old receipts, re-import, interrupted writes and refunds. |

### Placement is one decision

| Current option | Strength | Weakness | Verdict and cost |
|---|---|---|---|
| Free placement on clear ground at six stops | Players can overlap ranges, choose an angle and recover from a poor first build. | Fine gaps can look buildable until the post is picked up. | **Keep** the shared preview for every crew. Small · give one reason for a refusal. |
| Numbered foundations at Salt Exchange and Dry Dock 12 | Limited sites make the choice of crew important and are easy to repeat. | A second snap rule changes what a click means. Pads can feel like a puzzle with one answer. | **Simplify** to continuous placement on the existing hardstanding. Large · keep restricted foundations small, check maximum post count, convert saved pad references and retest Pad 02 closed. |
| Spacing, roads, supports, water and sight lines | A post cannot sit on passing traffic or a pier rail. | Clear ground can still give a poor shot. | **Keep** the footprint and shot preview separate. Medium · show blocked arcs before spending. |
| Verge reach and pipe access | Road comb and Blade crew need to reach a lane. Standpipe needs a feed. | Three different failure messages can describe the same bad position. | **Simplify** by drawing the reachable strip or pipe connection while placing. Medium · test every stop and camera tilt. |
| Click or drag to place | Either input can choose the same spot. | A drop over the dock can be mistaken for a purchase. | **Keep** both inputs through one placement check. Small · cancel over controls and charge only on success. |

If Matt prefers fixed pads, use them everywhere. That costs more because six maps would need new foundations, placement previews, saved positions and fresh winning orders. Avoid a third system.

## Money, traffic and combat

| Current mechanic | Verdict and proposed rule | Change cost |
|---|---|---|
| Scrap from kills, wave pay and salvage | **Keep** these three visible sources. Show the next affordable improvement when scrap sits idle. | Small · keep the receipt short. |
| Marks and other extra payouts | **Simplify** by folding routine mark income into the kill reward. | Medium · retune support jobs and the value of fast kills. |
| Buy, upgrade, refit and sell | **Keep** the two visible branches, current resale preview and 65% refund. | Small · show the exact refund before confirming. |
| Repair for one reserve unit from wave 5 | **Cut** the 80, 125 and 180 scrap purchases and the repair shortcut. | Large · removes the way to buy a star back. Replay all eight finales first. |
| Free +1 pickups | **Cut** any separate pickup rule from future designs. The current +1 is the paid repair. A separate road pickup was absent from the live rules reviewed. | Small · remove leftover prompts alongside repairs. |
| Reserve loss, leak cap and boss ram | **Keep** the cap per wave, including the ram. Tell the player how much is still at risk. | Small · show the effective loss after the cap, including when it is zero. |
| Queue spacing, shoves and shoulder passing | **Keep** heavy bumpers pushing queues and bikes slipping past. | Small · preserve contact, lurch and dust cues. |
| Repeat crossings, merges, ramps and decks | **Keep** physical lane identity. A vehicle directly under a flyover never joins the queue above. | Medium · preserve collision and road-action tests in both directions. |
| Congestion damage and shunt bonuses | **Simplify** to one visible jam state for effects that use it. | Medium · retune mortar splash and the bosses that create queues. |
| Hidden delay allowance | **Simplify** the 12-second delay ceiling to one visible hot-engine state. Show when brakes stop working. | Medium · keep the protection against endless stalls on both passes of a loop. |
| Smart targeting and damage already in flight | **Automate** target selection with one job per crew. Skip a cab already doomed by a shot in flight. | Small · keep prediction internal and show the target. |
| First, last, strongest and weakest | **Simplify** to automatic or nearest the depot, with a reset to automatic. | Medium · fewer specialist tricks, revise priority challenges and stored orders. |
| Blocked sight, minimum range and projectile travel | **Keep** real cover and travel time. Show where a shell will land and where it cannot land. | Small · preview reduced blast behind cover. |
| Selling while a shot travels | **Simplify** by letting a released shot finish. Cancel only future attacks and held lines. | Medium · prevent double credit on sale or reload. |
| Armour, marked targets, focus, burns and slows | **Simplify** to one icon per active effect and one card line describing what ends it. | Medium · merge duplicate marks and state which slow wins. |
| Air, shoulder and flooded routes | **Keep** visible differences in the path and which crews can reach it. | Small · include airborne and afloat restrictions in previews. |
| Temporary invisibility | **Simplify** to one stealth type. A Covered dray loses concealment in the lamp beam or at close range. Other threats stay targetable. | Large · change targeting, status indicators, affected refits, cards, lessons and dispatches together. |
| Support credit and best crew | **Automate** credit for holds, exposed targets, rescues and salvage. | Medium · remove reel credit if the reel mode goes. |

### Wrecks and salvage

| Current mechanic | Verdict and proposed rule | Change cost |
|---|---|---|
| Bank now or block the road | **Keep** the 18-scrap start, a six-scrap gain at each of the first two light crossings and three thereafter up to 42. Each cab counts once. A heavy can crush the load. | Small · display current price and next approaching threat. |
| Picker hook and rescue | **Keep** the visible wind-up. Click before the cable goes taut or stop the Picker to recover the wreck. | Small · label the two states in ordinary words. |
| Automatic scrap timer and safe-distance test | **Cut** the separate toggle and invisible safety test. During a wave the player chooses what to bank. | Medium · more decisions on dangerous wrecks, fewer state changes to track. |
| Between-wave yard button and unclaimed wrecks | **Automate** one payment for each eligible loose wreck when the wave clears, including a winning clear. | Large · settle local ownership first, exclude stolen, crushed and rebuilt loads, then checkpoint. Never pay twice on retry. |
| Hand salvage quota | **Keep** the 12-click Challenge as a deliberate exception. | Medium · only deliberate hand pickups count, even if a crane or the yard pays out. |
| Wreck protection and price growth | **Simplify** to one visible brace if a wreck can survive a crush. Show the next real increase instead of making the player remember the change at 30. | Small · the price display must follow the actual sale price, including scorch. |
| Special salvage prices | **Simplify** to the visible current value. A scorched wreck shows the reduced price immediately. | Medium · review the crane guarantee and retired reel rewards. |

## Actions bought with scrap

| Action and base price | Verdict and proposed rule | Change cost |
|---|---|---|
| Spillway, stop 1 · B · 60 | **Keep** six seconds of flood and a 28-second cooldown. Slows traffic, frees a tow and interrupts the ram. | Small · keep the ram shortcut and cost visible together. No special grate required. |
| Blasting charge, stop 3 · A · 80 | **Keep** the 1.2-second fuse, 215 area damage on the ground and 32-second cooldown. | Small · show the target ring and which vehicles escape it. |
| Roadblock, stop 5 · Z · 70 | **Keep** a five-second maximum and a 30-second cooldown. Heavy traffic breaks it faster. | Small · its bar can show remaining strength without teaching 16 points and two drain rates. |
| Placement, timing and refunds | **Simplify** to one road preview. Reject a wrong deck or off-road click without taking payment. Cooldowns reset at wave clear. | Medium · test overlapping lanes, expired actions and retries. |

## Local tools and the eight return visits

Keep three manual tools because each forces a different choice. The crane trades a jam for money. The pump picks which lane to protect. The brake decides which load to leave exposed. Keep the other four machines operating in the world on visible schedules.

| Stop and local rule | Verdict and proposed rule | Change cost and Challenge |
|---|---|---|
| 1 · Deadwater Pass, same junction twice | **Keep** the crossing and early Spillway lesson. No additional local tool. | Small · Hand salvage counts only the 12 wrecks banked by hand. |
| 2 · Limekiln Cut, two grades and a fan | **Automate** the fan sweeping the merge on a visible cycle. Chalk slows crew tracking rather than hiding a cab. | Large · Fixed bearing locks the sweep to one grade. Retest the double chalk burst. |
| 3 · Salt Exchange, limited space and crane | **Keep** one lift per wave for a loose wreck. Taking the full payout immediately opens the lane. | Medium · Pad 02 closed must fence off the same patch if pads go. |
| 4 · Low Tide Works, tide and sump pump | **Keep** predicted flooding and 16 seconds of dry road on one chosen bank. | Small · Flood watch leaves the pump offline. |
| 5 · Ropewalk, transfer table and capstan | **Automate** the table cycle. Let the decision be when to collect the west load, with the next crossing clearly timed. | Large · remove the separate hold control and retest Over the lock with Glider escorts. |
| 6 · Rag mill, two roads and blinds | **Automate** alternating blinds. Only the Covered dray can hide. Show which side opens next. | Large · Night repairs retains the Patch balloon behind each Bowser. Rework sight-based upgrades. |
| 7 · Dry Dock 12, descending sling and brake | **Keep** the choice of holding one load or saving the brake to interrupt the workshop. | Small · Double sling keeps two loads competing for one brake. |
| 8 · The thaw line, ponds and steam diverter | **Automate** alternating vents. Steam supplies a brief speed boost, never immunity to distant fire. | Large · Dry return still disables the Spillway. Recheck the Service van and boiler windows. |

## Crew jobs

The number is the stop that first issues the crew. Several visitors already help away from home. Use that useful behaviour as their one consistent rule and show the local bonus on the same card.

| Crew | Verdict and one job | Change cost |
|---|---|---|
| 1 · Ratchet | **Keep** sustained fire on one fast light vehicle. | Small · show the pause when changing targets. |
| 1 · Stovepipe | **Keep** the arcing shot into a group. Trade the underground exception for a wider warning of a surfacing drill. | Medium · revise Listening set and its lesson. |
| 1 · Tow hook | **Simplify** to holding a high-value cab. Give the cable one job and one target. | Large · retire manual reel selection, simultaneous reel upgrades and pickup bonuses. Refit for a longer hold or faster recovery. |
| 2 · Road comb | **Keep** the three-hit strip and reset. | Small · let missing teeth show remaining uses. |
| 2 · Pitch pot | **Keep** burning exposed riders at the risk of reducing wreck value. | Small · show the cost before aiming. |
| 2 · Cloudburst | **Keep** priority on grouped aircraft and the repairing balloon. | Small · keep its limited ground option on the refit card. |
| 2 · Gun nest | **Keep** several gunners covering separate light vehicles or concentrating on one survivor. | Small · preserve separate aim and shared damage accounting. |
| 3 · Long sight | **Keep** focus on one heavy cab, building damage over repeated hits. | Small · show when the third hit reaches full force. |
| 3 · Bottle rack | **Keep** paired shots breaking heavy plate. | Small · display plates removed rather than an extra armour formula. |
| 4 · Night watch | **Simplify** to one marked target taking stronger hits from nearby crews. Its beam also exposes the Covered dray. | Medium · make this the reliable stealth counter and keep a close-range fallback. |
| 4 · Standpipe | **Automate** a periodic stronger push on light vehicles. | Medium · retire the separate surge key and one-unit reserve charge. Retune the pulse interval. |
| 5 · Line gang | **Simplify** to cutting visible tow lines or cart couplings. | Medium · replace the separate five-scrap strap bonus with a visible load release. |
| 5 · Stop block | **Simplify** to interrupting the first acceleration of any ground cab. It cancels the Pinch cab sprint. | Medium · extend beyond three named light types, limit to one check per cab. |
| 5 · Stand scale | **Simplify** to taking one unit off any multi-unit load, with a deeper drain on Skin carts. | Large · enforce a one-unit minimum and one weighing per cab. Recheck star thresholds. |
| 5 · Blade crew | **Keep** slow, short-range cuts against plated ground vehicles. | Small · show where the blade will land. |
| 6 · Shift bell | **Simplify** to calling the next strong hit from one nearby crew on any exposed target. | Medium · unify the mill and visiting versions. The bell never reveals a hidden target. |
| 6 · Rag picker | **Simplify** to exposing any unarmoured cab to stronger follow-up fire, removing felt first. | Medium · replace the Buggy and Bowser list with a visible armour check. |
| 7 · Checkweigher | **Simplify** to one brake on a heavy load before it shoves, opening the sling at the dock. | Medium · remove manual priority tricks from the workshop interrupt. |
| 7 · Mooring post | **Simplify** to stopping one attempt to bypass a queue, pulling down a Pontoon van’s floats in the process. | Medium · apply to visible shoulder and water detours instead of a list of names. |
| 8 · Condenser | **Simplify** to cooling nearby crews for faster recovery after firing, especially in steam. | Large · changes a visibility counter into support. Cap the benefit and check refit stacking. |
| 8 · Gritter | **Simplify** to slowing fast vehicles on shoulders and bends, stripping skis on ice. | Medium · replace a three-name exception with a road and speed check. |

## Convoy and final machines

A closed cab, a buried drill and a missed shot should have different *visible* explanations. Keep the dray as the only vehicle that can disappear from a crew’s sights. Armour can absorb a hit, and traffic can drive around a trap. Neither needs to hide the target.

| Vehicle | Verdict and main rule | Change cost |
|---|---|---|
| Runner | **Keep** passing a jam on the shoulder. | Small · keep the bike visible beside the truck. |
| Buggy | **Simplify** the first-jam tailboard by making its armour visible from entry. | Medium · remove the wave-three surprise and rebalance early groups. |
| Bowser | **Keep** the heavy tanker that shoves traffic and crushes a valuable wreck. | Small · preview what it will take. |
| Picker | **Keep** the timed hook, slow tow and recoverable wreck. | Small · show the click window before the hook closes. |
| Glider | **Keep** the flight path bypassing queues and road traps. | Small · preserve the shadow and aircraft indicator. |
| Auger | **Simplify** the half-health dive into a visible drill shield. Shots still hit, while a buried drill bypasses strips. | Large · retune the shield, refits and the reveal lesson. |
| Breaker | **Keep** the rail-buffer shove after a second in a jam. | Small · show the brace before the shove. |
| Road boss | **Keep** one escort waved past a jam. | Small · lower the flag once spent. |
| Last Draw | **Keep** the exposed rear tank and lower loss for each tank detached. | Small · show the exposed hitch and current load. |
| Lime tipper | **Simplify** to dust delaying aim. | Large · replace the distance cutoff and retest fan coverage. |
| Recovery flatbed | **Keep** one wreck rebuilt into a Buggy after 2.5 seconds. | Small · clearly separate rebuilding from theft. |
| Amphibious tender | **Keep** passing over a flooded shoulder. | Small · show the wet bypass before it turns. |
| Pontoon van | **Simplify** raised floats to visible armour that Mooring post can strip. | Medium · remove automatic misses by most weapons. |
| Chain tractor | **Keep** two detachable water carts. Each protects the tractor and increases its take. | Small · show the remaining carts in the loss preview. |
| Pinch cab | **Keep** the sprint out of the crossing. | Small · telegraph it with a rev before launch. |
| Skin cart | **Simplify** to a larger load after a jam. | Medium · show the bags filling and remove special protection against one gun. |
| Covered dray | **Keep** as the one stealth vehicle. A beam or close fire reveals it. | Large · teach the reveal before the first dray, allow an untrained loadout to win. |
| Felt carrier | **Simplify** to passing visible felt armour to the next cab. | Medium · replace temporary concealment and update the sorter card. |
| Patch balloon | **Keep** one airborne repair restoring about a third of a Bowser’s health. | Small · show the rope and interruption window. |
| Sling carrier | **Keep** the armoured load taking four diesel if closed and two if opened. | Small · show the amount once the sling lands. |
| Service van | **Simplify** to briefly venting both ponds at once. | Medium · signal the speed boost and remove any loss of target. |
| Ice runner | **Simplify** to accelerating on skis in steam, countered by grit. | Medium · remove the distant Ratchet exception. |
| Toll collector | **Keep** the interruptible ram, visible health and shared wave loss limit. | Small · preview the actual amount at risk after previous leaks. |
| Kiln rake | **Simplify** to slowing aim across both grades with chalk. | Medium · retime the automatic fan opening. |
| Rail jack | **Keep** the warning before it converts a wreck into eight plates. | Small · point to the exact wreck and the crane. |
| Gate tug | **Keep** flooding all banks for ten seconds. | Small · show where the pump can still help. |
| Lock dredger | **Keep** taking a loose west load for a one-second fast crossing. | Medium · preserve a chance to collect before the automatic transfer. |
| Felt press | **Keep** a visible four-layer wrap gained behind closed blinds. | Medium · retime its arrival to the new blind cycle. |
| Floating workshop | **Keep** the two-second repair stop that adds twelve plates if allowed to finish. | Medium · make the interruption independent of a hidden target-priority setting. |
| Travelling boiler | **Keep** the warming interval that opens the south shortcut. | Medium · prevent an automatic vent obscuring the warning. |

## How to decide safely

1. Try the yard settlement and single-purpose Tow hook together. Measure contested wrecks saved, clicks and scrap entering the last wave. A shorter ledger is useful only if leaving a wreck still has a cost.
2. Test the single stealth enemy, the six specialist changes and automatic site machinery on the current roads. Play once with the obvious counter and once without. Every legal starter team should have a way to react.
3. Try free placement on Salt and the dock before converting saves. Count the viable builds and verify that a crew cannot reach both roads from every site.
4. Compare reserve losses with training off, revised training on and no repairs. Use fresh and imported saves. Retry after a paid action, a stolen wreck and an Infinite milestone. None should duplicate money, stamps or stars.

**Ultra Challenge · design only.** Keep it out of the game until all 16 stops exist. Unlock it only after clearing stop 16. A final return run could combine familiar restrictions with the full roster, with no new currency or mandatory training. Its cost would be a dedicated balance pass and a separate completion record. Do not reserve an unlock on stop 8.

### Sources for the review

The [route book](../../src/regional/line/book.gd) and [wave orders](../../src/regional/line/shifts.gd) define progress, awards and challenges. The [training book](../../src/regional/line/trade.gd), [visiting crews](../../src/regional/line/portable.gd) and [field cards](../../src/regional/line/field_cards.gd) give the roster and counters. The [simulation](../../src/game.gd) and [road actions](../../src/spells.gd) give the timers, payments and ownership rules. All simplifications above await approval.
