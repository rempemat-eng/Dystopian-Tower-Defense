# Main 06   /   Restored camera

## Three steps in the camera review

The paired images below record the first restoration. **Current** links use the final Standard preset with a square Fit plan. The player can also choose [Overhead and Low](../tilt/). The older 48.59° column is the historical lens reconstructed from its 3:4 ground ratio at the same tick. The new Overhead is 48° with the same square Fit plan as Standard.

| Stop | Original 29° | Historical 48.59° | First restored 35° | Current 35° |
|---|---|---|---|---|
| Deadwater Pass | [Fit](PassFit29.png) · [Play](PassPlay29.png) | [Fit](PassFit49.png) | [Fit](PassFit.png) · [Play](PassPlay.png) | [Fit](../../logic/deadwater/Fit-HUD.png) · [Play](../../logic/deadwater/NW-HUD.png) |
| Limekiln Cut | [Fit](CutFit29.png) · [Play](CutPlay29.png) | [Fit](CutFit49.png) | [Fit](CutFit.png) · [Play](CutPlay.png) | [Fit](../../logic/limekiln/Fit-HUD.png) · [Play](../../logic/limekiln/NW-HUD.png) |
| Salt Exchange | [Fit](ExchangeFit29.png) · [Play](ExchangePlay29.png) | [Fit](ExchangeFit49.png) | [Fit](ExchangeFit.png) · [Play](ExchangePlay.png) | [Fit](../../logic/salt/Fit-HUD.png) · [Play](../../logic/salt/NW-HUD.png) |
| Low Tide Works | [Fit](WorksFit29.png) · [Play](WorksPlay29.png) | [Fit](WorksFit49.png) | [Fit](WorksFit.png) · [Play](WorksPlay.png) | [Fit](../../logic/coast/Fit-HUD.png) · [Play](../../logic/coast/NW-HUD.png) |

Open either frame at actual size. Each pair is one Standard shift replayed from dispatch one to the same simulation tick. The same crews, traffic, shots, scrap, water and elapsed time are in both takes. Fit is 100%. Play is the northwest pan limit at 165%. These are native 1920 × 1080 Godot captures, with no filtering or image resizing.

For this comparison the camera stays at **35°** across all four stops. Restoring pitch alone still left too much dead rock. The extra low-camera border is gone. At Fit, the 3D scene opens out in depth before rendering. A ground metre projects to 34.29 px across and 27.43 px back, compared with 16.62 px back at 29°. The tradeoff is a longer footprint in depth for round objects at Fit. This adjustment tapers out by Play, where the scene has its original proportions. No routes, collision dimensions or ranges changed.

The height below is the projection of the build rectangle before local exclusions, measured along the screen's vertical axis. The framing and overlays are tested independently of the pitch constant. For the full four-corner HUD and clear sets see [road inspection](../../logic/).

## Deadwater Pass

Wave 9 · Dust ceiling · tick 3804 · 12 water · 76 scrap · 26 vehicles · 5 crews. Build depth **383 → 631 px**.

| 29° previous | 35° restored |
|---|---|
| [![Deadwater Pass Fit before](PassFit29.png)](PassFit29.png) | [![Deadwater Pass Fit restored](PassFit.png)](PassFit.png) |
| [![Deadwater Pass Play before](PassPlay29.png)](PassPlay29.png) | [![Deadwater Pass Play restored](PassPlay.png)](PassPlay.png) |

## Limekiln Cut

Wave 9 · Night freight · tick 3762 · 12 water · 1 scrap · 20 vehicles · 6 crews. Build depth **426 → 704 px**.

| 29° previous | 35° restored |
|---|---|
| [![Limekiln Cut Fit before](CutFit29.png)](CutFit29.png) | [![Limekiln Cut Fit restored](CutFit.png)](CutFit.png) |
| [![Limekiln Cut Play before](CutPlay29.png)](CutPlay29.png) | [![Limekiln Cut Play restored](CutPlay.png)](CutPlay.png) |

## Salt Exchange

Wave 9 · Empty return · tick 3405 · 12 water · 75 scrap · 17 vehicles · 4 crews. Build depth **389 → 642 px**.

| 29° previous | 35° restored |
|---|---|
| [![Salt Exchange Fit before](ExchangeFit29.png)](ExchangeFit29.png) | [![Salt Exchange Fit restored](ExchangeFit.png)](ExchangeFit.png) |
| [![Salt Exchange Play before](ExchangePlay29.png)](ExchangePlay29.png) | [![Salt Exchange Play restored](ExchangePlay.png)](ExchangePlay.png) |

## Low Tide Works

Wave 8 · No moorings · tick 3768 · 17 water · 214 scrap · 19 vehicles · 4 crews. Build depth **432 → 713 px**.

| 29° previous | 35° restored |
|---|---|
| [![Low Tide Works Fit before](WorksFit29.png)](WorksFit29.png) | [![Low Tide Works Fit restored](WorksFit.png)](WorksFit.png) |
| [![Low Tide Works Play before](WorksPlay29.png)](WorksPlay29.png) | [![Low Tide Works Play restored](WorksPlay.png)](WorksPlay.png) |
