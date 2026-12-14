# Dustline 0.5 · Deadwater Pass

**The passive opening that kept all 20 water in 0.4 now loses on wave seven.** The strongest evidence for the new map layout comes from two runs with identical orders. With towers at the reservoir and eastern bends, Air finishes with eight water. Move those purchases back to the first bowl and fifteen Gliders escape on wave nine.

[Controls and Mac checklist](README.md) · [167-item design audit](AUDIT.md) · [Campaign proposal](PLAN.md) · [One-page PDF](review/Plan.pdf)

![Seven towers defending the first bowl, reservoir and depot against the Toll collector in wave ten](review/Convoy.png)

*The toll road, wave ten. The left Stovepipe still covers a queue, the central dish covers the reservoir and the Toll collector has reached the eastern defenses. Captured from the Tow replay of the exported game pack.*

## A · Standard balance

**Salvage pays for the next tower.** A Bowser gives no ordinary bounty. Its wreck starts at 18 scrap and earns 6 for each light ground crossing, up to 42. Heavy traffic can destroy the entire load. A Picker can escape with it. Two full loads buy a Ratchet and leave 14. Loose wrecks stay clickable during the build break. The launch warning tells you what you would leave behind. A new convoy or the end of a run clears them without payment.

A Tow hook pays one extra scrap on a marked Bowser, Auger or Toll collector kill. Parts bin raises that to two. Marks do not stack. Each defense starts with one Ratchet, 160 scrap and 20 water. The first nine clears add 27 scrap apiece. There are 38 Bowsers among 468 vehicles.

### Active builds

Each cell gives **water / available scrap** after the wave, including any pickups made during the break, before shopping for the next convoy. Water includes voluntary spills. Orders can spend down the bank again before launch.

| Wave | Tow | Air | Glass | Yard |
|---|---|---|---|---|
| 1 | 20 / 120 | 20 / 100 | 20 / 130 | 20 / 120 |
| 2 | 20 / 131 | 20 / 175 | 20 / 132 | 20 / 222 |
| 3 | 20 / 204 | 20 / 201 | 20 / 202 | 20 / 240 |
| 4 | 20 / 180 | 20 / 178 | 20 / 245 | 20 / 175 |
| 5 | 20 / 234 | 20 / 167 | 20 / 176 | 20 / 159 |
| 6 | 20 / 254 | 20 / 278 | 20 / 188 | 20 / 200 |
| 7 | 19 / 293 | 19 / 288 | 19 / 286 | 19 / 310 |
| 8 | 18 / 371 | 18 / 272 | 15 / 291 | 18 / 254 |
| 9 | 13 / 131 | 9 / 210 | 10 / 117 | 17 / 89 |
| 10 | 12 / 129 | 8 / 139 | 9 / 104 | 16 / 130 |

- **Tow** opens with a Tow hook and a blast specialist. The reservoir and eastern Ratchets cover air while the second Stovepipe covers buried targets.
- **Air** opens with Stovepipe, Sky dish and Bell mouth. It buys a second dish over the reservoir, then Peep sight and Burning glass to the east. No Tow hook.
- **Glass** starts with Spark gap and Stovepipe, adds two air specialists and gives the eastern Burning glass long locks. No Tow hook.
- **Yard** pairs a Tow hook with direct-hit Stovepipes and deep air coverage. It takes **zero enemy damage**. Four spills account for all its water loss. It is the strongest order tested.

| Build | Bounties | Marks | Salvage | Total funds | Salvage share | Spent | Time at 1× |
|---|---|---|---|---|---|---|---|
| Tow | 796 | 125 | 750 | 2,074 | 36.2% | 1,945 | 777.5 s |
| Air | 788 | 0 | 678 | 1,869 | 36.3% | 1,730 | 759.25 s |
| Glass | 793 | 0 | 678 | 1,874 | 36.2% | 1,770 | 770 s |
| Yard | 804 | 67 | 696 | 1,970 | 35.3% | 1,840 | 756.75 s |

Total funds include 160 opening scrap and 243 from clears. No sales occurred. Salvage supplies **35–36%** of everything available and roughly **38–40%** of newly earned scrap. Marks contribute about **0–6%** of total funds. The four final balances cover a basic tower, so there is still room to spend more efficiently.

### Passive and concentrated defenses

Legacy follows the previous mixed order. Foundry builds around Sky dish and Core drills, Twin adds a second air tower earlier and Broker buys Parts bin early. These four shop only before launch, leave priority on First, never collect or rescue, and never spill. **Bowl is an active control** with Air’s purchases confined to the west. A dash means the run had ended.

| Wave | Legacy | Foundry | Twin | Broker | Bowl |
|---|---|---|---|---|---|
| 1 | 20 / 120 | 20 / 155 | 20 / 155 | 20 / 120 | 20 / 100 |
| 2 | 20 / 71 | 20 / 103 | 20 / 103 | 20 / 99 | 20 / 175 |
| 3 | 20 / 85 | 20 / 184 | 20 / 184 | 20 / 121 | 20 / 201 |
| 4 | 19 / 178 | 20 / 161 | 20 / 161 | 20 / 99 | 20 / 178 |
| 5 | 16 / 143 | 20 / 267 | 20 / 267 | 4 / 205 | 20 / 167 |
| 6 | 13 / 145 | 18 / 204 | 18 / 204 | 1 / 207 | 20 / 278 |
| 7 | 0 / 80 | 8 / 211 | 11 / 141 | 0 / 84 | 19 / 288 |
| 8 | — | 0 / 119 | 0 / 97 | — | 16 / 244 |
| 9 | — | — | — | — | 0 / 67 |
| 10 | — | — | — | — | — |

Bowl earned 546 salvage before losing. Spreading out offers a real advantage, although this comparison cannot rule out every concentrated strategy. No code checks whether the player has clicked, owns a particular tower or occupies three regions to determine a win.

### A simpler first run

A second script buys the Air order, keeps default priorities, collects after a fixed delay and uses one spill on the first boss warning. It makes no attempt to optimize crossings. At 1.5 seconds with exact positions it collects 33 wrecks, loses five to crushes and finishes with 10 water. These balances are sampled at wave end before extra break pickups.

| Wave | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Water | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 11 | 10 |
| Scrap | 100 | 175 | 201 | 178 | 185 | 164 | 312 | 272 | 190 | 137 |

At 1, 1.5 and 2 seconds, both exact sites and screen-pixel placements finish with the same 10 water and 30–36 collections. The same sweep tries nine passive openers twice. Two runs lose on seven and sixteen on eight. This is a scripted proxy with a known purchase order. How easily a new player discovers that order remains unmeasured.

### Reproduce the runs

[Defense orders](test/defense.gd) use normal game transactions on the 60 Hz simulation. The active controller checks every quarter second, waits at least one second for a new load and can collect one per second in combat. It takes threatened loads, those worth at least 30 or those at least 2.5 seconds old. It changes Peep sight and Burning glass to Strongest between waves, spends on late reinforcements every 15 seconds if affordable, and spills on jams, an early tow or a ram warning. It takes remaining loose loads between waves.

After import, run the [nine primary replays](test/balance_test.gd) and the [opening sweep](test/openings.gd) from the project root. The first command prints full wave logs. Build time, the drill and pauses are excluded from simulated durations.

```sh
godot --headless -s test/balance_test.gd
godot --headless -s test/openings.gd
godot --headless -s test/openings.gd -- rounded
```

## B · Three stretches of road

**West** rewards blast coverage at the first bend. A wreck can bank a refit or hold traffic for another blast. Tall machinery clips ground sight lines in the placement preview and in direct targeting. Stovepipe can fire over it. From wave six, riders passing on the shoulder gain 40% speed.

**Reservoir** covers the middle valve, the first flight path and the approach to the eastern dives. One water buys a 70% ground slow, cable cut and ram interruption once per wave. The normal radius is 4 m for five seconds. A blue grate offers 5.5 m for ten seconds. The last water is reserved.

**East** catches riders, resurfacing Augers and Gliders. Early flights cross the water. From wave eight Gliders take the northern ridge. Travel time uses the shorter flight distance. A pre-launch guide shows where that wave will fly.

![The marked ridge approach before wave nine](review/Flight.png)

![The central and eastern air defense tracking Gliders over the ridge](review/Ridge.png)

*Dust ceiling, wave nine. The lead Glider has passed the reservoir. Three groups of seven take this route.*

## C · Reading the road

An amber bar below health tracks time lost to delays. At twelve seconds, hot vents and a **SLOW IMMUNE** hover label explain why another slow has no effect. Physical queues still apply. Selected and hovered towers show their priority, and nondefault choices keep their stamps. A selected tower also shows its actual target and any specialist preference. Yellow diamonds and striped shoulders mark the three burrowing stretches. Blue droplets and grates mark enhanced spills.

**Wave-end safety.** The former collection loop could hang on a refused pickup. A single bounded pass now releases stale hook links between waves. Terminal states count and clear leftovers. Tests cover stale ownership, refused collection, repeated attempts, lost value and ledger reconciliation. A separate training counter error that could display 32 vehicles out of 31 was corrected.

## D · Learning, settings and results

![Title and menu](review/Menu.png)

![Wave one suggests a real Stovepipe position, with the player free to place elsewhere](review/Onboarding.png)

*First shift. The suggested Stovepipe purchase spends real scrap. The prompts can be skipped.*

![Aiming at the central valve during the wave two rescue drill](review/Rescue.png)

*Water carriers. Watch a Picker finish hooking a wreck, press B, aim at the valve and click the released load. The drill borrows the board and uses the live traffic rules. It restores the real wave, charge, water and ledger on completion or skip.*

![Independent music and effects controls, fullscreen, shadows, UI scale and markers](review/Settings.png)

![Pause menu during a run](review/Pause.png)

Settings and progress live in a validated local profile. Continue returns to the latest build checkpoint, including purchases, tower priorities and loose wrecks. Exiting mid-wave returns to its launch state. Replacing a saved run requires confirmation. Clears and losses close the checkpoint and keep records. A separate full replay saved and reloaded both before and after shopping each wave. All 20 checkpoint summaries matched. The replay ended on the same 12 water and 129 scrap as the uninterrupted run.

**Sound and equipment.** Windlass plays during construction and Cut loose takes over in combat. The two original 100-second loops crossfade. The striped brake sail on the blue Buggy opens on its first visible jam from wave three, slowing it to 55% speed for 1.5 seconds. Sorting tray primes tagged Bowsers with two crossings, so their wrecks open at 30. The 42 cap and risk of loss remain.

![Actual three-star victory with 12 water, 35 wrecks saved and 129 scrap](review/Win.png)

*Tow finished with three stars. One for the clear, one for at least 10 water and one for at least 20 recovered wrecks. Rumble strip removed 84,092 HP across 134 kills. Best tower counts actual damage, including towers later sold.*

![Legacy loses to the wave seven convoy with the ledger and last breach visible](review/Loss.png)

*Legacy lost on wave seven. A loss earns zero stars. The ledger separates marks from wreck salvage, and the loss breakdown separates theft, crushes and abandoned loads.*

## E · Mac handoff and verification

![F3 frame timing and renderer on the Linux software renderer](review/Diagnostics.png)

F3 samples real elapsed time over roughly half a second and shows average FPS, mean and peak frame intervals, rendering method, driver, window resolution and internal resolution. The screenshot uses Mesa llvmpipe on Linux. Its frame rate tells us nothing about Mac performance. See the [five-minute Mac checklist](README.md).

- **Automated** — 1,815 checks across 13 suites, plus a 90-frame startup. Coverage includes economy, aircraft travel, sight limits, heat and priority indicators, terminal cleanup, training isolation, profiles, audio, controls and F3 sampling.
- **Release** — Godot 4.7.2 Standard, Compatibility, universal 0.5.0 macOS ZIP. Verified both arm64 and x86_64 page signatures, resources, Retina support, notices, archive integrity and a 90-frame exported-pack smoke test. All eleven images here are 1280 × 720 captures from that pack on Linux with scripted input. No Mac hardware or speaker listening test has taken place.
- **Distribution** — Local ad hoc signature only. Gatekeeper can block launch. The archive lacks Developer ID signing and Apple notarization. [Build and verify locally](tools/README.md).

Mac archive SHA-256 `11eabf3e1da6e5afc9a4db467d7fd0e8419a876a6d9f3490c4f778cbf6d3db52`

## What still feels weak

1. **The difficulty curve is back-loaded.** The simpler opening leaks nine Gliders on wave nine and nothing earlier. Yard clears with no enemy damage. That gap makes the ridge forecast unusually important.
2. **Picking up scrap is more important than rescuing it.** Thirty or more clicks per clear may become repetitive. In the 1.5-second opening seven hooks started and none became a moving tow. The drill is the only guaranteed rescue.
3. **Damage gets more recognition than support.** A Spark gap can create the decisive queue and still lose the best-tower award. The results panel identifies the final breach but does not reconstruct the wave.
4. **The field test is outstanding.** Native Mac frame pacing, trackpad comfort, mix balance, marker accessibility and unaided first-run choices still need human review.

The [campaign proposal](PLAN.md) keeps four distinct traffic problems and adds local star goals plus a workshop for trade-offs between stops. Only Deadwater Pass is playable. Future stops, difficulty modes and the workshop remain proposals.
