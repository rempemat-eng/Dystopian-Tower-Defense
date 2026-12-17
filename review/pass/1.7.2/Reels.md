# Crew firing exercises · 1.7.2

Each eight-second film shows Q3 first, then E3 at the four-second mark. The encoded ticket switches at 3.95 s, one video frame before the midpoint. Q selects the left path (L3 on the post) and E selects the right path (R3). The lower-left ticket identifies the crew and refits. The camera stays in the same position across the cut.

The exercise runs on Deadwater Pass at the standard 35° tilt, with a closer inspection camera, High materials and shadows. An isolated budget pays for the post and all five steps through the campaign upgrade function. The campaign road, targeting, projectiles, effects and sound mixer handle the encounter. No targets are fixed in place. The close crop, traffic order and extra scrap are specific to this exercise. Use these recordings to inspect the two final fittings. Measure frame rate and balance in the campaign.

The recordings isolate the work of each post. They predate the common front shield socket. See [the busy road](Tags/Busy165-Always.png) for the current plate position.

## Field checks

Every branch must produce a real shot or equipment action with a vehicle ID and at least one target point in frame. The counts below are events seen by the live effects queue. One release can produce several events, including separate Gun nest shots. A support action need not deal damage. The target count is the number of different vehicles addressed in each cut. The framing check tests the projected target position on the road, even for flying units.

| Crew and MP4 | Q3 events | Q3 targets | E3 events | E3 targets | What to watch |
|---|---:|---:|---:|---:|---|
| [Ratchet](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-repeater.mp4) | 17 | 1 | 25 | 2 | On the right path, watch both mounts follow the tanker. |
| [Gun nest](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-nest.mp4) | 37 | 5 | 22 | 4 | Several gunners choose separate moving targets. |
| [Long sight](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-sight.mp4) | 5 | 2 | 5 | 2 | Look for a single brief shot from the low hide across the bend. |
| [Stovepipe](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-mortar.mp4) | 6 | 3 | 3 | 2 | Compare the shell in flight with the later impact on the road. |
| [Cloudburst](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-flak.mp4) | 12 | 6 | 8 | 4 | Follow the barrels upward to the passing Gliders. |
| [Bottle rack](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-rack.mp4) | 5 | 2 | 2 | 1 | The left rack can fire again. The right rack holds a bottle in reserve. |
| [Pitch pot](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-pitch.mp4) | 7 | 3 | 7 | 3 | Compare the broad spray with the narrow jet. |
| [Road comb](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-comb.mp4) | 2 | 2 | 1 | 1 | The rider crosses first. The right fitting waits for the tanker. |
| [Tow hook](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-winch.mp4) | 7 | 1 | 7 | 1 | The cable follows the moving cab from the high and low drums. |
| [Standpipe](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-standpipe.mp4) | 7 | 4 | 8 | 4 | Watch the water strike light traffic on the approach. |
| [Line gang](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-gang.mp4) | 3 | 3 | 3 | 3 | Watch the cable catch the load as the tanker slows. |
| [Gritter](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-grit.mp4) | 4 | 4 | 3 | 3 | Look at road level by the front wheel. The grit kick is small. |
| [Blade crew](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-blade.mp4) | 2 | 1 | 3 | 2 | Two spinning discs on the left, a chain bar on the right. |
| [Rag picker](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-sorter.mp4) | 4 | 4 | 3 | 3 | Watch the rolls cycle and the right fitting issue a scrap receipt. |
| [Stand scale](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-decant.mp4) | 3 | 3 | 3 | 3 | The scale slows tankers. The right fitting earns scrap. |
| [Checkweigher](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-scale.mp4) | 2 | 2 | 3 | 3 | Watch the first tanker slow and the queue tighten behind it. |
| [Mooring post](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-capstan.mp4) | 1 | 1 | 2 | 2 | The line catches passing riders, even in mixed traffic. |
| [Night watch](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-watch.mp4) | 10 | 1 | 10 | 1 | The lamp follows the tanker. The post marks it for another crew. |
| [Condenser](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.2/Crew-condenser.mp4) | 4 | 3 | 4 | 2 | Look for short steam pulses from the side outlet. |

## Findings

The first takes revealed missing cables. Portable crews acted in the simulation, but the renderer did not receive the release to draw their cables. Line gang and Mooring post now pass their releases to the same moving hitch system as the other working lines. The mixed Mooring post exercise shows the shackle at the front wheel around 0.8 s and 4.8 s. In the first cut a tanker briefly hides the rider around 1.0 s as it overtakes.

The Stovepipe shell now keeps its launch position as the tube recoils. At Play zoom the Pitch pot spreads burning droplets and the Standpipe jet arcs to the moving cab. The close views favour mechanical motion. Grit, small sparks and steam dissipate quickly, so pause just after the first action to inspect them. The Line gang works on passing cargo here. Its cart release, the Gritter on skis and the Mooring post against floats need their respective home stops.

260 of 260 event positions fell within the framing check. All 19 recordings passed their GitHub size and SHA-256 checks. Each film decoded to 160 frames at 1920×1080 and 20 frames per second, with stereo AAC. The least active four-second window still contained 80 distinct decoded frames of 80. Four-second mono audio levels ranged from -46 to -18.6 dBFS RMS. Music was muted to isolate the traffic and equipment mix.

I sampled both paths near the first release and again 300 ms later, alongside the decode checks. The checks catch a missing release, a missing target in frame, a frozen clip or a missing soundtrack. They cannot prove clearance of every finger, cable and muzzle between samples.

[Download the checks and capture revisions](ReelProofs.json). Each MP4 link above points to the 1.7.2 release.

To reproduce one recording from an imported project, run `bash test/frontier/line/crew_reel.sh repeater /tmp/field` with Godot 4.7.2, FFmpeg and a 1920×1080 display. The headless command `godot --headless -s test/frontier/line/crew_reel.gd -- audit` checks firing opportunities on all 38 paths without capturing video.
