# Deadwater Pass · the art study

[Art bible · A4 rules and illustrated detail plate](Art-Bible.pdf) · [Palette and rules, PNG](Art-Bible.png) · [Design proposals](roster/README.md)

## Detail by job

A good miniature reads twice. At Play, see the whole form, what moves and what supplies it. Up close, find evidence of the hands that built it. Use a seam at a change of panel, a bracket at a support, tread on the loaded tyre, a worn handle, a hose with two ends. Group grime in recesses and leave one generous surface quiet. Preserve the same painted light, scale and edge contrast from a cab to a shed to the road. Avoid both toy simplicity and photographic clutter.

**The middle Standpipe sets the standard.** Stripping it hides the control and the feed. Extra bands and a collection of labels make the feed harder to follow. Keep the gauge, a readable handwheel, one work number and wear around the couplings. All three views use the same body, lighting and camera. The lower row keeps the source pixels of the game camera.

![One Standpipe with too little detail, the intended finish and too much detail](roster/DetailRule.png)

Apply the same budget to the ground. Where the traffic turns, break the asphalt seam, polish a wheel path and collect grit along one edge. Let the stretch between turns go quiet. Use a hinge and a latch to explain how a service gate opens. Keep a long shadow or an unbroken face beside the detail so it still reads at Play. Remove any repeated pattern that shimmers in motion, even if it looks good on a sheet.

## Every release · sharpness and consistency

- Freeze a late wave at each stop. Save the same tick at Play (165%) and 300%, on High and Low. Show a native crop and a 2× enlargement using exact pixel replication. Check the intermediate preset and a moving camera for shimmer, seams, blur or a stale background. Record the window and world sizes.
- At Play, read the tower family and step, tell a Runner from a pickup and distinguish the cab from the load. Verify wheel clearance in a jam. Find the water main without tooltips. Compare every rig, branch, local vehicle and final threat with its live portrait. Flag any prop, rock border or depot that still reads as a stock primitive.
- At 300%, inspect material grain, corrugation, mesh, roof seams, tyre wear and the thin strokes in a number. Check for contact shade and broken verges. Watch dust and rain pass without veiling the road. Use the same test in open light and deep shade.
- Check each preset at native resolution with HiDPI enabled. No world upscaling, block dither, blur, fog over traffic or full-frame smoothing. Sample geometry edges, keep texture mips and adjust their bias only where moving tests justify it. If text falls apart, redraw it at the pixel size of the display.
- Inspect title, route, workshop, settings, field guide, ending and results beside live play, including colour-blind cues and HUD scales 90%, 100% and 115%. Compare portraits and type at 4K. Keep sight lines open around selected targets, off-screen calls and recovery work.
- Apply all nine rejections on the printed page to every stop. List unresolved failures with the evidence, including any case that works only at high magnification. See the [release comparison and limits](../../REVIEW.md).

## Original Deadwater study

The left view is the 1.2.1 release. The right view is an art target. Blender Cycles renders the study with full geometry and baked shadows. Godot projects still layers for the 100% comparisons. The close views use the projection at 3× on a 3840 × 2160 viewport. All the rectangles on the comparison sheets retain their original pixels. Open the PNGs at actual size.

## The service bend

![The bend at rest, under traffic and at close range](Deadwater.png)

The original models have broad flat facets. The discs and white collars repeat regardless of what is standing on them. A selected tower in the release puts “FIRST” over a pickup. The study trades those cues for material edges, a structure with a way up, broken banks and a fine survey mark. Two passes of the crew truck take different lines into the service yard. The second cuts the first. Ochre paint still marks the soft section.

## Indicator choice

![Three systems in identical traffic](Indicators.png)

**A wins on clearance.** The gauge sits across the roofline, leaving room for a target chevron. B repeats the pedestal shape. C makes it harder to tell which vehicle owns the reading. These are static comparisons. A moving camera, stacked alerts and colour-blind settings need separate tests in the live build.

## The models

![Five Ratchet variants and a Stovepipe with close and play views](Emplacements.png)
![Three vehicles on matched sections of road](Convoy.png)

## Where the study misses its own standard

* The little Runner loses its spokes and much of its jacket at 100%. The white helmet is doing most of the work. The tank band and swapped pickup door travel better.
* Redline and Double clutch share too much timber when seen from above. The top beam helps, but the small stencils and fine dish mesh disappear at fit. The canopy needs to carry the upgrade.
* The blue pickup has an almost black windscreen. The glass rule needs a stronger reflected plane. Its bonnet mark is more convincing up close than the repair stripe on the roof.
* The shed, delivery line and tanker tell one story. The two identical trees and repeated fencing still show how the set was built. Soil wear under the pipe ought to follow leaks more closely.
* The treatment takes the sheen off the road, at the cost of some immediate contrast on the soft section. Test it against a real Auger before relying on colour alone.
* No effects timing, accessibility result, frame rate or working animation can be inferred from the stills. The game uses a separate real-time art budget. Pixel dither stays off because it interferes with thin mesh and fine roof ribs.

## Reproducing this shoot

Use the study sources in this folder with a separate checkout of the **v1.2.1-rc1** tag. The original scene, overlay calls and poses come from that version. Start with an imported Godot 4.7.2 project and a working display. Set GAME to that checkout's absolute path, then from this folder run the following with Blender 4.3, Pycairo and Fontconfig available.

```sh
work=$(mktemp -d)
cp study/* "$work/"
cd "$work"
godot --path "$GAME" --audio-driver Dummy --resolution 1920x1080 -s "$work/before.gd"
for frame in traffic plate sky detail
do
    blender -b --factory-startup --python-exit-code 1 -P shoot.py -- "$frame" 21
done
godot --path "$GAME" --audio-driver Dummy --resolution 1920x1080 -s "$work/camera.gd"
printf '<fontconfig><dir>%s/art/fonts</dir><cachedir>%s/fontcache</cachedir></fontconfig>\n' "$GAME" "$work" >fonts.conf
export FONTCONFIG_FILE="$work/fonts.conf"
python3 folio.py
python3 sheets.py
python3 family.py
```

The original models, fonts and procedural materials need no additional commercial assets. Godot ignores this folder during import and export.
