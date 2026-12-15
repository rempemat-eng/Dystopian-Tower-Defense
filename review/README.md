# Dustline · Main 06 field review

**[Deadwater Pass grid findings and twelve comparisons](grid/pass/Findings.md)** · [Northwest](grid/pass/NW-Clear.png) · [Southeast](grid/pass/SE-Clear.png) · [Inspection archive](logic/)

Wave 9, Dust ceiling, 63.4 seconds. The newer views use the same 35° tilt, 165% Play camera, 26 vehicles, 12 water and 76 scrap. The simulation hashes match. All forty inspection images remain in place for the rest of the grid review.

![Original and corrected lane south of the junction](grid/pass/NW-F13-H15.png)

The shape on the stripe came from a stain touching a repair. The striped arm on the right was one of five redundant barriers. At the east edge of the junction the apparent post was a shot caught in flight. The grid sheet also covers the Glider, the rock faces and the buried pressure main.

## What to look for

| Review | In the game | Limitation |
|---|---|---|
| [Seven desert builds](convoy/) · [Last Draw turning](convoy/Drawbars.md) | The live waves keep the existing fleet. The review tries a broader, lower Breaker and a modest increase in size at Play. | All 98,496 single-vehicle poses cleared fixed obstacles. [Close queues](convoy/Clearance.md) still need more room on inside curves. The proposed boss road has yet to be built. |
| [Road edges](roads/) · [Low Tide Works](works/) | Blunt patch edges replace the slivers. Repaired folds at the Cut and provided more contrast under the flyover. No route moved. | The deck can still hide a vehicle directly underneath it. |
| [Ten crew sheets](union/) · [Pitch pot](union/Crew02.png) | The right-hand column shows each build on a real site at Play. More occlusion under the deck, warmer timber and different reflections on steel and enamel. | Quiet site views use a scripted budget and facing. Engine shadows are harder than the reference. Small lettering still disappears at Play. |
| [Depot and fuel berth](receiving/) · [Regional plan](../EXPANSION.md) | The first four stops keep water. Clear the Works to defend diesel on the same route, with separate records. Preview costs, the moving float and the receipt use the selected stock. | The return tests the shared rule. Difficulty and traffic are the same. New regional vehicles await approval. |
| [Braking, assembly and cooldown](crew-motion/) · [Yards](yard/) | Wheels stay planted. The body reacts to actual travel through a queue. Refits, moving parts, receipts and impacts respond to events. | The brake comparison is a controlled drill. The four yard pairs show the live first wave. |
| [Placement](placement/) | Strong chalk means useful coverage. Faint strokes warn about poor reach or flooding. A crossed site gives the refusal reason. | The flyover can hide part of an installed shed. Its selection marks remain visible. |
| [Camera settling](yard/#when-the-camera-stops) | Corrected dark paint and depth when Low and Medium reuse the stationary ground. | A few edge samples still differ between moving and stationary terrain. |

## Verification

All **93 standard suites** in [check.sh](../test/check.sh) passed across the run and targeted reruns, with **41,815 checks** in their final results. Two earlier assertions failed. One expected the quarry's retired Relief factor. It now verifies the current schedule for all forty waves. Another counted the permanent depot sign as a receipt that failed to expire. It now tests the sign and transient receipts separately. Neither correction changed play.

The hostile-input suite passed 155 checks. The Pass and Cut balance runs and four transfer runs passed. The [Works comparison](receiving/#persistence-and-balance) used the same order for both duties on all three modes. The optional full campaign matrix, 2× comparison, extended Overtime and Crew van replay batches were outside this run.

**Graphics.** Godot 4.7.2 Compatibility on Linux, Mesa llvmpipe. The [brightness and depth cards](../test/stage_bytes_test.gd) passed at 2× and 4× MSAA. The [world check](../test/world_cache_test.gd) compares the first cached terrain frame to a live one at the same pose, sampling every sixth pixel along both axes. Counts below are samples with a channel difference above 10% of full scale. The test turns off sun shadows to exercise the cache at every size. High with shadows enabled draws the ground live.

| Stop | Low · 1280 × 720 | Medium · 1920 × 1080 | High · 2560 × 1440 |
|---|---:|---:|---:|
| Deadwater Pass | 0 / 25,560 | 1 / 57,600 | 1 / 102,480 |
| Limekiln Cut | 15 / 25,560 | 23 / 57,600 | 23 / 102,480 |
| Salt Exchange | 22 / 25,560 | 13 / 57,600 | 6 / 102,480 |
| Low Tide Works | 17 / 25,560 | 40 / 57,600 | 39 / 102,480 |

All 98 checks passed. The biggest share of changed samples was 0.086% at Salt on Low. These measurements compare still images. They do not measure frame time.

**Mac test build.** Version 1.4.0, game source [3f9c593](https://github.com/rempemat-eng/Dystopian-Tower-Defense/commit/3f9c593). Verified both signed architecture slices, Retina configuration, licenses, archive integrity and a 90-frame headless launch of the exported pack. The pack contains no review tools or desert prototypes. The app is ad hoc signed. It has no Apple notarization. Mac launch, input and Medium frame pacing remain unverified. [Hardware checklist](../README.md#five-minute-mac-check).

`Dustline-1.4-shift-macOS.zip` · SHA-256 `5d16ec98480a07131393096f1086e243c2eea1ccbd6dc92fddf3afbe272bae15`
