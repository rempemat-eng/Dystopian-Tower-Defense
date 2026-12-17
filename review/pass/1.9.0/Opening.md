# First contact and alternative orders · 09–10

On both stops, all three mixed orders now have a legal shot within four seconds. Each alternative spends down below 150 scrap and finishes at least half the waves with the lead raider at 60–80% of its road. GOOD keeps both previous finishes, 16 water at the siphon and 14 medicine at the clinic. All runs use issued crews and earned scrap, with no training, spells or retries.

## Opening traffic

The comparison starts at the second field survey. First contact is the first sampled tenth of a second when a live post can target a raider. Idle includes the approach, gaps between groups and time with enemies outside every crew’s valid targets. A legal shot can precede the first actual shot.

| Stop | Order | First contact | Wave 1 idle | Longest gap in wave 1 | Wave 1 reach |
|---|---|---:|---:|---:|---:|
| 09 · The long siphon | GOOD | 3.9 → 3.9 s | 71.3% → 28.7% | 6.8 → 3.9 s | 61.5% → 88.5% |
| 09 · The long siphon | A | 4.3 → 3.4 s | 77.7% → 47.2% | 6.7 → 3.5 s | 57.0% → 87.7% |
| 09 · The long siphon | B | 3.9 → 3.4 s | 73.1% → 46.0% | 6.8 → 3.5 s | 55.1% → 88.6% |
| 10 · First draw | GOOD | 5.4 → 3.6 s | 74.0% → 39.1% | 5.4 → 3.6 s | 73.2% → 78.6% |
| 10 · First draw | A | 5.6 → 3.6 s | 63.1% → 41.4% | 5.6 → 3.6 s | 100.0% → 75.1% |
| 10 · First draw | B | 5.4 → 3.9 s | 76.3% → 49.8% | 5.4 → 3.9 s | 74.2% → 75.1% |

## Full shifts

| Stop | Order | Waves in band, out of 25 | Full shift idle | Scrap left | Reserve left |
|---|---|---:|---:|---:|---:|
| 09 · The long siphon | GOOD | 16 → 15 | 23.8% → 22.3% | 25 → 25 | 16 → 16 |
| 09 · The long siphon | A | 1 → 16 | 35.4% → 26.3% | 249 → 124 | 13 → 9 |
| 09 · The long siphon | B | 2 → 14 | 22.0% → 26.7% | 17 → 51 | 7 → 14 |
| 10 · First draw | GOOD | 17 → 17 | 26.8% → 22.8% | 37 → 25 | 14 → 14 |
| 10 · First draw | A | 14 → 17 | 36.6% → 24.5% | 86 → 59 | 4 → 17 |
| 10 · First draw | B | 18 → 18 | 38.7% → 26.9% | 68 → 68 | 14 → 13 |

## What changed

**The long siphon.** The original lead bike was already in reach in 3.9 seconds. The problem was repeated gaps after the first shots. Seven more escorts now alternate between the descent and inspection flume. The groups leave closer together, with more resistance to the opening salvo. GOOD retains its original sites and purchases. A puts Gun nest on the flume and Stovepipe over the first bend, then adds Cloudburst and Blade crew. B leads with Stovepipe and a Ratchet covering the shortcut, then uses Bottle rack against the heavier traffic.

**First draw.** Five more cabs alternate between clinic approaches. GOOD now pays for a Ratchet on the market approach before upgrading the original post. A fields a Gun nest and two Ratchets before it adds its two Stovepipes. In the first trial, buying the mortar before covering both bends cost six medicine on wave one. The revised A stops that leak and outperforms GOOD here. B opens with Gun nest on the freight corner, doubles up on the market road and uses Pitch pot for close work.

Only the first dispatch changed on either road. Moving some of its clear bonus to bounties keeps the opening budget tied to the defence. The later pressure changes come from placements and the order of purchases. All six wins end with identical reserve and scrap at 1× and 2×.

## Regression checks

Run `test/season/runs.gd` with the field stops mounted and `-- siphon,draw good,a,b 1,2 strict`. GOOD must have a legal target within 4.5 seconds and during at least half of wave one. Both alternatives must clear, land half their waves in band and finish below 150 scrap. [Paired full runs](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50136109745) include WEAK and the two single-crew controls. First draw’s A column uses the subsequent [two-mortar trial](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50136680977) with a local paired replay of `1521105d`.

## Play views · clinic and ferry

Both sides use the same wave-one GOOD order, 7.5 seconds after the start, with a fixed camera at 165%. The depot and delivery ramps matter more than the surrounding stock. These art checks use the field harness at 1920×1080. They isolate scenery and show the same new dispatch on both sides.

| Site | Before | After |
|---|---|---|
| First draw | [East ward](openings/draw-Play-before.png) | [East ward](openings/draw-Play-after.png) |
| First draw · Fit | [Both ramps](openings/draw-Fit-before.png) | [Both ramps](openings/draw-Fit-after.png) |
| Chain ferry | [Diesel berth](openings/ferry-Play-before.png) | [Diesel berth](openings/ferry-Play-after.png) |

The clinic’s empty east margin now serves as an oxygen exchange. The paired vessels share a low header and a cylinder rack sits off the vehicle path. Fit shows the limits of the site. The garage and covered market gain ridge vents, and each barrow carries its own wheel shadows when it moves off a placement site.

At the ferry the pickup now parks beyond the silhouette of the second tank. A drain and faded loading bays break up the paving. A buoy hangs beside the chain-shed door. The skids carry different levels of drum and rope stock. These fittings use the existing fixed or movable batches. The motion test checked 4,425 hull poses on the slips, with a minimum tow gap of 0.291 m. The clinic test passed 7,727 checks on the moving shutters, lift and stores.
