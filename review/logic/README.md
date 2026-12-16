# Live road inspection

## Regional Line

The latest Rag mill grid includes the Patch balloon. The shutter caught eight road vehicles and one aircraft on Knock off at 47.05 s, with two posts firing. Post 3 was sold before the last dispatch for this inspection run. The aircraft no longer counts toward road coverage. [Prior mill grid](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/f7c98a6/review/logic/mill).

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/mill/play.gd -- /tmp/line/mill --grid 1 10 2823 --line
python3 test/frontier/verify_grid.py /tmp/line/mill
```

For each stop use the current Frame.json for the exact tick, order and cells. Older examples below describe earlier runs.

## Proving shifts

All four proving shifts use the same 120-pixel cells as the campaign. See [the eight-stop trial](../inland/) for the connected mill yard, lock hardware, quay ladders, snow returns, installed crew fittings and stock gauges. [The earlier west yards](../grid/) are retained for comparison. Inspect one frozen Standard dispatch at 35° per stop. Each folder has Fit and the four 165% corners with and without the HUD. Each pair comes directly from the 1920 × 1080 game viewport. The four `Frame.json` records give per-view actor cells, checksums, bounds in the 1280 × 720 layout and the occupied road sections.

| Map and order | Wave ten clock | Ground traffic at the shutter |
|---|---:|---|
| [Ropewalk · Tail race](canal/Fit-Clear.png) | 30.05 s | Seven on the west approach, one crossing, one east |
| [Rag mill · Late cover](mill/Fit-Clear.png) | 45.20 s | Four on returns, three in the court, two beyond the merge |
| [Dry Dock 12 · On the hook](dock/Fit-Clear.png) | 45.50 s | Three on the lift route, six on the pump road and one beyond the merge. The workshop is taking a hit. |
| [The thaw line · Backwash](thaw/Fit-Clear.png) | 52.35 s | Two on the railhead approach, seven on the middle return and two approaching the oil rack. The boiler missed its thaw. |

Reproduce in fresh output folders. The switches after `--grid` select order index, dispatch and tick.

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/canal/play.gd -- /tmp/grid/canal --grid 4 10 1803
godot --windowed --resolution 1920x1080 -s test/frontier/mill/play.gd -- /tmp/grid/mill --grid 3 10 2712
godot --windowed --resolution 1920x1080 -s test/frontier/dock/play.gd -- /tmp/grid/dock --grid 0 10 2730
godot --windowed --resolution 1920x1080 -s test/frontier/thaw/play.gd -- /tmp/grid/thaw --grid 0 10 3141
python3 -B test/frontier/verify_grid.py /tmp/grid/canal /tmp/grid/mill /tmp/grid/dock /tmp/grid/thaw
```

## Campaign archive

**Current inspection set.** The Cut, Exchange and Works use the refreshed geometry. Their original clocks and simulation fingerprints were retained. The Pass still uses the initial four views so older cell reports remain reproducible. See [first](../grid/pass/Findings.md) and [second](../grid/pass/Second.md) correction pairs. See also the [corrected Limekiln pair](../grid/cut/). Keep using the files in this folder for grid reports. The [earlier full set](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/48ccd9eaa102517b18a5cdf6884def1276f07b7d/review/logic) is pinned for comparison.

Open a PNG at actual size. To report a defect give the folder, filename and cell, for example `limekiln/NE-Clear.png D11`. Each 1920 × 1080 image has sixteen 120 px columns numbered 1 to 16 from the left and nine 120 px rows lettered A to I from the top. A1 starts at (0, 0), B2 at (120, 120) and I16 at (1800, 960). The grid is a reference only. Neither lines nor labels cover the evidence.

| Stop index | Folder | Standard order | Road sections checked simultaneously |
|---|---|---|---|
| 0 | `deadwater` | Tow | Approach to the first crossing, reservoir loop, return past the second crossing |
| 1 | `limekiln` | Lift | High grade, rail grade, common road below the scale |
| 2 | `salt` | Points | Lease approach, assay return, manifest straight |
| 3 | `coast` | Lock | Inbound, low road around the intake, elevated return |

Start at **Fit** for context. Read the four Play frames **NW**, **NE**, **SW** and **SE** at 165%. At Standard in the square Fit projection they overlap by 672 Play pixels across and 907.2 down. Each view has a **HUD** frame and a **Clear** frame. Only the HUD and navigation layer are hidden in Clear. The world retains the live effects, damage gauges, weather and vehicles. The camera moves, the game clock stays fixed.

A completed folder has ten PNGs and a `Frame.json` from the same capture. The record identifies the dispatch, its 60 Hz tick, the shopping order, prior wave results, firing crews, vehicle counts by section, actual renderer and each file's SHA-256. Each camera view lists its rectangle in Fit pixels (left, top, width, height) and the cell of each in-frame model origin by ID. An origin can sit behind another object. Check the Clear frame for sight lines.

**Reading depth.** In `survey-v2` records Fit gives a ground metre equal width and depth. Standard uses 35° and its 165% Play view covers 1163.64 × 931.03 Fit pixels on the ground. The matching `state_sha256` values represent a frozen clock, reserves, scrap and the identities and positions of crews, vehicles and wrecks. The fields `pitch_deg`, `zoom`, `depth_ratio` and `depth_scale` record the measured pitch, magnification, projected metre ratio and stage stretch for each view. The labels use the model as drawn. In `origins_px`, the three coordinates are native screen x, screen y and the y of the same point lowered to ground level. This lets the verifier match an elevated truck or Glider across views without moving its cell to the ground.

The verifier also reads the earlier `depth-v1` projection with a 35° camera, 80% depth at Fit and sin(35°) at Play. These panes overlap by 672 × 882.36 Play pixels. Earlier 29° and 35° records without a projection field used uniform zoom with 672 × 378 Play pixels of overlap. The verifier preserves their original cell checks. Their manifests alone cannot distinguish the two historic pitch angles.

## Reproduce

Use an imported Godot 4.7 source checkout. This example runs a fresh game on the Cut. A 1920 × 1080 desktop and a graphics driver are needed to write the native PNGs.

```sh
godot --audio-driver Dummy --resolution 1920x1080 -s test/grid_capture.gd -- --stop=1
```

- Use `--out=/absolute/directory` for a scratch copy. The map ID is appended. By default the command writes into this directory.
- To repeat a specific recorded window pass its `--plan=NAME` and `--at=WAVE:TICK`. The run still starts at wave one.
- For checks without a GPU, start with `godot --headless -s test/grid_capture.gd -- --check`. Use `--stop=1 --scan` in place of `--check` for the window search, or `--stop=1 --dry` for a live replay and camera validation without writing files.

The search checks waves eight through ten, preferring simultaneous traffic on all listed roads, then a train spread around the site. A qualifying instant needs at least four crews, eight vehicles and a crew firing in the latest 50 ms. Aircraft, submerged Augers and entrants outside the visible carriageway do not count towards road coverage. The test rejects missing road sections. These are **convoy roads**. Service drives, worker paths and rail sidings have no scheduled convoy traffic.

The game starts in Standard with the tutorial marked complete in memory and persistence disabled. The pilot from `test/defense.gd` signs out the crew and issues regular commands every quarter second. Earlier ticks run without drawing. The last two seconds or more run through the scene's own simulation, camera, HUD and effect updates. No wave numbers, balances, tower or vehicle states are injected. High uses full native resolution with automatic reductions off. A dry pass verifies game state and projection only. Use the PNGs for visual judgments.

## Compare camera tilts

Run a single busy dispatch at the Pass and freeze it once. This command writes six 1920 × 1080 frames with the HUD visible and one `Tilts.json` directly in the chosen folder. The three Play views use the actual 165% opening camera for the Pass. Fit shows the whole site.

```sh
godot --audio-driver Dummy --resolution 1920x1080 -s test/grid_capture.gd -- --tilts --plan=Tow --at=9:3804 --out=/tmp/dustline-tilts
python3 test/logic_frames.py /tmp/dustline-tilts
```

| Setting | Camera | Fit | Play | Play ground scale across × down |
|---|---:|---|---|---:|
| Standard | 35° | `StandardFit.png` | `StandardPlay.png` | 1.65 × 1.16 |
| Overhead | 48° | `OverheadFit.png` | `OverheadPlay.png` | 1.65 × 1.30 |
| Low | 29° | `LowFit.png` | `LowPlay.png` | 1.65 × 1.10 |

Low here means camera tilt. All six images use High graphics. In each Fit record `landmarks_px` gives four points on the rim of the eastern blue tank in the pump pair west of the junction, plus both ends of the diagonal road segment on the eastern return. The verifier checks them against surveyed distances and the tank height. No annotations are drawn in the PNGs.

## Verify captures

Run this from the repository root with Python 3.9 or newer. Supply one or more map folders. No Godot process or third-party packages are needed.

```sh
python3 test/logic_frames.py review/logic/deadwater
python3 test/logic_frames.py review/logic/deadwater review/logic/limekiln review/logic/salt review/logic/coast review/angle/tilt
```

The verifier requires ten distinct native frames per stop or six per tilt comparison. It checks the PNG headers, chunk CRCs, manifest hashes and filenames, rejects repeated compressed image data, and checks the replay history, traffic counts and firing IDs. It confirms the four pan limits and tests whether the reported 120 px cells could describe the same model origins across views. A missing or inconsistent folder makes the command exit with a failure. It does not decompress the image pixels or judge visibility through scenery. Inspect the HUD and Clear pairs at actual size for that.

The two independent runs of the Pass share a control image. Only `deadwater/Fit-HUD.png` and `tilt/StandardFit.png` may repeat across folders, and only if both the file and simulation hashes match.
