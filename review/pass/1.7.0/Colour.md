# Colour at Play

Each link opens two 1920 × 1080 views. The left half uses the old finish. The right uses the new one. Godot holds the same render target while the cover and effects materials switch. No clock tick, shift of the camera, resize or sharpening separates the halves. The menu and HUD keep their existing colours.

The shared [finish](../../../src/print_finish.gdshaderinc) moves muted colours 8% farther from their luminance, tapers the boost on safety paint and fire, and adds a shallow contrast curve centred just above middle grey. It leaves the black and white anchors alone. The grade also applies to later stops using these materials.

| Midpoint at 165% | Chroma lift | Luma contrast change | Median local edge change | Newly clipped pixels |
|---|---:|---:|---:|---:|
| [Deadwater Pass](frames/deadwater/Colour.png) | +7.9% | +2.6% | +2.5% | 0.02% |
| [Limekiln Cut](frames/limekiln/Colour.png) | +7.7% | +2.7% | +2.4% | 0.04% |
| [Salt Exchange](frames/salt/Colour.png) | +7.8% | +2.6% | +2.6% | 0.09% |
| [Low Tide Works](frames/coast/Colour.png) | +7.4% | +2.4% | +2.6% | 2.04% |
| [Ropewalk](frames/canal/Colour.png) | +7.9% | +2.7% | +2.5% | 0.03% |
| [Rag mill](frames/mill/Colour.png) | +7.9% | +3.0% | +3.0% | 0.00% |
| [Dry Dock 12](frames/dock/Colour.png) | +7.5% | +2.3% | +2.5% | 2.44% |
| [The thaw line](frames/thaw/Colour.png) | +7.8% | +3.7% | +3.4% | 0.01% |

The middle 784 rows exclude the top and bottom controls. Chroma uses mean RGB spread. Luma contrast uses the standard deviation of display luma. The local column takes the median change across existing edges between 8 and 130 levels, using the stronger neighbour to the right or below. Clipping counts pixels that newly reach either end of any display channel. This tests retention of detail across the frame. It cannot measure how quickly a person recognises a specific post.
