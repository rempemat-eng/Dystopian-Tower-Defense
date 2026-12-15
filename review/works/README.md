# Low Tide Works · No moorings

**Standard, Lock, wave 8 at 62.8 s.** Six vehicles on the approach, eight on the low road and one on the return span. The replay reached the same game state as the [original inspection](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/Frame.json), including crew positions, salvage and traffic. These are native 1920 × 1080 High frames with the HUD hidden. Open either image to inspect it at actual size.

| View | Before | After |
|---|---|---|
| Lower queue · Play | [![Earlier south-west view](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/SW-Clear.png)](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/SW-Clear.png) | [![New south-west view](SW-Clear.png)](SW-Clear.png) |
| Crossing · Play | [![Earlier south-east view](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/SE-Clear.png)](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/SE-Clear.png) | [![New south-east view](SE-Clear.png)](SE-Clear.png) |
| Fit | [![Earlier overview](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/Fit-Clear.png)](https://raw.githubusercontent.com/rempemat-eng/Dystopian-Tower-Defense/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic/coast/Fit-Clear.png) | [![New overview](Fit-Clear.png)](Fit-Clear.png) |

The sun now catches the visible sides of the cabs. Cool fill reaches the queue under the span. Wet slate gives the tyres a lighter backdrop. Fewer chips and lamps compete with moving traffic. The surge keeps its green colour while the sea and settling tanks pick up the grey sky. The yellow warning signs, tidal banks and dry line still mark the same ground.

Two construction errors showed up outside the lanes. The quay paving overlapped neighbouring pours by up to 31 mm and the bright lips on puddles lay exactly on the water triangles. The paving now shares corners and the reflections sit 2 mm above the film.

## What the change buys

In the south-west Play frame, the median separation between the dark wheel band and nearby paving rises from **31 to 41** on a 0–255 luma scale. Bright cab detail was already distinct. The lightest tenth of the queue begins 85 points above the paving in the old frame and 82 above it in the new one. The improvement is strongest at the wheels. A vehicle directly below the flyover is still hidden by the physical deck.

Measurements use Rec. 709 weights on PNG RGB. The fixed rectangles below use pixel coordinates from the top left, ending before the last x and y. They sample the same strip of traffic in both captures.

| South-west sample | Before | After | Rectangles |
|---|---:|---:|---|
| Road median | 57 | 80 | 790,772–973,805 and 1491,817–1594,862 |
| Wheel band median | 26 | 39 | 1135,831–1233,846 · 1264,840–1346,857 · 1372,844–1452,860 |
| Queue 90th percentile | 142 | 162 | 1135,794–1233,833 · 1264,800–1346,840 · 1372,808–1452,843 |

## Bank 1 · follow-up

The Fit replay above exposed a separate problem. The number board sat on the first post and its diagonal leader crossed the second. The gauge now hangs from the dry end of the P04 service walk. That strip of concrete was already reserved, so the fix takes no land from the player. A held crew hides a gauge that would cover its preview.

The three native crops below use a short setup in the running game with the first three Lock posts upgraded from a test budget. They isolate the control at rest and while aiming. The original wave replay above is unchanged.

| Fit | Fit · Pump selected |
|---|---|
| ![All three posts beside the service-walk gauge](BankFit.png) | ![Expanded clock and hit target clear of the three posts](BankPump.png) |

![Play view at the same service walk](BankPlay.png)

## Repeat

```sh
godot --headless -s test/coast_art_test.gd
godot --headless -s test/tide_signs_test.gd
godot --windowed --resolution 1920x1080 -s test/works_proof.gd -- --stop=3 --plan=Lock --at=8:3768 --out=/tmp/works
```

The replay writes three images to `/tmp/works/coast`. Its state fingerprint begins `287b1242c6718d33`.
