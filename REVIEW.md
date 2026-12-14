# Dustline · 1.2.1 RC1

**Readability at 100% zoom.** A pale steel lip now identifies placed towers, even beside a pump or conveyor. Look for the white line across a Buggy’s bonnet and roof, the black chevron on a Picker and the pair of pale borders on a Bowser’s water band. These marks turn with each vehicle and stay on its body in a queue.

This patch keeps the 1.2 terrain, lighting, camera, HUD layout and simulation. It preserves checkpoints, targeting, tower spacing and prices. The [1.2 art report](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/v1.2-rc1/REVIEW.md) has the original model sheets and timings.

## Four stops at fit

Each pair shows the same Standard replay, wave, tick, camera and High preset at **1920 × 1080**. Open either image at its original size. The left frames come from the 1.2 release review. The right frames use the game pack extracted from the new Mac build, rendered on Linux. The live unit lists matched across all four replays, including IDs, positions, levels and burrow states. The vehicle totals include units just entering the frame.

### Deadwater Pass

**Breaker yard · wave 8 · Tow.** Check the little Ratchet below the west bend, then the two winches at the crossing. The winches have different rims because only one is firing. The dark base separates the sandbags from the dirt even on the sunlit side.

| 1.2 · Before | 1.2.1 · After |
|---|---|
| ![Old Deadwater Pass](review/Pass12.png) | ![Deadwater Pass at fit](review/Pass121.png) |

### Limekiln Cut

**Night freight · wave 9 · Lift.** The fan to the right of the weighbridge has no steel lip. The Spark gap to its left does. Stronger reflected light picks out cab tops against blue-grey quarry shadows. Follow the two Pickers through the hairpin.

| 1.2 · Before | 1.2.1 · After |
|---|---|
| ![Old Limekiln Cut](review/Cut12.png) | ![Limekiln Cut at fit](review/Cut121.png) |

### Salt Exchange

**No free track · wave 10 · Points.** The pale salt needs the least extra light on towers. Dark feet and a thin edge carry their outline against the pads. The repeated orange engine covers on the approach belong to tracked Augers. Look for the black cross on the recovery flatbed as it rounds the east turn.

| 1.2 · Before | 1.2.1 · After |
|---|---|
| ![Old Salt Exchange](review/Exchange12.png) | ![Salt Exchange at fit](review/Exchange121.png) |

### Low Tide Works

**Green water · wave 9 · Lock.** Watch for the tandem towers below the upper road, the generator inside the loop and the two by the bridge. The Tenders carry a transverse rescue stripe. The brass plate near the west turn marks a wreck still worth 24 scrap.

| 1.2 · Before | 1.2.1 · After |
|---|---|
| ![Old Low Tide Works](review/Works12.png) | ![Low Tide Works at fit](review/Works121.png) |

## What the eye can pick up

Two independent AI first-look checks used unlabelled frames reduced to 1100 pixels wide in colour and 1152 in greyscale. Both found **6 / 5 / 6 / 5** towers in the order above. The first check preceded the final cab stencils. It caught a real weakness in the small four-wheelers on the Cut. The second picked out bikes, tankers, tracks, box trucks and wings. The tower rims were its strongest cue.

**Remaining weakness.** At the inside of the Cut’s bend and under overlapping Gliders on Salt, some of the smallest roof marks disappear. The middle Spark gap at the weighbridge is the easiest tower to lose. The reduced views test recognition under less detail. A timed two-second test with new human players is still outstanding.

### Selection, firing and salvage

The selected Ratchet at upper left has a wide teal rim and its priority. The firing Tow hook at upper right flashes brass across the front. If a selected tower fires, the ends of its rim keep the selection colour. A chain hit never lights a second tower. The lower pair shows the same wreck and traffic with ordinary and colour-blind markers.

![Selection, fire, ordinary wreck and colour-blind wreck](review/Signals121.png)

Health bars have opaque dark rails. Colour-blind mode uses white and striped cyan for ordinary and slowed vehicles, a wider white firing flash, and cyan selection. Wrecks keep a dark plate and brass frame. The arrow, label and backing remain visible over open water and steel when a Glider or the lead vehicle goes off screen.

| 100% · Colour-blind markers | 300% · Off-screen calls |
|---|---|
| ![Deadwater Pass accessibility check](review/Pass-Contrast121.png) | ![Low Tide Works edge markers](review/Works-Edge121.png) |

### Local contrast

The map controls the amount of reflected light on upward faces. Vertical faces stay dark, with a thin highlight on grazing angles. One existing enamel colour per type carries its accent. Contact shadows now have a firm centre even on Low. At fit, towers grow **12%**, with their widest feet kept inside the placement radius. Vehicles gain **7% height and 5% width**, keeping their length and the gap between bumpers. The size increase tapers to zero by 175% zoom. Shot origins, targeting lines, previews and bar heights follow the models.

For a separate check I captured the same frames twice per build, once with the machines and once with those 3D models and contact shadows hidden. The table gives the **median number of high-contrast pixels** per fixed window. Higher means more of the area differs clearly from its immediate background.

| Stop | Towers · 1.2 → 1.2.1 | Road vehicles · 1.2 → 1.2.1 | Live vehicles |
|---|---:|---:|---:|
| Deadwater Pass | 2,701.5 → 2,986.5 | 590.5 → 957.5 | 31 |
| Limekiln Cut | 2,736 → 3,546 | 563 → 792 | 24 |
| Salt Exchange | 1,719.5 → 2,680 | 560.5 → 835.5 | 22 |
| Low Tide Works | 1,915 → 3,083 | 606 → 938.5 | 24 |
| **All samples** | **+28.4%** | **+49.2%** | **101** |

The threshold was 55 out of 255 in absolute Rec. 709 luma difference. Windows started 40 pixels left and 72 above the base for towers (80 × 100), 24 left and 30 above the road point for vehicles (48 × 44). The sample includes 22 towers and 87 road vehicles. I excluded clipped windows, wrecks, buried Augers and aircraft. Seven fully framed Gliders separately rose from 585 to 720 pixels. Nearby traffic and shadows can enter a window. The measure includes the effect of larger models and cannot tell whether someone recognises a class.

## Native pixels against 1.1

Each strip uses **1.1 above and 1.2.1 below**, in the order **tower, vehicle, road edge**. Each sample is 242 × 136 pixels at identical coordinates. All 24 rectangles matched their source RGB pixels exactly. Open the PNG at 100% if the page scales it down.

Both releases draw one world sample per physical pixel in the play area and use nearest filtering. The cuts show the change in material and contrast, with single-pixel joints, road paint and stepped diagonals still visible. As a separate control, **all 131,648 pixels** in the four road-edge samples matched 1.2 exactly. The patch adds no screen filter, blur or resolution change.

**Deadwater Pass** · Stovepipe, Bowser and Buggy, southwest lane

![Deadwater Pass native pixels](review/Pass-Pixels121.png)

**Limekiln Cut** · Stovepipe, Lime tipper, bend at the grating

![Limekiln Cut native pixels](review/Cut-Pixels121.png)

**Salt Exchange** · Axle counter, Augers at the rail crossing, depot straight

![Salt Exchange native pixels](review/Exchange-Pixels121.png)

**Low Tide Works** · Spark gap, Bowser, raised approach

![Low Tide Works native pixels](review/Works-Pixels121.png)

## Release checks

- All 65 default headless suites passed **13,108 checks**, plus startup. The new checks cover enamel on every tower variant and vehicle model, shared materials, clearance, zoom, shot and cable alignment, and the firing cue.
- Another **110 rendered checks** passed on Linux under Godot 4.7.2 Compatibility with Mesa llvmpipe. I checked each stop at fit on Low, Medium and High, and checked selection, colour-blind mode, 175% and 300% zoom. The Works and Exchange also had off-screen alerts in the zoomed accessibility check.
- The universal Mac archive passed signed-page checks for arm64 and x86_64, Retina settings, pack, version and licences. The extracted pack completed a 90-frame startup test. The build is ad hoc signed and lacks Apple notarization. **No Mac hardware was available.** The [Mac checklist](README.md) covers native display, input and audio.
