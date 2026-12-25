# Dustline · Union equipment review

## Plates and Standpipe study

[Department plates](Plates.png) · [Standpipe study](Standpipe-study.png) · [All 792 comparisons](Outlines.csv) · [Pairs below 5%](#how-the-22-active-crews-read-at-play-100) · [Checks](Plate-checks.txt)

The stage tab now gives the only tier count. Standpipe remains a study. Its five comparisons all clear 5% at both zooms. The survey of the live roster found **six purchases that do not change the outline at all** at this angle. Two are on Bore gun before the branch choice. The others are Wrecking ball I → II, Checkweigher and Mooring post R1 → R2, and Gun nest R2 → R3. The survey makes no changes to their kit.

### Reading the plate

[Plates.png](Plates.png) pairs each department at Play 100% and 165% against `90dbb9bf`. The last crop in each group isolates the metal plate. Open the sheet at actual size. A Ratchet at III used to have a single upright because I, II and III share one machinery model. That obsolete count is gone.

| Mark | Meaning |
| --- | --- |
| Department colour and central glyph | Job, matching the card stencil |
| Horizontal dashes below the glyph | Permanent Training ranks |
| Tab to the right | Purchased stage I to III, L1 to L3 or R1 to R3. The brass edge marks a finished refit. Always, Hover and Off still govern the tab. |
| One to four ticks above the tab in colour-blind mode | Department |

The shared casting in `src/union_mark.gd` serves the posts, Training portraits and field cards. Wrecking ball’s cab and Quay runner’s cradle also had their own stroke loops. Both retain the original symbols. The separate Bore gun concept renderer keeps its bolt and serial number. The flat card icons already drew the glyph and accessibility marks alone.

The shield test reads the raised paint triangles and checks every row against the card stencil. It covered 198 live fittings, 8,019 projection checks across tilt, zoom and display density, and 66 portraits across Issue and both branches. A control run against the old casting detected the strokes at all 198 fittings. The colour-blind tabs, including their ticks, matched pixel for pixel across the four departments at both zooms.

### Standpipe, study only

[Standpipe-study.png](Standpipe-study.png) compares the previous **study** at `90dbb9bf` with this revision. Both use the same camera, light and scale for the paired shots. Only the lower traverse strip uses a wider frame to keep the longer nozzle in view.

| Step | What to look for at 100% |
| --- | --- |
| I | One tapered nozzle above the low swivel, with the operator at the fixed levers. |
| II | A guarded two-gauge manifold extends the right edge on steel bearers. |
| III | A ribbed charge pump with a spoked drive wheel extends the opposite side. |
| L3 · Return main | Two pinned stays run from the trunnion to a split collar on the long barrel. A second hose connects the accumulator to the pressure line. |
| R3 · Washdown | One wide, flat mouth spreads the wash through a continuous slot. The return passes through the strainer behind it. |

Each cell gives the percentage of the combined outline that changes, **previous study → revised study**. The III rows compare each finished branch with the shared base. They skip the intermediate branch steps, which this study does not model.

| Comparison | Play 100% | Play 165% |
| --- | ---: | ---: |
| I → II | 0.0 → 8.2 | 0.0 → 10.4 |
| II → III | 4.6 → 11.8 | 5.3 → 12.5 |
| III → L3 | 13.1 → 14.8 | 10.9 → 12.3 |
| III → R3 | 3.7 → 8.2 | 4.6 → 7.3 |
| L3 vs R3 | 12.4 → 13.9 | 9.8 → 11.5 |

The column measures **1.50 times** the operator’s boot-to-helmet height (0.878 / 0.5838), excluding the elevated barrel. Both fixed levers drive the swivel through pilot lines. I corrected the accumulator return connection and aligned the flanges with the pump pipes. At 72 bearings and 12 points in the lever stroke on each model, the 8,640 hand checks gave a maximum separation of 0.00000019 model units. The moving head cleared the fixed parts and operator in all 4,320 sampled poses. The triangle check found zero intersections in 272,160 tested pairs. The study has no gameplay registration, water jet or entry in the baked bank.

### How the 22 active crews read at Play 100%

The [full sweep](Outlines.csv) compares all nine steps on each live post, including the current Standpipe. The study is separate. Each pair uses the same parked pose, 35° camera and native Play 100% scale at 1920 × 1080. A pixel counts when alpha reaches 128. The score is the share of the combined mask occupied by just one of the two steps. The camera stays fixed between steps. The crop includes the mounted shield and omits the screen tab and contact shadow. The table sorts by the unrounded score, lowest first.

**92 of 792 pairs fell below 5%.** These include 62 of 176 single purchases (→), 7 of 66 left and right choices at equal depth (vs), and 23 of 550 other pairs (↔). The latter skip steps or compare branches at different depths. This catches similar outlines at rest. It can miss changes in paint, movement and hardware inside the outline. A zero means identical masks at this angle.

No pair fell below 5% on Bottle rack, Cloudburst, Pitch pot, Standpipe or Tow hook.

These are suggestions only. Road comb stays as accepted, so its rows flag checks against the lower side fittings on the separate branch.

| Crew | Steps | Difference | Suggested check or change |
| --- | --- | ---: | --- |
| Bore gun | I ↔ III | 0.00% | Bring the angled shaft rack above the gun shield. |
| Bore gun | I → II | 0.00% | Extend the loading tray on a pair of bearers. |
| Bore gun | II → III | 0.00% | Stand the spare shafts at a steeper angle behind the loader. |
| Checkweigher | R1 → R2 | 0.00% | Hang the chain hoist just beyond the frame on a braced arm. |
| Gun nest | R2 → R3 | 0.00% | Add a low armoured feed locker outside the parapet, clear of the guns. |
| Mooring post | R1 → R2 | 0.00% | Set the cable drum outboard in a two-leg cradle. |
| Wrecking ball | I → II | 0.00% | Extend the auxiliary winch cross-shaft beyond the counterweight. |
| Stand scale | R1 → R2 | 0.02% | Move the drain wheel to the outer end of a supported outlet. |
| Stand scale | L1 → L2 | 0.04% | Route the twin vents up either side of the dip pipe. |
| Checkweigher | L1 → L2 | 0.07% | Spread the brake pistons onto the beam ends. |
| Long sight | R1 → R2 | 0.16% | Splay the shield cheeks beyond the rear corners, clear of the rifle. |
| Quay runner | R1 → R2 | 0.30% | Show the hoist hook on a longer outboard jib. |
| Quay runner | L1 → L2 | 0.33% | Extend the spray hood out over the return drum. |
| Road comb | L1 vs R1 | 0.35% | Compare the reel and gate chain after the lower fittings merge. |
| Checkweigher | R1 ↔ R3 | 0.37% | Hang the final catch basket below the jib on the open side. |
| Checkweigher | R2 → R3 | 0.37% | Give the return chain a second, lower catch basket. |
| Wrecking ball | I ↔ III | 0.45% | Raise the reservoir neck just above the rear weight. |
| Wrecking ball | II → III | 0.45% | Mount the oil reserve vertically against the rear frame. |
| Blade crew | R1 → R2 | 0.49% | Raise the chain oiler above the bar heel on its bracket. |
| Rag picker | II → III | 0.58% | Lift the upper cloth roll above the dye reel. |
| Bore gun | R1 → R2 | 0.68% | Project the bearing clamps outside the two rails. |
| Night watch | R1 → R2 | 0.73% | Hinge the shutter screen out from the shack on side stays. |
| Rag picker | L1 → L2 | 0.77% | Expose the press crosshead above the roller frame. |
| Bore gun | L1 → L2 | 0.94% | Raise the sleeve above the long recoil rail. |
| Rag picker | R2 → R3 | 0.99% | Build a square bale cradle under the chute lip. |
| Long sight | III → R1 | 1.02% | Widen the elbow rests low on the moving cradle. |
| Long sight | L1 vs R1 | 1.09% | Keep a peaked hide on the left and a wide, low rest on the right. |
| Long sight | L1 ↔ R2 | 1.14% | Angle the low shields out past the corner skirts. |
| Long sight | III ↔ R2 | 1.17% | Show the shield wings outside the low rest. |
| Gun nest | L2 → L3 | 1.21% | Broaden the firing step for the fifth gunner and brace the ends. |
| Road comb | R2 → R3 | 1.43% | Keep the low stop roller. Check the merged axle clamp under load. |
| Blade crew | L2 → L3 | 1.54% | Bring the spray hood farther back over the moving arm. |
| Road comb | L2 → L3 | 1.59% | Keep the five teeth dominant. Check both verge rollers on the road. |
| Road comb | III → L1 | 1.63% | Keep the accepted teeth. Recheck the return reel low on the merged frame. |
| Rag picker | R1 → R2 | 1.92% | Extend the covered cloth chute past the tally beam. |
| Road comb | III → R1 | 1.98% | Keep the accepted strip. Check the gate chain against the lowered tray. |
| Mooring post | L1 → L2 | 2.07% | Turn the cross bollard broadside above the rope rack. |
| Long sight | III → L1 | 2.09% | Lift the rear of the moving hide with the high stool. |
| Checkweigher | L2 → L3 | 2.10% | Add a projecting counterweight to the outer brake shoe. |
| Stovepipe | L1 → L2 | 2.17% | Swing the short crane jib out above the shell crib. |
| Wrecking ball | L1 → L2 | 2.17% | Raise the external brake rams clear of the lattice. |
| Stovepipe | L2 → L3 | 2.17% | Fit a double shell sling to the outer end of the crane. |
| Stovepipe | III → L1 | 2.18% | Set the second pit lower and farther out on the magazine side. |
| Checkweigher | L1 ↔ L3 | 2.18% | Give the twin piston head a clearly stepped counterweight. |
| Bore gun | R2 → R3 | 2.27% | Raise both sight tubes on a taller crossbar. |
| Blade crew | L1 → L2 | 2.27% | Arch the twin guards separately over the two discs. |
| Checkweigher | II → III | 2.38% | Lift the scale dial clear of the beam on a short gusseted stem. |
| Quay runner | L2 → L3 | 2.41% | Set the two end brakes farther outside the shore frames. |
| Quay runner | L1 ↔ L3 | 2.73% | Show the deeper brake housings above the spray hood. |
| Road comb | L2 vs R2 | 2.77% | Compare the roller pair against the lowered clamp on the merged frame. |
| Night watch | L1 → L2 | 2.84% | Extend a short visor above the arc lamp lens. |
| Rag picker | R1 ↔ R3 | 2.90% | Give the bale cradle a low outboard foot. |
| Bore gun | R1 ↔ R3 | 2.93% | Raise the linked sights above the bearing clamps. |
| Road comb | L3 vs R3 | 2.96% | Keep the accepted builds. Verify the roller and axle stop in motion. |
| Long sight | L1 → L2 | 2.96% | Raise the wind vane above the back edge of the moving net. |
| Wrecking ball | L2 → L3 | 3.01% | Separate the two raised cutting rims along the ball. |
| Ratchet | L1 vs R1 | 3.10% | Set the drum upright and widen the side deck on diagonal braces. |
| Condenser | L1 → L2 | 3.19% | Bend the two vent outlets apart above the barrel. |
| Ratchet | I → II | 3.50% | Move the belt reel to a supported axle outside the feed box. |
| Wrecking ball | III → L1 | 3.53% | Give the toothed drum a wider, stepped rim. |
| Line gang | R1 → R2 | 3.63% | Spread the twin grabs on a stiff transverse beam. |
| Stand scale | L2 → L3 | 3.70% | Give the twin yoke two projecting weigh hooks. |
| Stand scale | L1 ↔ L3 | 3.74% | Broaden the fork at the head of the twin yoke. |
| Condenser | L2 → L3 | 3.74% | Loop a large return elbow over the backwash tank. |
| Road comb | L2 ↔ R3 | 3.76% | Recheck the low verge rollers against the accepted axle stop. |
| Blade crew | L1 ↔ L3 | 3.78% | Let the second hood step up above the twin discs. |
| Long sight | R2 → R3 | 3.82% | Extend the cradle behind the elbows with a forked recoil skid. |
| Long sight | R1 ↔ R3 | 3.82% | Widen the twin rails behind the low rest. |
| Blade crew | R2 → R3 | 3.88% | Show the return roller below the bar with a deeper fork. |
| Line gang | III → R1 | 3.88% | Expose both sheaves at the outer end of a wider fork. |
| Wrecking ball | I ↔ L1 | 3.96% | Enlarge the profile of the tooth drum’s upper collar. |
| Wrecking ball | II ↔ L1 | 3.96% | Emphasise the projecting teeth at the sides of the drum. |
| Condenser | II → III | 4.01% | Lift the header tank above the fan rim on saddles. |
| Long sight | L2 ↔ R1 | 4.02% | Give the vane a side brace above the high hide. |
| Long sight | L2 vs R2 | 4.06% | Put the vane above the hide and the shields out to each side. |
| Long sight | I → II | 4.12% | Stand the spotting glass on a folding bracket beyond the apron. |
| Long sight | L1 ↔ R3 | 4.20% | Keep the high arch and open the low recoil skid into a V. |
| Long sight | III ↔ R3 | 4.20% | Flare the rear of the final two-piece recoil skid. |
| Stovepipe | III → R1 | 4.26% | Raise the listening head clear of the blast baffle. |
| Night watch | II → III | 4.27% | Place the ladder lamp at the outer corner of the landing. |
| Stovepipe | III ↔ L2 | 4.29% | Show the loading boom over the outer edge of the second pit. |
| Stovepipe | L1 ↔ L3 | 4.29% | Make the double sling hang outside the second pit. |
| Gritter | R2 → R3 | 4.30% | Set a short hooded flue above the hot sand firebox. |
| Road comb | L3 ↔ R2 | 4.31% | Compare both verge returns with the new lowered clamp. |
| Long sight | II → III | 4.33% | Flare the two rear canvas skirts on short stays. |
| Blade crew | R1 ↔ R3 | 4.35% | Make the return roller guard break the straight guide-bar edge. |
| Line gang | L1 → L2 | 4.51% | Move the brake arm out along the rail end. |
| Stovepipe | L1 vs R1 | 4.65% | Widen the second pit and raise the listening head on the other branch. |
| Line gang | R2 → R3 | 4.66% | Show an open return cradle below the grab rail. |
| Condenser | R2 → R3 | 4.68% | Project the drip tray beyond the radiator on two short rails. |
| Wrecking ball | R1 → R2 | 4.97% | Spread the stays apart on a shallow transverse yoke. |
| Long sight | III ↔ L2 | 4.98% | Set the vane on a taller folding spar above the net. |

### Checks on this candidate

[Plate-checks.txt](Plate-checks.txt) records the shield, portrait, survey and Standpipe checks and the default `test/check.sh` run. The test copy used the tracked project at `90dbb9bf` with the candidate changes applied. Paused local experiments were excluded. Independent Godot suites ran in parallel with separate save directories. The optional Inland report below is from the original review.

### Reproducing this comparison

Use Godot 4.7.2 with a display, Python with Pillow and the project fonts. Keep the absolute output directory between checkouts. The previous study uses the tools at `90dbb9bf` plus a copy of the new `plates203.gd` renderer. The current study and the live sweep use this revision.

```sh
out=$(mktemp -d)
# At 90dbb9bf
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/plates203.gd -- "$out/plates-before"
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/before" study standpipe
# On this revision
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/plates203.gd -- "$out/plates-after"
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/after" study standpipe
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/live" all
python3 -B tools/crews/plates203.py "$out/plates-before" "$out/plates-after" "$out/Plates.png"
python3 -B tools/crews/sheets203.py "$out/before" "$out/after" "$out" standpipe
python3 -B tools/crews/outlines203.py "$out/live" "$out/Outlines.csv"
godot --headless -s tools/crews/standpipe_sweep203.gd -- "$out/poses"
c++ -std=c++17 -O3 test/survey/crossings.cpp -o "$out/crossings"
"$out/crossings" "$out/poses"
```

## Accepted Road comb at `90dbb9bf`

[Road comb before and after](Road-comb.png) · [Deadwater Pass at 100%](Road-comb-Play100.png)

The accepted sheet compares `68ec38ad` with `90dbb9bf`. Like the five original sheets below, these historical images still show the former stroke count. No Road comb fittings changed in the plate update.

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

### Previous checks at `90dbb9bf`

The bank comparison found the other 45 assemblies unchanged across 194 joint meshes, including portrait bounds and transforms. The issued-stock suite checks all five tooth tips, both stowed links, the cable ferrule and the absence of the old high attachments. The campaign clearance checks cover 28,410 poses of 198 configurations. Replaying the daylight frame on an isolated copy of the committed sources produced a byte-identical PNG.

[Follow-up verification log](Follow-up.txt) includes the sweep, bank comparison and standard `test/check.sh` output. A Git repack filled temporary storage partway through testing. After clearing the incomplete pack, I kept the 13 clean suite results completed before the storage problem, reran the other 185 suites and ran the full shell harness over their output and exit codes. Each Godot suite ran in its own user directory. The paused local drafts were excluded. The original optional Inland results are recorded separately below.

To reproduce the accepted comparison, use the tools from `90dbb9bf` and the same absolute output directory for both runs.

```sh
# At 68ec38ad with the comparison tools from 90dbb9bf
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/before" - comb
# At 90dbb9bf
godot --windowed --resolution 320x180 --audio-driver Dummy -s tools/crews/compare203.gd -- "$out/after" - comb
python3 tools/crews/sheets203.py "$out/before" "$out/after" "$out" comb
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
