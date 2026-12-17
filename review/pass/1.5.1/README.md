# Dustline 1.5.1 · Reading the road

[Mac build](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.5.1/Dustline-1.5.1-macOS.zip) · [The three orders](Spells.mp4) · [Auger dive](Auger.mp4)

Each take runs at 1920 × 1080, 15 fps on Medium, Standard tilt and 200% zoom with game sound. The three ten-second spell takes replay the same west approach at Ropewalk on wave eight so you can follow the tyres and see which traffic each purchase reaches. Each run buys one action through the normal keyboard and road controls.

| Time | What to watch |
|---|---|
| 0–10 s | The Spillway discharges from the verge. Water darkens the asphalt and catches the sky. Follow the wakes at the wheels and the wet tracks left as the sheet drains. The aiming ring closes on purchase. |
| 10–20 s | A quarry charge arcs from the roadside. Its burning fuse and the shrinking amber marks on the road count down to the flash. Dust, metal fragments and a fading black scorch mark follow. |
| 20–30 s | A chain pulls the chassis into the lane. The upper gauge shows the steel left, the lower hairline shows how long the block can stay. The shutter buckles under passing loads. |

The separate Limekiln take follows a real wave-six Auger through the first hit below half health, dive, exit and return to fire. The chevrons predict its rising point. The drill and the asphalt break sound at the actual entry and exit, even if a crossing delayed the dive. The broken surface still shows individual segments at close zoom. Water reflections approximate the sky and vehicle silhouettes.

The old **+18** was collectible scrap, so the tag now reads **18 SCRAP**. The old **−4** was the amount an opened Skin cart would take at the depot. Hover over the cart to see the resource and amount. The Pass scales, spell prices, cooldowns and dispatches are unchanged.

## Reproduce the takes

These recordings use the 1.5.1 dispatches. The offline driver defaults to 30 fps on High. Use Godot 4.7.2 with FFmpeg and a 1920 × 1080 display. After importing the project, run the following from the root.

```sh
for take in spill charge blockade assemble auger
do
    bash test/dispatch_film.sh "$take" /tmp/film
done
```

The [motion check](../../../test/road_fx_test.gd) exercises throws and chain pulls on four road bearings, damage, pause and the Auger’s moving exit forecast. The [sound check](../../../test/auger_sound_test.gd) waits for the drill to clear a junction and verifies both cues.

For the published cadence, instead record each take with a third argument of `front`, then `back`, then run `assemble` and `assemble-auger` in that directory. The 1.5.1 Auger capture logged an empty mesh batch during the last fraction of a second of the fade. Version 1.6.0 opens a batch only when it has triangles to draw. The movie driver may also report resources during shutdown after closing the last frame.
