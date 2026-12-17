# Dustline 1.4.9 · Regional Line

[Download the universal Mac app](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.4.9/Dustline-1.4.9-macOS.zip) · [Opening the app](../../../README.md) · [1.4.8 comparisons](../1.4.8/)

## Full window at 3456 × 2168

These are the original PNGs from the game on a Linux display set to Matt’s window dimensions. The high preset and default interface scale were used. Click a filename and open the original at 100% to inspect the type and edges.

| Screen | What to check |
|---|---|
| [Title](Title.png) | The yard extends above and below the old frame. The badge reads Regional Line. |
| [Pause](Pause.png) | The header names the active stop. Leave has no letter shortcut. |
| [Confirm leave](Leave.png) | Leaving discards the attempt and wave backup. Esc returns to the same paused attempt. |
| [Victory](Victory.png) | Next stop names Limekiln Cut. Campaign is beside it. Restart sits below the divider. The last stop offers Campaign without wrapping back to the first. |
| [Refit](Refit.png) | The selected post, stats and Target lead. The two refits follow. Sell sits beyond the choices. The controls keep the crew dock’s lower inset. |
| [Route](Route.png) | Instructions, lock notices and the previous result use the left side of the footer, clear of the route drawing and Back. |
| [Defeat](Defeat.png) | The last Runner took the remaining water. This shift earned a best crew. If no crew scored, Next try replaces the empty ring with advice. |

The map keeps its horizontal field of view. At this size, 112 new pixels of scenery at each edge replace the old top and bottom bars. The gameplay HUD follows the window and pointer input uses the same transform. A 1920 × 1080 window keeps its previous framing. Wider-than-16∶9 windows still keep side margins.

## Checks

- **216 layouts** passed 81,961 checks. The suite covers 18 screens at 1280 × 720, 1920 × 1080, 1920 × 1200 and 3456 × 2168, each at 80%, 100% and 150% UI scale.
- **37 targeted test suites** passed, including live window resizing, pointer projection at Fit and Play, crew selection and Pause in the former bars, focus order, cancelling Leave, zero-score advice, campaign handoffs and the final stop. B leaves both pause and results alone.
- The capture runner played Deadwater Pass twice on Standard. The four-post reference lost on wave 9. The reinvestment reference won with 16 water and unlocked Limekiln Cut. Combat, economy and saves are unchanged. The [48 difficulty lines](../1.4.8/Difficulty.md) are from 1.4.8.
- For a repeat capture with imported art, Godot 4.7.2 and Xvfb, run `DUSTLINE_SCREENSHOT_DIR=/tmp/dustline bash test/menu_capture.sh after 3456 1.4.9`.
- The new window renders about 11.5% more world pixels than the old 3456 × 1944 view. Mac launch and frame times need a fresh run on hardware.

## Mac archive

Godot 4.7.2 exported a universal app. Both architecture signatures, Retina support, game pack and licenses passed verification. The exported pack ran for 90 frames headlessly on Linux. The Mac app is ad hoc signed and has no Apple notarization.

SHA-256 of `Dustline-1.4.9-macOS.zip`

`336e838b5a08cbaab904058f243e772ed1005afce87d81f05d48c093d3e50893`
