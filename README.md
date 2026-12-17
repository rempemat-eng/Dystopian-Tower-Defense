# Dustline · Regional Line

## Play the 2.0.0 Mac build

1. [Download Dustline for Mac](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v2.0.0/Dustline-2.0.0-macOS.zip). Double-click the ZIP in Finder and drag **Dustline.app** to Applications.
2. Right-click **Dustline** and choose **Open**. This playtest build has an ad hoc signature and no Apple notarisation. If macOS cannot verify it, click **Done**. Only if you trust this download, go to **System Settings → Privacy & Security → Open Anyway**, then confirm. Leave your normal security settings on.
3. Choose **Campaign → Deadwater Pass** to play. For the Mac test, open **Settings → Advanced** on the title screen. Run **60 FPS** and **Uncapped** separately, allowing six minutes plus loading for each. **Show file** reveals each report. [What to send back](review/pass/2.0.0/Benchmark.md)

Defend sixteen depots from the Haul Board. Each raider that gets through takes water, diesel, heating oil or medicine. Keep one unit through the last wave to win. At the Pass, build beside the crossing so your gun can catch traffic twice. Take scrap from a wreck before a Picker arrives, or leave it in the lane to slow the next convoy.

[2.0 review and playthrough](review/pass/2.0.0/) · [Films with game sound](review/pass/2.0.0/Motion.md) · [Settings and keys](review/pass/2.0.0/Access.md) · [Earlier builds](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases)

## Choose a shift

Use arrows or click a stop on the route. Page Up and Page Down change pages. Enter starts the selected mode. **R** selects the crew and **T** opens Training.

| On the route | When it opens | Goal |
|---|---|---|
| P · Campaign | One stop at a time | Finish for a star. Keep 12 reserve for two or 18 for three. |
| C · Challenge | Clear the stop | Adapt to a local rule and win the fourth star. |
| I · Infinite | Clear the stop | Set a best wave. Extra waves 5, 10 and 15 each bank a stamp once. Choose **Keep going** at Victory to carry your defence forward. |
| U · Ultra Challenge | Clear Tap street | Take one roster through three four-wave encounters. A closed yard, locked targeting and an extra escort change each defence. Save between encounters and earn a seal out of 60. |

A star earns two stamps. Training buys three permanent ranks and one of two specialities. Refunds return the full cost. In a shift, spend scrap to build, reach II and III, then commit the post to the left or right refit. The plate shows progress to L3 or R3. The branch lasts until you sell the post or leave the stop. A gold edge marks a completed post.

## In play

| Action | Default controls |
|---|---|
| Pick a crew and place it | 1–6, then click open ground. Esc cancels. |
| Start, change speed, pause, quick help | Space, F, P, H |
| Upgrade, choose left or right, change target | U, Q or E, T |
| Sell the selected post | Delete |
| Spillway, Blasting charge, Roadblock | B, A, Z, then aim on the road |
| Local equipment, Standpipe surge | C, S |
| Pan, zoom, tilt | Drag or arrow keys, wheel or pinch, K |
| Place, aim or collect without a mouse | Shift + arrows to move the sight, Shift + Enter to act |
| Mute, hide bars, macOS full screen | M, F8, Control + Command + F |

Spells are optional. The Spillway floods the road, Blasting charge breaks up a packed queue, and Roadblock holds a lane. They unlock at stops 1, 3 and 5. They use scrap and cool down independently.

Open **Settings → Key bindings** to change 23 play controls. Fixed menu and camera shortcuts stay available. Turn on colour-blind cues for a second way to identify a department by the number of bars on its plate. Increase text and interface sizes separately. Screen shake starts off. For more reading time, set story subtitles to **Hold**.

## Saves and compatibility

The game runs offline. On macOS, back up `~/Library/Application Support/Godot/app_userdata/Dustline/` before testing a new build. Keep the whole folder. The first save on this route writes `main-06-v9.cfg`. Older route books remain in place. A prior Tap street victory unlocks Ultra. Older versions cannot see the new progress. Settings use the shared profile. [Migration checks and limits](review/pass/2.0.0/Saves.md)

The release contains English text. The hosted render tests compare workloads on virtual Macs. A physical M4 Max test is still due. See the [High results](review/pass/2.0.0/High.md) for any frame spikes and the [previous guide](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.10.0/README.md) for the original four-stop controls and developer scenes.

## Run from source

Use Godot 4.7.2 and the Compatibility renderer. Import this directory as a project. For the campaign checks, run `godot --headless --import` then `bash test/check.sh`. The [campaign journey](review/pass/2.0.0/Journey.md) and [Ultra ledger](review/pass/2.0.0/Ultra.md) describe longer reference runs. Rebuild the English translation template with `python3 tools/ledger_catalog.py`.

A game by rempemat-eng.
