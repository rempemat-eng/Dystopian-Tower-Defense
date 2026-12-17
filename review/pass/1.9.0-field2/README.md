# Dustline · Second field survey · 09–12

**All four stops stay outside the campaign.** The full shifts and the new machinery are playable in the [separate Mac build](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.9.0-field2/Dustline-Field-Survey-1.9.0-preview-macOS.zip). The road tests passed. The 60 FPS hardware gate is still open. No campaign progress or unlocks change.

**Start here for a file-only review.** Compare the [Gun nest at 2.4 and 6.4 seconds](Gallery.png), then watch its [full cycle](Crew-nest.mp4). The original is on the left. A supported, level firing step now carries staggered gunners inside stained canvas bags. The [livery board](Livery.png) holds chassis, ground and light constant so you can see the paint, regional markings and deposits. [Paired road crops](comparisons/Overview.png) show the four new works. The [full pairs](comparisons/README.md) use the same traffic tick.

**What changed in play.** Pick from three opening orders at the desk. Eight of the twelve winning orders leave Long sight out, and five open with a different crew than Ratchet. All 160 single-crew controls lost. Watch Chain ferry first. The early double landing costs one diesel. Ballast king now leads the most dangerous wave and takes four.

| Stop | Waves | GOOD 1× / 2× | 1× with breaks | GOOD / A / B reserve | In band | Quiet | Peak |
|---|---:|---|---|---|---:|---:|---:|
| [09 · The long siphon](09-siphon.md) | 25 | 28:14 / 14:07 | 34:44 | 16 / 13 / 7 water | 64% | 23.8% | 24 |
| [10 · First draw](10-draw.md) | 25 | 28:38 / 14:19 | 35:08 | 14 / 4 / 14 medicine | 68% | 26.8% | 24 |
| [11 · Wind registry](11-registry.md) | 25 | 27:22 / 13:41 | 33:52 | 16 / 10 / 12 water | 80% | 24.4% | 20 |
| [12 · Chain ferry](12-ferry.md) | 26 | 27:26 / 13:43 | 34:11 | 15 / 8 / 10 diesel | 69% | 24.0% | 26 |

Each GOOD shift earned two stars with no spells, Training or retries. All 24 pairs of 1× and 2× runs matched for purchases, reserve and pressure. The four stop links include WEAK and the alternative orders. [Method and outcomes](Balance.md) · [Crew choices](Orders.md) · [Solo controls](Solo.md) · [Moving clearance and sound](Clearance.md)

**Where I’m less confident.** The reference defences still favour the same rifle and automatic gun. The two alternative siphon orders tend to engage very late. One leaves 249 scrap. The ferry tractor has little room at the tightest kerb. The pressure measurements come from scripted play. They cannot establish how a first-time player will react to two simultaneous landings.

**What still needs hardware.** On a hosted virtual M1 the four final waves averaged 7.79–10.40 FPS on High. The worst hitch was 2.20 seconds in First draw’s midpoint. The [measurements](High.md) do not predict the physical M4 Max. The [separate benchmark](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.9.0-field2/Dustline-High-Gate-879fc75d7653-macOS.zip) is ready for a later hardware session. No hands-on review is needed from Matt now.

## Watch the field runs

Each film shows 60 seconds of the reference shift at normal speed, with stereo game sound. The captures use the fixed 12 fps recording clock at native 1920 × 1080.

| Stop | Opening | Midpoint | Final | Film | Receipts |
|---|---|---|---|---|---|
| 09 · The long siphon | [Opening](frames/siphon/Opening.png) | [Midpoint](frames/siphon/Midpoint.png) | [Final](frames/siphon/Final.png) | [Wave 24](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.9.0-field2/M3-09-siphon-Play.mp4) | [Timing](frames/siphon/Proof.json) |
| 10 · First draw | [Opening](frames/draw/Opening.png) | [Midpoint](frames/draw/Midpoint.png) | [Final](frames/draw/Final.png) | [Wave 24](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.9.0-field2/M3-10-draw-Play.mp4) | [Timing](frames/draw/Proof.json) |
| 11 · Wind registry | [Opening](frames/registry/Opening.png) | [Midpoint](frames/registry/Midpoint.png) | [Final](frames/registry/Final.png) | [Wave 20](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.9.0-field2/M3-11-registry-Play.mp4) | [Timing](frames/registry/Proof.json) |
| 12 · Chain ferry | [Opening](frames/ferry/Opening.png) | [Midpoint](frames/ferry/Midpoint.png) | [Final](frames/ferry/Final.png) | [Wave 26](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.9.0-field2/M3-12-ferry-Play.mp4) | [Timing](frames/ferry/Proof.json) |

## Build details

[Selector](Selector.png) · [Field build and signature checks](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50128002742) · [Hardware procedure](../../../test/highgate/README.md)

The application has an ad hoc signature and no Apple notarisation. It runs in its own profile. Use ↑ or ↓ to choose a site and Q, W or E to choose your kit. Press Enter or a stop number from 1 to 4. Space starts the wave. Pause and confirm Leave to return to the selector. Leaving discards the survey attempt.

The app, benchmark and films use source commit `879fc75d76536ebe1eab7cdc026dcdfeab68770b`. The review tag includes the receipts and hosted benchmark workflow. Each recording has 720 frames and an audio track. The field selector, twelve kit descriptions, first dispatches, retries and return path were exercised against the sealed game data. This does not certify Gatekeeper or interactive performance on a physical Mac.

[SHA-256 checksums for both Mac archives and all four films](SHA256SUMS)
