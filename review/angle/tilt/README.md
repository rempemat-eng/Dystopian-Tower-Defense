# Deadwater Pass   /   camera tilt

**K** cycles Standard, Overhead and Low in play or pause. Settings saves the choice with the profile. Standard is the default for both fresh starts and older profiles. Each move takes 320 ms of real time and holds the ground point at the centre of the screen. Click the zoom percentage to switch between Fit and Play.

Every view below is the same Standard replay. Wave 9, Dust ceiling, tick 3804, 12 water, 76 scrap, 26 vehicles and five crews. These are 1920 × 1080 High captures straight from Godot. Click to inspect the original pixels.

| Camera | Fit · 100% | Play · 165% |
|---|---|---|
| Standard · 35° | [![Standard Fit](StandardFit.png)](StandardFit.png) | [![Standard Play](StandardPlay.png)](StandardPlay.png) |
| Overhead · 48° | [![Overhead Fit](OverheadFit.png)](OverheadFit.png) | [![Overhead Play](OverheadPlay.png)](OverheadPlay.png) |
| Low · 29° | [![Low Fit](LowFit.png)](LowFit.png) | [![Low Play](LowPlay.png)](LowPlay.png) |

## Two landmarks to inspect

- Find the right blue tank beside the pumpjack, left of the crossing. The circular rim projects to **64.46 × 64.46 px** on all three Fit views. Its centre moves vertically with the height of the roof.
- Follow the diagonal from the northeast bend to the crossing. The two guide points on the ground stay at **(1335.77, 306.30)** and **(1172.23, 471.56)** to two decimals. The camera test also checks 13 intermediate positions along a straight line and 16 around a circle. There is no local warp or image stretch.

Fit uses a survey projection. A metre in either ground direction occupies 34.29 pixels. The road plan stays fixed while the height of structures, crews and vehicles projects with the tilt. This intentionally makes the difference between angles subtle at Fit. At Play the ground recedes more on Low, and Overhead gives more separation. At 300% all three are conventional orthographic views. The tradeoff is that a horizontal wheel or lid seen at Fit reads like a plan drawing. The earlier [29° versus 35° comparison](../restored/) records the previous framing before this change.

The scene uses live meshes. Occlusion follows the mesh. High casts from the site light and Medium projects a local crew shadow. Low keeps simplified contact shading. The static scenery cache on shadowless presets rebuilds at the new camera pose. The game never rotates or magnifies an old screen capture to animate the move.

[Capture procedure and verifier](../../logic/) · [Measured frame, positions and digests](Tilts.json)

## Settings and material checks

[Camera controls at 115% interface scale](Settings.png) · [Cross-preset test](../../../test/tilt_surface.gd)

The animated centre, land and height projection, roundness, pause state and cast direction checks passed at all four stops. The test also reverses the move while it is in flight. Adjusting the angle exposed a Road comb strip that used to ignore the road transform. The verge lead, strip and reel are checked at the same surveyed clamp now. The Works callout follows the bank coupling. The Cut's dispatch labels can use either side of the approach to clear a large HUD.

In a separate 1920 × 1080 Pass run we compared the first settled frame from the cached scenery against a fresh draw from the same camera. Each pair used the same simulation time and 57,600 sample positions. Counts are samples with more than a 10% difference in at least one channel.

| Graphics | Standard | Overhead | Low tilt |
|---|---:|---:|---:|
| Medium | 0 | 0 | 0 |
| Low | 0 | 0 | 1 |

The one outlier on Low repeated on the second run. This sampling checks for large cache alignment errors. It cannot certify every pixel or predict Mac frame times. Run `godot --resolution 1920x1080 --audio-driver Dummy -s test/tilt_surface.gd` with a display to repeat it.
