# Dustline High Gate

A separate Mac study for The long siphon, First draw, Wind registry and Chain ferry. The controls are the shipping eight stops. The new four use the detached visual prototypes and their own siege rules. Changes to their final art, balance or game code need a fresh test.

## On the Mac

1. If you downloaded an Actions artifact, unzip both the artifact and the Mac ZIP inside it. Connect power, use the built-in display at its normal Retina resolution, turn off display mirroring and close other games. Open **Dustline High Gate** from the extracted archive.
2. Click **Run stops 9–12** for the four new stops. Choose **Run all 12** for the eight live controls followed by all four prototypes. Keep the game in front, including between launches. Each view starts in a new process. There are two one-minute readings per stop plus loading, simulation and warm-up.
3. Click **Open report folder**. Read **High Gate.txt**. For independent verification, keep the neighbouring JSON files with the report. The test sends nothing over the network and uses a separate profile directory under `~/Library/Application Support/Dustline High Gate/`.

**BLOCKED** identifies an unsupported host, missing evidence or a failed measurement. **CONTROLS REQUIRED** means the four stops met the measured checks and still need the longer run. **NEEDS REVIEW** means all 24 readings met the checks. A human must still review the device, dips and worst frames. No sample automatically approves the game.

## What is measured

- Standard 35° camera, Play 165%, 1× traffic, full HUD, High, 4096 shadow atlas, 4× MSAA, fixed quality, sound on, VSync off, no engine cap. The rendered world and window must each occupy exactly 3456 × 2168 pixels. A larger panel can leave space above the window for the Mac menu bar. The test rejects a letterboxed world, an undersized panel or a clipped window.
- The shipped Compatibility renderer uses OpenGL on the Mac. Hardware Metal capability is checked independently. This test does not switch graphics APIs. The intended reference is the M4 Max. A physical Apple Silicon Mac with the same native view can report its own result. Its frame rate does not predict an M4 Max result.
- Each reading replays the GOOD purchase order without training and selects the busiest uninterrupted minute by simultaneous traffic in the last third of a winning run. Frame time never influences window selection. The camera follows the chosen traffic centre to set up the view and stays fixed while sampling. The app uses actual frame intervals and counts rendered frames, checks the graphics state and aborts incomplete measurements.
- Each reading needs a mean of at least 60 FPS. Both launches must use the same wave, start and camera. A stall over 33.333 ms recurring within 120 ms of the same point is a blocker. The 1% low equals the reciprocal of the average duration of the slowest 1% of frames, rounding the number of frames up. Review this low and p99 alongside the mean. Worst-frame time includes hitches.
- The controller stops rendering while the sample runs. The parent still owns a window and a graphics context. This can affect memory use. The OS or compositor may impose a display limit even when the engine reports VSync off. Report suspiciously refresh-locked rates. Host checks are conservative evidence, without hardware attestation.

## Integration

The builder reads the original campaign and the checked-in field studies from the same revision. It adds logging to a copy of the timing recorder, moves siege rules and the four new stops into a private script namespace and shares binary art. The original control scripts and live benchmark remain unchanged. Its launch scene and user directory are separate from Dustline. Keep the .gdignore file so the game editor never indexes this test launcher.

### Make a download

After the workflow is available on main, use **Actions → Package detached High Gate → Run workflow**. Leave the draft field empty for an Actions artifact alone. The run summary contains the download link and the SHA-256 of the inner ZIP. Artifacts last 30 days and require a GitHub account with repository access. The inner ZIP is ad hoc signed and has no notarisation. The packaging job checks the app identity, notices, signed universal executable, resource hashes, Retina flag and 12 launch paths in the exported game pack.

To also attach a permanent review copy, enter exactly `v1.9.0-preview` in `draft_tag` on a manual main dispatch. This requires an already existing draft with that exact tag. An authenticated second job rechecks the draft, matches the revision and archive hash, uploads without replacing a previous asset, downloads the attached bytes and verifies their SHA-256. It never creates a tag, creates or publishes a release, or overwrites an attachment. A draft is visible only to authorised collaborators. Its download is not a public link.

For a local build, use the Godot 4.7.2 Standard editor and its matching universal Mac export template. From the repository root, choose a fresh output path outside the checkout.

```sh
GODOT=/path/to/godot python3 -B test/highgate/package.py . /tmp/High-Gate.zip
```

This requires src, art, tools, test and root project files. In particular the test/season/grey pilot orders, the campaign draw, ferry, registry and siphon modules, the recording controllers, test/concepts, the GOOD pilots, tools/highwatch/probe.gd and tools/verify_macos.py are source dependencies. Run `python3 -B test/highgate/verify.py "/path/to/Gate-…"` to recalculate frame statistics, mode checks and repeat stalls from the original JSON. A missing, invalid or blocked run exits with code 2. No Mac frame rate is inferred from a hosted workflow or Linux rendering diagnostic.
