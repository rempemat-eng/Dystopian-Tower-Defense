# Mac release record

Duplicate this record per tested artifact. Keep the original test ZIP, final signed ZIP and store build as separate entries. Leave untested rows open. Private QA and shipping approval are separate decisions.

| Record | Enter here |
|---|---|
| Version, build, source commit | |
| Channel, artifact name, SHA-256 | |
| Team ID, signing identity type, notarization ID or store build ID | |
| Mac model, chip, OS, refresh rate, resolution | |
| Date and tester | |
| Remaining issues and owner | |
| Approved for release by | |

## Install, update and saves

- [ ] Use a fresh standard user account. For the direct release, download through a browser, unzip in Finder and drag Dustline to Applications. Verify the hash before opening. A routine first-open confirmation is fine. An unidentified publisher warning, damaged-app warning or security override is a failure. Leave Gatekeeper and quarantine intact.
- [ ] Launch the same signed download offline in a second fresh account. Confirm the opening menu, campaign and sound appear with no unavailable-resource errors. Repeat on Intel before claiming tested Intel compatibility.
- [ ] Quit the old game before backing up `~/Library/Application Support/Godot/app_userdata/Dustline/`. Test with a **copy** of an older save in a disposable user account. Check cleared stops, stars, stamps, training, unspent points, settings and records after updating and relaunching twice. Preserve the originals. For the store build test the separate sandbox container and the approved save transfer procedure.
- [ ] Check Continue, locked stops, retry wave, pause and confirmed leave. Play the opening, an upper-line stop and Tap street through the ending. Check Challenge, Infinite rewards and the final Ultra unlock. Verify replaying a cleared mode cannot duplicate its one-time rewards.
- [ ] Check the whole window at Retina and external display sizes. Use Control–Command–F, resize, move between displays, sleep, wake and return from another app. Verify trackpad zoom, pan, all tilt presets, keyboard navigation, refits, refund, crew tags, HUD visibility, accessibility and volume changes.

## Performance and package

- [ ] Run [both Settings benchmarks](../pass/2.0.0/Benchmark.md) under comparable conditions. Keep the two reports with the release record. Each needs 16 stops × three presets. Confirm the uncapped report actually shows FPS cap and VSync off. On High investigate any average below 60 FPS, severe 1% lows or a spike over three times the median. Repeat a suspect stop in live play before claiming it is fixed.
- [ ] Cancel a run and verify progress, settings and the two completed reports are unchanged. On the store build verify Show File and Copy Report work in the sandbox.
- [ ] Verify the exact channel artifact, credits, notice files, version, support link, store screenshots and final checksum. Record outstanding bugs and approval here. To roll back, point new downloads to a known-good signed version. Protect user saves with a backup before any downgrade.
