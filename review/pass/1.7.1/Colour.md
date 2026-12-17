# World contrast at Play

Each link compares two native 1920 × 1080 views of one frozen frame at 165%. The left half shows the 1.7.0 finish. The right half uses the new [world finish](../../../src/print_finish.gdshaderinc). Both keep the earlier chroma lift. The overlay and menus bypass this change.

Across the eight stops, the median shadow value moved from 35.6 to 24.7, and the median highlight from 146.4 to 155.0. Median contrast changed by +12.0%. 0 of 12,042,240 measured pixels gained a clipped channel.

| Stop | Shadows, P2 | Highlights, P98 | Contrast | Chroma | Edge contrast | New clips |
|---|---:|---:|---:|---:|---:|---:|
| [Deadwater Pass](frames/deadwater/Colour.png) | 39.5 → 23.8 | 131.3 → 148.9 | +22.7% | -0.02% | +23.6% | 0 |
| [Limekiln Cut](frames/limekiln/Colour.png) | 34.5 → 22.6 | 149.0 → 157.0 | +12.6% | -0.10% | +13.4% | 0 |
| [Salt Exchange](frames/salt/Colour.png) | 0.9 → 3.6 | 203.5 → 204.2 | +8.9% | -0.47% | +10.6% | 0 |
| [Low Tide Works](frames/coast/Colour.png) | 32.4 → 23.3 | 160.5 → 168.5 | +12.1% | -0.49% | +13.2% | 0 |
| [Ropewalk](frames/canal/Colour.png) | 36.8 → 25.7 | 140.4 → 147.6 | +11.8% | +0.01% | +12.2% | 0 |
| [Rag mill](frames/mill/Colour.png) | 44.9 → 25.7 | 143.8 → 153.1 | +17.5% | -0.00% | +14.5% | 0 |
| [Dry Dock 12](frames/dock/Colour.png) | 30.9 → 26.8 | 137.0 → 143.4 | +10.4% | -0.52% | +11.9% | 0 |
| [The thaw line](frames/thaw/Colour.png) | 57.8 → 51.4 | 188.4 → 191.6 | +9.8% | -0.04% | +10.6% | 0 |

The two reference bands, 20–25 in the shadows and 150–160 in the highlights, both hold in 1 of 8 scenes. One curve serves every scene. The Pass and the mill get additional shadow and highlight adjustment to offset the fill light on dusty ground. Salt, dark water and snow retain their different light levels. The curve moves all three channels together through the midtones. A soft transition above black protects fine glass and cab detail. The shader uses one native sample without filtering or sharpening.

We measured the middle 784 rows of each half, excluding both sets of controls. Shadows and highlights use the 2nd and 98th percentiles of display luma on a 0–255 scale. Contrast uses its standard deviation. Chroma uses mean RGB spread. Edge contrast uses the median change in the stronger step to the right or below across existing edges from 8 to 130 levels. New clips count pixels where any channel newly reaches 0 or 255, even if a different channel was already clipped.
