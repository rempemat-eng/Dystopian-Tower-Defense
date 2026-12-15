# Live road inspection

Open a PNG at actual size. To report a defect give the folder, filename and cell, for example `limekiln/NE-Clear.png D11`. Each 1920 × 1080 image has sixteen 120 px columns numbered 1 to 16 from the left and nine 120 px rows lettered A to I from the top. A1 starts at (0, 0), B2 at (120, 120) and I16 at (1800, 960). The grid is a reference only. Neither lines nor labels cover the evidence.

| Stop index | Folder | Standard order | Road sections checked simultaneously |
|---|---|---|---|
| 0 | `deadwater` | Tow | Approach to the first crossing, reservoir loop, return past the second crossing |
| 1 | `limekiln` | Lift | High grade, rail grade, common road below the scale |
| 2 | `salt` | Points | Lease approach, assay return, manifest straight |
| 3 | `coast` | Lock | Inbound, low road around the intake, elevated return |

Start at **Fit** for context. Read the four Play frames **NW**, **NE**, **SW** and **SE** at 165%. In the corrected survey projection they overlap by 672 Play pixels across and about 882 down. Each view has a **HUD** frame and a **Clear** frame. Only the HUD and navigation layer are hidden in Clear. The world retains the live effects, damage gauges, weather and vehicles. The camera moves, the game clock stays fixed.

A completed folder has ten PNGs and a `Frame.json` from the same capture. The record identifies the dispatch, its 60 Hz tick, the shopping order, prior wave results, firing crews, vehicle counts by section, actual renderer and each file's SHA-256. Each camera view lists its rectangle in Fit pixels (left, top, width, height) and the cell of each in-frame model origin by ID. An origin can sit behind another object. Check the Clear frame for sight lines.

**Reading depth.** In `depth-v1` records the camera stays at 35° throughout. At Fit a metre along the ground toward the back of the map projects to 80% of the width of a metre across. At Play this falls to sin(35°), about 57.36%. Each Play view spans 1163.64 × 912.93 Fit pixels on the ground. The fields `pitch_deg`, `zoom`, `depth_ratio` and `depth_scale` record the measured pitch, magnification, projected metre ratio and stage stretch for each view. The labels use the model as drawn. In `origins_px`, the three coordinates are native screen x, screen y and the y of the same point lowered to ground level. This lets the verifier match an elevated truck or Glider across views without moving its cell to the ground.

Earlier 29° and 35° records without a projection field used uniform zoom with 672 × 378 Play pixels of overlap. The verifier preserves their original cell checks. Their manifests alone cannot distinguish the two historic pitch angles.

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

## Verify captures

Run this from the repository root with Python 3.9 or newer. Supply one or more map folders. No Godot process or third-party packages are needed.

```sh
python3 test/logic_frames.py review/logic/deadwater
python3 test/logic_frames.py review/logic/deadwater review/logic/limekiln review/logic/salt review/logic/coast
```

The verifier requires ten distinct native frames per stop. It checks the PNG headers, chunk CRCs, manifest hashes and filenames, rejects repeated compressed image data, and checks the replay history, traffic counts and firing IDs. It confirms the four pan limits and tests whether the reported 120 px cells could describe the same model origins across views. A missing or inconsistent folder makes the command exit with a failure. It does not decompress the image pixels or judge visibility through scenery. Inspect the HUD and Clear pairs at actual size for that.
