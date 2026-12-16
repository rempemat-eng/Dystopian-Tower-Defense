# Main 06 · campaign roster

[19 crews at issue and at both final refits](Crews.png) · [First 16 vehicles and machines](West.png) · [Remaining 14 vehicles and machines](East.png)

Open the PNGs at original size. The middle vehicle column uses the pixel density of Play at 165% on a 1920 × 1080 screen. Close views fit each machine individually. The crews share a 35° camera, exposure and heading. Q and E are the two refit paths bought with scrap during a shift, independent of training.

These are parked poses of the dispatch models. A road unit uses its first-issue body with no hit flash. The Chain tractor and Last Draw show both loads. No road, movement or effects are composited into the plates. For a running convoy use the [grid captures](../logic/).

Rebuild with Godot 4.7.2 in a windowed session. The exporter fails if the model is empty, clipped or a caption overruns its column.

```
godot -s test/frontier/line/roster_proof.gd -- "$PWD/review/roster"
```
