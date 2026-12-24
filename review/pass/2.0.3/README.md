# Dustline · Union equipment review

**Salt Exchange Standard is winnable.** The live seven-wave Closed ground contract finished with **11 water, 37 scrap and no spells**. The old replay used a different, ten-wave book. Its revised orders won with 18 water. No changes to the campaign, prices or waves were needed.

## Model sheets

Open a PNG at actual size to judge Play. Left is `1b492540`, right is this pass. The two small views use the 100% and 165% Play projections for 1920 × 1080 at Standard tilt. The close view uses the same orientation. These are isolated Godot renders of the occupied posts, without terrain, contact shadows or screen overlays. The operator stays in place on staffed posts. No resampling or sharpening.

| Sheet | What to look for |
| --- | --- |
| [Road comb](Road-comb.png) | Five sharp zinc tips rise above dark hinged links. A small take-up drum, bolted motor and trip pawl sit low. Timber sleepers support the feed rail. The return cable still leaves the brass ferrule facing the road. Compare Issue and both end refits. |
| [Blade crew](Blade-crew.png) | The bare Issue boom gains two upright spare discs at II and a separate high coolant tank at III. Both ride the turning bed. |
| [Stand scale](Stand-scale.png) | The measuring can stands on its own side stool at II. A tall pipe hooks over it at III. |
| [Line gang](Line-gang.png) | A raised cutting jaw on the right at II, a broad reduction wheel on the left at III. |
| [Mooring post](Mooring-post.png) | An upright coil in two supports at II, paired bollards above it at III. |
| [Condenser](Condenser.png) | The E branch keeps its return hood at R1. A braced radiator rises on the opposite side at R2. |
| [Standpipe proposal](Standpipe-study.png) | **Study only.** A long tapered monitor on a bolted thrust block replaces the competing wheels and rear hoop. The hand can see the gauge, the tiller returns to the control position and a single shut-off wheel sits on the inlet. |

I would put the Standpipe proposal through a moving traverse and grip check before adopting it. The worn orange nozzle gives it one clear working end at 100%. The pressure dial is small enough to read mainly in close-up. The proposal has no gameplay registration, animation, or entry in the baked bank.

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

### Construction and checks

The crew library uses `tools/crews/stamp.py` and `tools/crews/pack.gd`. I rebuilt only the five Road comb assemblies, including their lower-detail meshes. The other 45 assemblies retained the same 194 joint meshes, joint transforms and portrait bounds. This includes the shipped Standpipe. The separate `tools/bake_shed.py` builds yard scenery in `art/main_06.res`, so that bank stayed intact.

Paid tier fittings are mounted at runtime by `src/field_kit.gd` and `src/field_works.gd`. Line gang keeps the road fittings already in use. The new pieces share the same post lifecycle and use their own mesh keys. The protected Road gang file is unchanged.

- The model suite passed 1,762 checks. The issued-part suite passed 144, including new checks for the five tooth peaks and the cable ferrule at both detail levels.
- The all-stage check exercised 198 configurations over 28,410 poses. It reported zero intersections in 614,198 fitting pairs and 3,836,194 operator pairs. This samples the motions and does not prove clearance at every intermediate instant.
- The sheets use `tools/crews/compare203.gd` with Godot 4.7.2 and High meshes. Render the old tree with just the comparison tools copied over. Render the new tree twice, using `study standpipe` only for the proposal. Run `python3 tools/crews/sheets203.py BEFORE AFTER OUTPUT` to set the sheets and print the outline measurements.

## Verification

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
