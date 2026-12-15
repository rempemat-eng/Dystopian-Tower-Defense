# The dry road · desert approval plate

![Seven proposals for the inland convoys](DryRoad.png)

One illustrated concept sheet for review, made with image generation. The seven slots are studies of shape. Nothing on this page changes issued vehicles, road widths, traffic, saves or balance. Close illustrations enlarge the smaller machines. There are no in-engine scale claims here.

| Sketch | What should survive at a glance | Why the crew built it |
|---|---|---|
| Runner | An open fork, two drum tyres and a torn flag | A scout slips along the shoulder and takes back enough water for the outriders. |
| Breaker | Buried roof, high rear axle, exposed engine, orange nose | A Buggy crew strips a coupe down to the floor, leaving a place for the gate rider and a rail to shoulder past debris. |
| Picker | A second cab perched over the first, open triangle behind | A lookout finds the next wreck above the dust. Keep the operator and the recovery line in sight when the Picker stops. |
| Auger | A turquoise coupe crouched on tracks | A tunnel crew saves the steel roof and shutters. The leading spiral tells the player what will happen at soft ground. |
| Bowser | Broad tank, tiny offset cab, ragged sun deck | The largest single draw in an ordinary train needs a hose hand, shade and a way up the tank. |
| Road boss | Black coachwork, ivory band, red pennant | First pick of the salvage goes to the boss who divides the water. The one intact shell should look expensive among the others. |
| Last Draw | Plough, high lookout and two tanks on separate pivots | The inland cisterns send their entire reserve train for the last run. Each tank needs its own wheel path through a bend. |

Before issue, check the hanging hook, the trike width on both shoulders and the Bowser's deck access. A two-trailer train needs an articulated clearance test at crossings and gates. The long forks, huge wheels and high nests on this plate deliberately test the upper limit. Keep the profile even if tyre and crew proportions need to come back towards the existing roads.

## On the road   /   issue 08

The [one-page register](Fieldbook.pdf) and [transfer matrix](../../EXPANSION.md) describe the proposed rules. Each plate below shows the original illustration, a 400 × 264 crop at actual Play size and the same model inspected with a tighter lens. Open the PNG at actual size to judge the small image. The right side is closer than the player can zoom.

These are seven live 3D prototypes on the same stretch of Deadwater Pass. Godot 4.7.2, Compatibility, High, 4× MSAA, 1920 × 1080, 35°, Play 165%. The small windows were recaptured with the Standard tilt projection from 6f4704d. The enlarged views retain the uncorrected inspection lens at 35°. [Issue 07](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/6709785/review/dry-road) preserves the pre-tilt comparison. Each pose is staged alone to isolate shape and shadow. No hand-painted replacement pixels, new traffic behaviour or campaign changes. Each vehicle is uniformly fitted to its allotted length in road units. These lengths are separate from the full-size donor dimensions.

| Job | Play pixels, rounded | Read and reservation |
|---|---:|---|
| [Runner](01-Runner.png) | 52 × 54 | The open fork and the rear tyres survive. The individual spokes disappear at Play. |
| [Breaker](02-Breaker.png) | 76 × 63 | Two rail buffers replace the teeth. The rear tyre carries the silhouette. The gate rider is difficult to see. |
| [Picker](03-Picker.png) | 59 × 67 | Lookout and boom make an open triangle. The loose hook still needs a live towing test. |
| [Auger](04-Auger.png) | 91 × 73 | The shuttered roof and leading screw read well. The treads are clearer than the original paint colour at Play. |
| [Bowser](05-Bowser.png) | 102 × 114 | The canvas deck makes this the tallest ordinary load. Test the high silhouette against a nearby crew before issue. |
| [Road boss](06-Roadboss.png) | 87 × 67 | The black coachwork and ivory stripe carry at distance. The signal flag needs motion to read as a command. |
| [Last Draw](07-LastDraw.png) | 267 × 236 | Two separately banded tanks replace the line of pennants. This is a straight-road pose. The drawbars still need two live pivots and turn clearance. |

### Reproduce

Use the current camera for Play. To match these plates precisely, render the inspection crops with the 6709785 checkout first, then return to this revision and add `--play-only` after the jobs in the second Godot command. This leaves the original inspection crops intact. The mesh stock is generated locally. Blender samples ambient occlusion in 22 directions. The game shades the surface and casts the shadows. The plate writer verifies both Godot rectangles in each finished document against the source RGB bytes.

```sh
mkdir -p /tmp/board
jobs="runner breaker picker auger bowser chief train"
godot --headless -s test/dry_road/cast.gd -- /tmp/board $jobs
blender -b --python test/dry_road/bake.py -- /tmp/board/*.raw
godot --resolution 1920x1080 --audio-driver Dummy -s test/dry_road/road.gd -- /tmp/board $jobs
python3 test/dry_road/plates.py /tmp/board
```
