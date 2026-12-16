# Dustline 1.4.7 · Matt’s playtest

[Download for macOS](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.4.7/Dustline-1.4.7-macOS.zip) · [Hear the mix](Play.mp4) · [Wave-by-wave results](Balance.md)

## M4 Max retest

Choose **Settings → Benchmark → Uncapped** and keep the same window size as the last run. The header should show both the FPS cap and VSync off. **Copy report** includes the frame times, render counts and an extra table with wave timestamps and CPU update time. **60 FPS** runs the normal comparison. Each writes a separate file. Leaving, cancelling or completing the test restores the original limits.

Matt’s 1.4.5 M4 Max High results were 32.78 FPS at the 1% low on The thaw line (58.45 ms worst), and 51.34 FPS at Ropewalk (29.71 ms worst). Those aggregate readings have no event timestamps. **An M4 retest is still needed.**

| High event, seconds into wave 10 | Before | After |
|---|---:|---:|
| The thaw line, Service van at 29.63 s, warm | 16.92 ms | 3.33 ms |
| The thaw line, same arrival, cold | 17.66 ms | 3.68 ms |
| Ropewalk, dredger damage at 27.07 s, cold | 26.97 ms | 0.90 ms |
| Ropewalk, linked train damage at 27.45 s, cold | 17.06 ms | 0.74 ms |
| Ropewalk, same two events, warm | 1.16 / 1.01 ms | 1.08 / 1.45 ms |

These are single-event **CPU scene update** measurements on the same Linux release runtime, with the 6129584 orders and only the vehicle changes from a7841fc applied. Each window used 450 ticks, Standard tilt and Play 165%. Cold means High on first visit. Warm means High again after Low and Medium. [Raw samples](Timing.csv) separate simulation from scene work. These measurements exclude drawing, GPU and display waits, sound and HUD. There is some timing noise on this shared host.

- **The thaw line.** The game built both track assemblies, body panels and bogies when a Service van entered. The local vehicle update alone took 15.99 ms warm and now takes 1.05 ms. The stop prepares the two liveries and boiler once. Vehicles share the rigid parts and have independent moving tracks and exhaust. This moves work to loading and keeps some extra resources in memory.
- **Ropewalk.** On first visible damage, finding a hanging plate’s hinge scanned 93,570 vertices on the dredger and 115,374 across the linked train. Their exact attachment points are now stored and tested against the mesh. Stationary transfer hardware also skips redundant movement updates. The earlier Pinch cab arrival already had a cached model in this test. The damage scans reproduce cold stalls, but a prior preset normally warms them. **I could not pin the original warm High spike to those scans.** Compare the worst-frame timestamp and CPU update in the new report before attributing it to a particular object.

All three presets keep the same meshes, textures, resolution and shadow settings.

[Benchmark controls](Settings.png)

## Sound

[Old clip](../Play.mp4) · [Same footage and event sequence with the new game mix](Play.mp4)

A short, bright attack on shots and metal impacts cuts through quieter engine noise. Heavy hits briefly lower the bed. The game limiter handles coincident peaks. The movie recorder now uses elapsed audio time for sound cooldowns even when a frame takes longer to render.

| Encoded 7.8-second clip | 1.4.6 | 1.4.7 |
|---|---:|---:|
| Energy below 200 Hz | 72.31% | 43.37% |
| Energy above 1 kHz | 5.33% | 24.80% |
| Loudest 50 ms above median | 6.77 dB | 13.12 dB |
| Integrated loudness | −20.1 LUFS | −16.2 LUFS |
| True peak | −6.8 dBTP | −1.1 dBTP |

The same 1.4.6 video frames isolate the mix change. [Replay the event sequence](../../../test/survey/mix_play.gd) through the live mixer. There is no loudness adjustment after capture. Measure the encoded result with `python3 tools/meter_mix.py --check review/pass/1.4.7/Play.mp4`. The readings describe this clip only.

## Choices on the road

All 21 Regional Line crews now have different first-refit numbers and distinct green comparisons. A faster cycle means more actions per second. Reach is relative to the selected crew’s current range. Training applies after the branch’s base values. Final refit power, costs and existing saves are preserved.

- [Ratchet](Refitrepeater.png) gets longer bursts and faster sustained fire on Q. E covers more ground and switches to aircraft faster.
- [Stovepipe](Refitmortar.png) gains 35 damage on Q and 31 on E. Q hits a wider patch. E reaches farther and spots buried Augers.
- The regional desk previously expected a maximum damage field on a fully upgraded support crew. That could leave its final line blank. The card now shows completion. Tests also follow the current pause menu through Settings and back.

At 250 scrap, a gold ticket opens an affordable crew’s refit choices for free. The old message lost its space to waves nine and ten. The new one stays separate from warnings and goes away while placing, selecting or aiming. A test exercises Matt’s 1,070 scrap case. [Wave nine](Wave9.png) shows an unattended four-post order. [The ram](Ram.png) shows a separate partially upgraded order with 909 scrap. Both are actual campaign captures.

![Upgrade ticket and ram warning](Ram.png)

## Standard on Deadwater Pass

The return groups arrive closer together in waves four to six, with tougher traffic through seven. The first lessons and the Toll collector’s eight-water cap are unchanged.

| End-of-wave water, no training, repairs or Spillway | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Four posts, 1.4.6 |20|20|20|17|17|17|16|11|9|0|
| Four posts, 1.4.7 |20|20|20|19|17|13|10|5|1|0|
| Reinvest, 1.4.6 |20|20|20|20|20|20|20|20|20|20|
| Reinvest, 1.4.7 |20|20|20|20|20|16|16|16|16|16|

The strong order stopped the Toll collector. Its four losses still concentrate in wave six. The separate [18 automated runs](Balance.md) include repairs and Spillway use and all won. The no-Stovepipe order finished Standard at eight after letting the Toll collector through. These are scripted checks on the first four stops. Human pacing and the new Mac performance remain to be tested.

The universal macOS archive passed separate arm64 and x86_64 signature checks, pack and Retina checks and a 90-frame Linux startup test of the exported game data. It is signed locally and has no Apple notarization.
