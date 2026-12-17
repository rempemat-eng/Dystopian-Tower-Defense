# Dustline 1.7.3 · Fire from cover

[High material comparison](Exposure.md) · [Previous firing exercises](../1.7.2/Reels.md) · [Original crew audit](../1.7.2/Crews-audit.md)

**Start with the Gun nest film at 2.40 seconds.** The first four seconds show L3, the last four show R3. All four recordings keep the 1.7.2 Deadwater bend, moving targets, 35° tilt, camera span and 20-frame-per-second clock. The exercises grant a build budget and a fixed dispatch. A separate set of stills shows the first release at normal Play zoom for each fitting, with no enlargement.

| Crew | Old film | New film | Matched close crops | 165% before and after | Nine fittings |
|---|---|---|---|---|---|
| Gun nest | [1.7.2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-nest.mp4) | [1.7.3](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/Crew-nest.mp4) | [1:1](Compare/Crew-nest.png) | [Old](Workshop/baseline/nest.png) · [New](Workshop/current/nest.png) | [Steps](Workshop/steps/nest.png) |
| Long sight | [1.7.2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-sight.mp4) | [1.7.3](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/Crew-sight.mp4) | [1:1](Compare/Crew-sight.png) | [Old](Workshop/baseline/sight.png) · [New](Workshop/current/sight.png) | [Steps](Workshop/steps/sight.png) |
| Standpipe | [1.7.2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-standpipe.mp4) | [1.7.3](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/Crew-standpipe.mp4) | [1:1](Compare/Crew-standpipe.png) | [Old](Workshop/baseline/standpipe.png) · [New](Workshop/current/standpipe.png) | [Steps](Workshop/steps/standpipe.png) |
| Blade crew | [1.7.2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-blade.mp4) | [1.7.3](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/Crew-blade.mp4) | [1:1](Compare/Crew-blade.png) | [Old](Workshop/baseline/blade.png) · [New](Workshop/current/blade.png) | [Steps](Workshop/steps/blade.png) |

On the Play sheets read rows in order. The top row shows I, II and III. The middle row shows L1–L3 and the bottom row shows R1–R3. At native size each square shows 300 × 252 source pixels around the foot of the post. The shot can extend outside the square. The films retain the target lane and stereo sound.

## What changed

**Gun nest.** On the fixed ring the shortest shot could cross the back of the next seat. A shallow staggered line now turns on a steel carriage. Each gunner sights from their own shoulder to the assigned cab or aircraft, with the muzzle and hands on the same moving gun. The second flash keeps the aim of the burst even if the next cab has entered range. The raised walk clears the parapet. One bearer moved clear of the stencil.

[Frame 48 and the crossing tests](Gallery.md) show the bearings and target IDs for the two guns in the 2.35–2.45 s burst. At 20 and 60 Hz, all 2,718 flash poses sampled on Deadwater wave 9 cleared the other operators and cover.

**Long sight.** The upper storey now uses open trestles. The low rest has short side plates below the shoulder. The hood ends behind the face and scope. With the rifle, shooter and bipod further forward, the head and stock are visible from above. A small offset spotting glass replaces the pair of large tubes. A rebake corrected a 20 mm difference at the end of the low-detail barrel. We also moved the vane clamp and flank fasteners clear of the hide.

[Full traverse](../../../test/survey/traverse.gd) checks 360 bearings per fitting at both detail levels, including exposure above the head, scope and jacket. The nine fittings passed 2,009 checks including full-detail glove contact in three phases. The motion pass covered 1,322 poses, 22,490 fitting pairs and 66,720 operator pairs. The remaining 196 packed pieces retained their vertex arrays and portrait locations.

**Standpipe.** A narrow beam and an endpoint left behind by the shove made the jet look like a wire. The stream starts at the monitor, narrows, breaks into drops, then fans back from the moving load. Mist and heavier drops follow different paths. A rider braces in the direction of the actual shove and rebounds. A resisted hit does not throw the rider off the bike. [The pressure test](../../../test/frontier/line/standpipe_fx_test.gd) covers nine stages at three tilts and three zooms.

**Blade crew and other posts.** Kept the original cut timing. The Union finish now leaves room for sunlit highlights on canvas, steel, bags and frames. Wear catches at the edges and settles into seams. The material pass leaves the badge, Training stripes, HUD, traffic and world grade alone. [Quiet samples](Exposure.md) isolate the finish on the same geometry in both versions.

[Frame and audio checks](ReelProofs.csv) cover both halves of each new recording.

## Limits

The geometry tests sample positions through a cycle. A clear frame does not prove clearance at every interpolated instant or every legal placement. The walk turns smoothly, but a gunner can still turn their shoulders abruptly on a new assignment. An individual operator can still be partially hidden by another at the low tilt. Exposure is measured in quiet frames. Sun glints, active effects and reflective fittings can still reach white. The recordings use a fixed clock, so they cannot establish the frame rate on an M4 Max.

## Campaign checks

The final package used `eda8f816`. The [48 reference runs](../1.7.2/Shifts.md), [33 alternative orders](../1.7.2/Orders.md), 48 training and omission checks and [312 single-crew runs](../1.7.2/Spam.md) matched the 1.7.2 receipts. All eight test partitions passed. The refreshed Gun nest reel, workshop sheet and Rag mill film use the final firing controller. The rest of the footage comes from `453bde84`, before the crowded gallery adjustment. Rag mill is the only reference deployment using the Gun nest. The linked pressure tables are the matching ledgers.

[Campaign checks](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50109436953) · [Single crew campaign checks](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50109436958) · [Package macOS draft](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50109437047) · [Workshop sightlines](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50109437196) · [Crew firing studies](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50109436933) · [Native Mac film](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50109437104)

Other recordings from the same review run · [Workshop sightlines](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50107513151) · [Crew firing studies](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50107513331) · [Native Mac film](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50107513278)

## Hear the shifts

Native 1920×1080 at Play zoom, with the game mixer. Each film runs at 1×. The capture samples 12 frames a second to keep the download manageable. These are deterministic game recordings, so use them for timing and game sound. The benchmark measures live performance separately.

| Stop | Opening | Midpoint | Final | MP4 at 1× | Four orders |
|---|---|---|---|---|---|
| Deadwater Pass | [Opening](frames/deadwater/Opening.png) | [Midpoint](frames/deadwater/Midpoint.png) | [Final](frames/deadwater/Final.png) | [W18 · 128 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/deadwater-Play.mp4) | [Pressure](../1.7.2/pressure/deadwater.md) |
| Limekiln Cut | [Opening](frames/limekiln/Opening.png) | [Midpoint](frames/limekiln/Midpoint.png) | [Final](frames/limekiln/Final.png) | [W9 · 147 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/limekiln-Play.mp4) | [Pressure](../1.7.2/pressure/limekiln.md) |
| Salt Exchange | [Opening](frames/salt/Opening.png) | [Midpoint](frames/salt/Midpoint.png) | [Final](frames/salt/Final.png) | [W18 · 158 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/salt-Play.mp4) | [Pressure](../1.7.2/pressure/salt.md) |
| Low Tide Works | [Opening](frames/coast/Opening.png) | [Midpoint](frames/coast/Midpoint.png) | [Final](frames/coast/Final.png) | [W9 · 157 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/coast-Play.mp4) | [Pressure](../1.7.2/pressure/coast.md) |
| Ropewalk | [Opening](frames/canal/Opening.png) | [Midpoint](frames/canal/Midpoint.png) | [Final](frames/canal/Final.png) | [W22 · 103 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/canal-Play.mp4) | [Pressure](../1.7.2/pressure/canal.md) |
| Rag mill | [Opening](frames/mill/Opening.png) | [Midpoint](frames/mill/Midpoint.png) | [Final](frames/mill/Final.png) | [W22 · 68 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/mill-Play.mp4) | [Pressure](../1.7.2/pressure/mill.md) |
| Dry Dock 12 | [Opening](frames/dock/Opening.png) | [Midpoint](frames/dock/Midpoint.png) | [Final](frames/dock/Final.png) | [W11 · 103 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/dock-Play.mp4) | [Pressure](../1.7.2/pressure/dock.md) |
| The thaw line | [Opening](frames/thaw/Opening.png) | [Midpoint](frames/thaw/Midpoint.png) | [Final](frames/thaw/Final.png) | [W22 · 122 MB](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/thaw-Play.mp4) | [Pressure](../1.7.2/pressure/thaw.md) |
