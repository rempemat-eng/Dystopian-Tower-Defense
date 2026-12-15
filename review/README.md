# Dustline · Main 06 field review

[Eight-stop source trial](inland/) · [Regional shifts and balance](inland/variety.md) · [Dispatch and depot sounds](inland/feel/)

## Current development build

[Latest inspection](inspection/) · [Live vehicle readout](inspection/Bowser.png) · [Crews at Play zoom](inspection/crews/) · [Flying and towing](inspection/fleet/) · [Roads and footings](inspection/roads/) · [Yard surveys](inspection/works/)

[West yard findings and replays](grid/) · [Four independent shifts](frontier/) · [Dry Dock 12 grid](logic/dock/) · [The thaw line grid](logic/thaw/) · [Interrupt the workshop](frontier/dock/Workshop.png) · [Watch the boiler](frontier/thaw/Boiler.png)

[Dispatch report](feel/) · [Wave nine and ten](frontier/balance/) · [Ropewalk grid](logic/canal/) · [Rag mill grid](logic/mill/) · [Back shift](frontier/return/) · [Regional vehicles](frontier/regions/)

[Campaign fleet and map review](roll/) · [13 machines and two wreck states](roll/fleet/Issued.png) · [Inspect the pilot](roll/fleet/Pilot.md) · [Shift reports](roll/maps/) · [Drought substitutions](roll/play/Swaps.csv) · [Salt grid](grid/salt/)

The nine campaign jobs and four local final machines use the new vehicle stock. Breaker, Road boss and Last draw stay in the optional Dry Road trial. The four roads and original independent review frames are preserved. The Pass and Works now have revised late dispatches.

## Prior grid and trial notes

[Pass, second grid](grid/pass/Second.md) · [Cut, third grid](grid/cut/) · [Original cell references](logic/) · [Longer Breaker](convoy/stance/) · [Winch in motion](reel/)

![Original at left and corrected LK 02 lettering at right](grid/cut/NW-A3-C7.png)

The earlier geometry corrections left all four dispatch books intact. Older Pass checkpoints move any crew under the extended landing mat to a legal position on the depot road. Every other crew stays put. The inspection archive keeps the references used for the grid review. The comparison pages show the changes at the original tick.

**Try the fleet.** Enable **Dry Road Trial** in Settings, return to the title and select **The Dry Road**. Press **H** or **L** for vehicle counters. The ten-wave trial ends when you leave it. The signed-out crew order, Continue and campaign records remain yours. [Running game](dry/) · [18 orders](dry/Balance.md) · [Three regional plates](frontier/regions/)

![Both tanks entering the Pass](dry/LastDraw.png)

**Where it still needs work.** Three active Standard orders kept 11–12 water. The fourth lost on wave nine, yet survived Drought with earlier access to a sixth post. The sample includes several orders sharing the same five crews. It cannot establish roster parity. At Play the Picker's terminal hook is small, and the Auger's tread links stay still while its rollers turn. The three regional fits have no clearance sign-off for live dispatches.

[**Ropewalk and Rag mill**](frontier/) now each offer ten waves on three difficulties plus the four-wave Back shift. They remain separate from the campaign pending Mac testing and grid review.

### Verification · fleet build

All **98 scripts** in the standard set passed across the run and targeted reruns, with **42,308 checks** in the [ledger](dry/Suites.md). One settings fixture still listed only the old preferences. It now exercises both a saved trial choice and missing or damaged switches. The 70 canal checks, 81 mill checks, 18 fleet runs and 356 checks repeated against the exported game pack are separate. The optional campaign-wide matrices, extended Overtime and all hardware performance gates remain open.

**Mac development build** · [game source b7ec559](https://github.com/rempemat-eng/Dystopian-Tower-Defense/commit/b7ec559) · `Dustline-1.4-trial-macOS.zip`

Verified the archive, ad hoc signatures on Intel and Apple Silicon executables, Retina metadata, resource seal and licenses. The exported game pack completed 90 frames and passed the trial control, simulation and mesh checks on Linux. The pack includes the seven vehicles and excludes the source-only pilots. I have no Mac measurement. The archive lacks Apple notarization.

SHA-256 `e8329f8c315aa2f442d68801c8b6f2b23090fe61e17d094019df31b78e554ac8`

## Previous field review

**[Deadwater Pass grid findings and twelve comparisons](grid/pass/Findings.md)** · [Northwest](grid/pass/NW-Clear.png) · [Southeast](grid/pass/SE-Clear.png) · [Inspection archive](logic/)

Wave 9, Dust ceiling, 63.4 seconds. The newer views use the same 35° tilt, 165% Play camera, 26 vehicles, 12 water and 76 scrap. The simulation hashes match. The original Pass references stay in place. The other three folders were refreshed at the same clock for the next inspection.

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

### Previous verification · 3f9c593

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
