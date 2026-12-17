# Detached field review · 09–12

The harness uses the field desk directly. It never launches the route screen or unlocks a stop. Only the temporary project receives the survey geometry and siege patch. Keep the production project and export presets untouched.

## Hosted Mac

In Actions choose **Detached field review**, choose a single stop or all four, and dispatch manually. The default probe checks all three photos, the audio and a four-second native recording. It discards the media. Turn off **probe** to keep a five-day review artifact for each stop. Leave **draft_tag** empty for artifact-only capture.

The optional draft attachment works only on a manual run of main with the literal input `v1.9.0-preview`. It refuses all other destinations and will not attach to a published or missing release. This review channel is independent of the production version. Each proof identifies the source commit, project version and staged content fingerprint. The separate job checks the release identity before attaching the preview files. It cannot create or publish a release. Keep that draft private throughout dispatch. Remove study files before publication unless explicitly approved.

| Preview | Field stop | Files per study |
|---|---|---|
| M3-09-siphon | The long siphon | Play.mp4, Frames.zip, Proof.json |
| M3-10-draw | First draw | Play.mp4, Frames.zip, Proof.json |
| M3-11-registry | Wind registry | Play.mp4, Frames.zip, Proof.json |
| M3-12-ferry | Chain ferry | Play.mp4, Frames.zip, Proof.json |

Every filename carries its full preview prefix. For example the first recording is `M3-09-siphon-Play.mp4`. Repeating the optional attachment can replace only the same named detached assets.

## Camera and running order

The real GOOD buyer places and refits crews and collects wrecks on its ordinary six-tick schedule. The run must win without casting spells or purchasing reserve. The camera records the first convoy, the marked midpoint escort and the final machine in three native 1920×1080 photographs. The strongest wave is measured separately, so the film can be a different wave from the three photographs.

To rank pressure, add deepest progress as a percent, three points per unit of reserve lost, 1.5 per vehicle in the peak group and up to 15 for the share of combat time with a crew able to engage. Only waves long enough to keep a full minute of continuous fighting are eligible. A later wave breaks a tie. The camera starts at the busiest 60-second window in that wave, scored by vehicles present and shots, impacts, shunts and crew actions. Every tenth counts. No gaps are removed.

Each proof records the score and eligibility of every wave, the three photo times, film start and duration, engine, revision and staged code fingerprint. A cold seek advances the actual simulation before each take, settling finished post assemblies before recording. The film uses Standard tilt, Play at 165%, Medium graphics, 1× speed, 12 frames per second and the live HUD and game sound. The original `mac.sh` and `film.sh` use the temporary 1080p desktop, Godot movie writer, H.264 and AAC, trim the non-play lead-in and check dimensions, synchronization, sound and frame count. This is an offline movie recording. It does not measure frame rate.

## Local verification

Run from the repository root on an imported checkout. Use a fresh path outside the repository. This version mounts previously imported art read-only. Do not import again in the quick copy. Omit `--local` for a full separate copy and run `godot --headless --import` there before use.

```sh
stage="$(mktemp -d)/field"
python3 tools/film/field.py --local "$stage"
cd "$stage"
godot --headless -s test/season/gate_test.gd
godot --headless -s test/frontier/line/live_film.gd -- siphon "$stage/results" final measure 12
# From a 1920×1080 desktop with FFmpeg installed
bash test/frontier/line/film.sh siphon "$stage/results" final stills
bash test/frontier/line/film.sh siphon "$stage/results" final whole
```
