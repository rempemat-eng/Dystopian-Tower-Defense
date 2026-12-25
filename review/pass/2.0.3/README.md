# Dustline · Union equipment review

## Road comb and Standpipe follow-up

[Road comb before and after](Road-comb.png) · [Deadwater Pass at 100%](Road-comb-Play100.png) · [Standpipe study](Standpipe-study.png)

The two updated sheets compare against `68ec38ad`. Open them at actual size. The Play columns use the 100% and 165% projections at 1920 × 1080, with the same 35° direction for the close view. Only the daylight frame includes the world, HUD and stage tabs.

### Road comb

On the [daylight frame](Road-comb-Play100.png), look just below and left of the box junction. The return cable leads from the five points to the strip across the south road. Ratchet, Stovepipe and Pitch pot share the crossing. This is wave 3 on a return visit with Road comb unlocked, at 27.6 seconds with 11 live raiders. All four posts are Issue. The replay sells the starter and pays for each placement from the regular budget and two opening waves.

I removed both roof-era attachments. The projecting points are a third taller and about a third wider at their roots. Two links fold flat into the formerly empty half of the Issue skid under a retaining strap. Its tallest tooth reaches 0.662 model units, below the top of Tow hook’s Issue drum at 0.726. The deployed strip and the cable attachment stay put.

| Visible part | Source and decision |
| --- | --- |
| Hinged row, folded tail, single low take-up drum, motor, spare links and stop roller | `tools/crews/union.py` builds the stock. `stamp.py` distinguishes the Issue fold from refit spares. `braces.gd` supplies the existing timber bearers. `pack.gd` rebuilt only the five Road comb assemblies, at both mesh details. |
| Pair of drums on stilts on the left branch, single-post board with three blocks on the right | Both came from the old roof carrier in `src/regional/line/refit_shapes.gd`. The attachment call in `src/shift_hands.gd` now skips that carrier for Road comb alone. Its low trip pawl still moves. The regional source is unchanged. |
| Black verge rollers, outboard spare-tooth trays, high orange chain return and forked clamp | `src/field_road.gd` builds these paid fittings. These sheets still show their height on main. Claude’s lower versions are on the separate branch. Check the combined silhouette once the branches meet. |
| Deployed mat, cable and brass outlet | `src/depots.gd` supplies the mat and cable. The rebuilt outlet still encloses its splice. No changes to reach, charges, slowing or payment. |

At 100%, the occupied image height falls from 95 to 81 pixels at L3 and from 108 to 88 at R3. The Issue view keeps its 68 × 74 pixel bounding box, including the shield. The teeth fill more of that space. The side fittings remain conspicuous on this branch, especially at L3.

### What do the plate strokes mean?

The short **upright strokes** left of the department glyph count the old three machinery models. `src/field_refits.gd` selects a model, `src/shift_hands.gd` passes its level to `src/union_mark.gd`, and that level sets the stroke count. The separate screen tag in `src/stage_plate.gd` uses the purchased stage and branch.

| Tag in play | Upright strokes |
| --- | ---: |
| I, II, III | 1 |
| L1, L2, R1, R2 | 2 |
| L3, R3 | 3 |

So **the strokes can disagree with the tag**. A III post still has one stroke. The tag is authoritative. The short horizontal dashes under the glyph record permanent Training. The small ticks above a colour-blind tag identify the department.

**Proposal only.** Retire the upright strokes. Keep the department stencil, Training dashes and accessibility ticks. Use the existing stage tag alone for purchased tiers, including its gold edge and its Always, Hover and Off settings. No plate, tag or Training behaviour changed in this pass.

### Standpipe, study only

The [five-step study](Standpipe-study.png) keeps one working end. A stock operator uses the existing two levers on the fixed walkboard. Two stationary pilot lines run from the control sockets to a hydraulic drive below the swivel. The nozzle can turn past the operator without dragging a handle through their body.

| Step | What changes |
| --- | --- |
| I | Lower flanged column, pressure dial, shut-off wheel and tapered monitor. |
| II | A two-port gauge manifold on the right compares supply and delivery pressure. |
| III | A finned charge pump and drive wheel sit beside the inlet. |
| L3 · Return main | A cylinder in two saddles supplies a second surge through a longer, reinforced nozzle. |
| R3 · Washdown | A screened intake feeds a flat fan shoe for a broad wash. |

I measured the column from its footing to the top of the horizontal swivel casting, excluding the upturned barrel. The ratio to the operator’s boot-to-helmet height is **1.50** (0.878 / 0.584). The first clearance run caught the mating surfaces of the fixed race and moving collar. The revised bearing has 0.001 model units of running clearance.

The bottom row shows the longer L3 nozzle at four bearings. The motion check used 72 headings at 5° intervals and 12 points through the live operator stroke at each heading for all five models. It checked both lever tips and both cuff ends against the palms. Across **4,320 poses** the greatest separation was below 0.000001 model units. The triangle test found **zero intersections in 272,160 sampled pairs**, including the rotating head against the stationary equipment and operator. This is a sampled mechanical check. The study has no gameplay registration, jet or baked mesh. The existing Standpipe stays in play pending Matt’s choice.

### Follow-up checks

The bank comparison found the other 45 assemblies unchanged across 194 joint meshes, including portrait bounds and transforms. The issued-stock suite checks all five tooth tips, both stowed links, the cable ferrule and the absence of the old high attachments. The campaign clearance checks cover 28,410 poses of 198 configurations. Replaying the daylight frame on an isolated copy of the committed sources produced a byte-identical PNG.

[Follow-up verification log](Follow-up.txt) includes the sweep, bank comparison and standard `test/check.sh` output. A Git repack filled temporary storage partway through testing. After clearing the incomplete pack, I kept the 13 clean suite results completed before the storage problem, reran the other 185 suites and ran the full shell harness over their output and exit codes. Each Godot suite ran in its own user directory. The paused local drafts were excluded. The original optional Inland results are recorded separately below.

To reproduce the motion check, run from the project root with a temporary output directory.

```sh
out=$(mktemp -d)
godot --headless -s tools/crews/standpipe_sweep203.gd -- "$out/poses"
c++ -std=c++17 -O3 test/survey/crossings.cpp -o "$out/crossings"
"$out/crossings" "$out/poses"
```

On a display, render the left columns on `68ec38ad` with the updated comparison tools, then the right columns on this revision. Use the same absolute paths on both runs. Use a scratch profile for the daylight replay.

```sh
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/before" - comb,standpipe
# On the revised tree
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/after" - comb
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/after" study standpipe
python3 tools/crews/sheets203.py "$out/before" "$out/after" "$out" comb standpipe
XDG_DATA_HOME="$out/profile" godot --windowed --resolution 1920x1080 --audio-driver Dummy -s tools/crews/road_play203.gd -- "$out/Road-comb-Play100.png"
```

## Original five crew comparisons

These five accepted sheets still compare `1b492540` with `68ec38ad`. Each is a native Godot render with the operator in place on staffed posts.

| Sheet | What to look for |
| --- | --- |
| [Blade crew](Blade-crew.png) | The bare Issue boom gains two upright spare discs at II and a separate high coolant tank at III. Both ride the turning bed. |
| [Stand scale](Stand-scale.png) | The measuring can stands on its own side stool at II. A tall pipe hooks over it at III. |
| [Line gang](Line-gang.png) | A raised cutting jaw on the right at II, a broad reduction wheel on the left at III. |
| [Mooring post](Mooring-post.png) | An upright coil in two supports at II, paired bollards above it at III. |
| [Condenser](Condenser.png) | The E branch keeps its return hood at R1. A braced radiator rises on the opposite side at R2. |

### How much of the outline changed?

This measures the **difference between adjacent tiers** in each build. Each cell gives the old and new percentages of occupied pixels belonging to just one tier, divided by the union of the two masks. The threshold is half opacity. A higher value means a larger change in outline. It cannot tell us whether a new player recognises the part.

| Upgrade | Play 100% | Play 165% |
| --- | ---: | ---: |
| Blade crew I → II | 4.7 → 10.2 | 4.2 → 8.9 |
| Blade crew II → III | 2.7 → 7.9 | 2.7 → 5.7 |
| Stand scale I → II | 5.8 → 7.9 | 5.2 → 7.1 |
| Stand scale II → III | 1.8 → 5.7 | 1.7 → 8.3 |
| Line gang I → II | 6.7 → 10.2 | 7.4 → 10.8 |
| Line gang II → III | 6.9 → 11.0 | 7.5 → 11.7 |
| Mooring post I → II | 6.0 → 11.0 | 5.5 → 9.4 |
| Mooring post II → III | 2.9 → 5.1 | 3.0 → 6.7 |
| Condenser R1 → R2 | 4.0 → 7.4 | 4.3 → 7.7 |

The smallest remaining change at 100% is the pair of bollards. Look for the taller tops behind the rope coil. Blade crew III is easiest to recognise by height when the boom swings across the tank.

### Original verification

Paid tier fittings are mounted at runtime by `src/field_kit.gd` and `src/field_works.gd`. Line gang keeps the road fittings already in use. The new pieces share the same post lifecycle and use their own mesh keys. The protected Road gang file is unchanged.

- The model suite passed 1,762 checks. The issued-part suite passed 144, including new checks for the five tooth peaks and the cable ferrule at both detail levels.
- The all-stage check exercised 198 configurations over 28,410 poses. It reported zero intersections in 614,198 fitting pairs and 3,836,194 operator pairs. This samples the motions and does not prove clearance at every intermediate instant.
- The sheets use `tools/crews/compare203.gd` with Godot 4.7.2 and High meshes. For the original comparisons, use the tools at `68ec38ad` on both checkouts.

## Salt Exchange and Inland verification at `68ec38ad`

**Salt Exchange Standard is winnable.** Closed ground finished with 11 water, 37 scrap and no spells. The previous ten-wave replay won with 18 water. These earlier results are unchanged.

I ran `INLAND=1 bash test/check.sh` on an isolated copy of the candidate, excluding the paused drafts. The main section passed through startup. The first Inland run caught the incomplete yard fixture below. I fixed it, reran that test and resumed the Inland section. The independent Godot processes ran in parallel. The harness checked their output and exit status, reusing the completed results for unchanged suites.

The final checks include all 24 Second call orders, 12 Back shift orders and 40 native grid frames. [Check output, original error and recovery](Checks.txt) · [Salt data](Salt.json)

## Inland tests

All nine named suites were retained. The fixes change their expectations or purchase orders. All purchases still come out of the earned budget. The five requested regional assertion suites passed 1,906 checks. All 12 Back shift runs completed in the original order, with nine wins and three losses. Each site and difficulty has at least one winning order.

| Test | What was stale and what the test now verifies |
| --- | --- |
| `frontier/copy_test` | Covered drays used to be washed. The guide now teaches Night watch or detection within 4 m, including on Dry shift. The test rejects the old wash advice. |
| `frontier/contracts_test` | The old “Strongest” call disappeared. Test the spent-brake Checkweigher cue, the available brake key and twelve plates, plus the boiler countdown during salvage. |
| `frontier/workyards` (additional) | The partial map omitted the district ID and third road. The test claimed 46 clean checks even while Godot was reporting script errors. Load each complete site definition and print the suite name so the harness recognises the result. The same 46 checks now run cleanly. |
| `frontier/winter_clearance_test` | Use the current drive builder and include rescue access, new stock, snow rounds and windbreak in clearance surveys. |
| `frontier/relief/art/rigs_test` | Check the Ice runner's enlarged visual length against its actual queue allowance. Use the dock definition for regional finish and all three road fields. |
| `frontier/relief/bends_test` | A paid Spillway consumed the comparison budget. Hold spending and the 31 sleds fixed, varying only Long sight's position. The two oil traces are 14/14/14/5 and 14/14/9/0. |
| `frontier/return/runs` | Ropewalk's old Scale house order failed to cover heavy cabs. Buy Long sight in place of the second Ratchet. Keep the control order, both sites, three difficulties, local objectives and win requirement. |
| `challenges_test` | The old Ballast order lost on wave 9. Keep pad 02 closed, cover the return with two Ratchets and buy Listening set on 07. The ten-wave Standard replay passes 4 checks. |
| `speed_test` | Use the same purchases and crane calls. All 23 checks pass, comparing the 2× live scene after reloads with uninterrupted 1×. |
| `overtime_replay_test` | Press lost on wave 8. Start with the revised order and put the extra Ratchet on 02 because 07 is occupied. Overtime leaves 02 open. All 189 checks pass through wave 15 with 18 water and 156 scrap. |

The Scale house order finishes Ropewalk with 20, 20 and 15 water on Relief, Standard and Drought. Baling press finishes Rag mill with 20, 9 and 2. The alternate losing orders are useful controls.

I also checked the two other Salt Overtime difficulties. Relief reaches 15 with 18 water. On Drought, both Press and the Standard purchase order lost to the first Rail jack. Gate sight uses Long sight on 02, focuses the Ratchets on the heavy cab and pays for a Spillway at the warning. It enters Overtime with 9 water, survives wave 14 and loses on 15. The test checks that the loss records 14 and does not overwrite campaign stars.

### Reproduce the Salt win

The campaign order starts with the supplied Ratchet, buys Stovepipe and invests in the left branches of both. Buy Cloudburst on **07** on wave 5, then add Tow hook for the last wave. Use the crane from wave 3. The three Gliders on wave 4 and three vehicles in the finale account for the nine water lost. [Per-wave results and archive controls](Salt.json).

| Standard test | Reserve by wave | Final scrap |
| --- | --- | ---: |
| Campaign · Closed ground | 20 · 20 · 20 · 17 · 17 · 17 · 11 | 37 |
| Archived challenge · 1× and 2× | 20 · 20 · 20 · 16 · 16 · 16 · 16 · 16 · 16 · 18 | 33 |

```sh
godot --headless -s test/frontier/line/modes_runs.gd -- salt 1 good 1
godot --headless -s test/challenges_test.gd -- 2
godot --headless -s test/speed_test.gd -- 2 1
godot --headless -s test/overtime_replay_test.gd -- 2 1
INLAND=1 bash test/check.sh
```
