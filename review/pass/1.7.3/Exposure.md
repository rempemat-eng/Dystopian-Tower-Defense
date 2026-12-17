# Union paint in direct sun

I held the old geometry and sun fixed to isolate the material change. These 16 High samples use two fully upgraded branches per post at 165% and a 5× inspection view. Each measurement covers a two-unit square around the post in a quiet frame at native 1920×1080. The projected Union badge is excluded. The figures are the highest reading in each set of four views, measured before and after.

| Post | Brightness at the 99th percentile (0–255) | Pixels with any channel at 255 | Pixels at luma 245 or above |
|---|---:|---:|---:|
| Gun nest | 240 → 195 | 3.289% → 0.000% | 0.584% → 0.000% |
| Long sight | 218 → 192 | 0.311% → 0.121% | 0.078% → 0.000% |
| Blade crew | 225 → 191 | 1.031% → 0.000% | 0.739% → 0.000% |
| Line gang | 225 → 196 | 3.267% → 0.206% | 0.567% → 0.099% |

The test runs on Godot 4.7.2 with the Compatibility renderer and Mesa software rendering. It checks exposure on the practice lane. It does not measure Mac performance or assert zero clipped highlights in every shot.

```sh
godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/frontier/line/crew_exposure.gd -- /tmp/union-exposure
```

## Matching native crops

The same 1.7.2 fittings appear on both sides. The new hide and gunner positions are examined separately. Images include a small border outside the measurement square. See the [measurement code](../../../test/frontier/line/crew_exposure.gd).

| Post | Fitting | Play before | Play after | Close before | Close after |
|---|---|---|---|---|---|
| Gun nest | L3 | [Before](Paint/Before/nest-L3-Play.png) | [After](Paint/After/nest-L3-Play.png) | [Before](Paint/Before/nest-L3-Close.png) | [After](Paint/After/nest-L3-Close.png) |
| Gun nest | R3 | [Before](Paint/Before/nest-R3-Play.png) | [After](Paint/After/nest-R3-Play.png) | [Before](Paint/Before/nest-R3-Close.png) | [After](Paint/After/nest-R3-Close.png) |
| Long sight | L3 | [Before](Paint/Before/sight-L3-Play.png) | [After](Paint/After/sight-L3-Play.png) | [Before](Paint/Before/sight-L3-Close.png) | [After](Paint/After/sight-L3-Close.png) |
| Long sight | R3 | [Before](Paint/Before/sight-R3-Play.png) | [After](Paint/After/sight-R3-Play.png) | [Before](Paint/Before/sight-R3-Close.png) | [After](Paint/After/sight-R3-Close.png) |
| Blade crew | L3 | [Before](Paint/Before/blade-L3-Play.png) | [After](Paint/After/blade-L3-Play.png) | [Before](Paint/Before/blade-L3-Close.png) | [After](Paint/After/blade-L3-Close.png) |
| Blade crew | R3 | [Before](Paint/Before/blade-R3-Play.png) | [After](Paint/After/blade-R3-Play.png) | [Before](Paint/Before/blade-R3-Close.png) | [After](Paint/After/blade-R3-Close.png) |
| Line gang | L3 | [Before](Paint/Before/gang-L3-Play.png) | [After](Paint/After/gang-L3-Play.png) | [Before](Paint/Before/gang-L3-Close.png) | [After](Paint/After/gang-L3-Close.png) |
| Line gang | R3 | [Before](Paint/Before/gang-R3-Play.png) | [After](Paint/After/gang-R3-Play.png) | [Before](Paint/Before/gang-R3-Close.png) | [After](Paint/After/gang-R3-Close.png) |
