# Main 06 · campaign roster

## Reading a Union post

[Play at 35°](../pass/Index.png) · [Value check](../pass/Value.png) · [Four sides of each post](../pass/angles/) · [Same height reference](../pass/scale/)

First find the footing. Look up to the moving part to identify the job. The small cream stencil by the approach is the same cut pattern used for the crew card and field guide. Its upright strokes count issue and refit levels. Short cross strokes record training. Changing a refit keeps the original stencil and foundation.

|Department|Paint order|Permanent shape|Members|
|---|---|---|---|
|Gunnery|Oxide red, D44536. Keep the discharge side clear.|Timber crib or bagged pit with painted sills|Ratchet, Gun nest, Long sight, Stovepipe, Cloudburst, Bottle rack, Pitch pot|
|Road gang|Works orange, F28B26, with chalk bars for passing drivers|Low skid or verge frame with paired runners|Road comb, Stop block, Tow hook, Standpipe, Line gang, Gritter|
|Salvage and weighing|Inspection green, 61A546, on load-bearing cheeks|Trestle feet, projecting beam or rolls|Blade crew, Rag picker, Stand scale, Checkweigher, Mooring post|
|Signals|Signal blue, 468ED2, with pale witness marks on raised plant|Overhead crosspiece over stayed uprights|Night watch, Shift bell, Condenser|

These are the four paint masters, reserved for Union identification. Outdoor paint wears through to primer and bare metal. Board tally marks use bone white over regional salvage paint. A rust panel or a hazard lamp can approach a department hue under local light. Shape and the stencil must carry the distinction even in greyscale.

Keep the working part about a quarter larger where scale allows, with a light rubbed edge. Preserve the family frame through both refits. Keep deck stores behind that silhouette. A broad brim, ear cups, a pourer's shield, a rain hood or a sawyer's visor should reinforce the role. In motion, look for the winding drum, the lamp turn and the return stroke. Keep recoil and idle motion separate. A trigger should stay still until traffic calls for it.

Warm flashes, white dust or water, brief chips and cool signals distinguish the trades. Keep the arc true to the job. A tow line belongs to the drum and to the load. Its slack, contact and shadow follow the road in 3D. No luminous outline around a post. Let the pale road, restrained scenery, contact shadow and upper edge light do the separation. Check both a sunlit road and a dark quay at 165% before signing off.

## Earlier roster sheets

The following images record the progression of the art. The [current inspection](../pass/) supersedes these earlier poses and fittings.

[21 crews at issue and at both final refits](Crews.png) · [First 16 vehicles and machines](West.png) · [Remaining 14 vehicles and machines](East.png)

Open the PNGs at original size. The middle vehicle column uses the pixel density of Play at 165% on a 1920 × 1080 screen. Close views fit each machine individually. The crews share a 35° camera, exposure and heading. Q and E are the two refit paths bought with scrap during a shift, independent of training.

These are parked poses of the dispatch models. A road unit uses its first-issue body with no hit flash. The Chain tractor and Last Draw show both loads. No road, movement or effects are composited into the plates. For a running convoy see [Dust ceiling at Play](Road.mp4) and the [grid captures](../logic/).

Rebuild with Godot 4.7.2 in a windowed session. The exporter fails if the model is empty, clipped or a caption overruns its column.

```
godot -s test/frontier/line/roster_proof.gd -- "$PWD/review/roster"
```

[Before and after for all 30 vehicles](Fleet-change.png) uses the original West and East sheets at [1cba820](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/1cba820/review/roster) on the left. Both columns use the same light. The repair slot changed from the Breakdown van to the [Patch balloon](../branch/polish/Patch.mp4). The other changes on these plates are visual. Board plates, mesh and watch positions follow the sprung bodies. The collector carries a lookout, the Breaker leads with a low rail wedge and the Road boss keeps its black bodywork. Only stack tips have a moving heat trace.

[Second pass against 54c02e8](Fleet-second.png) shows both distances again. Look along the roof and wheel lines.

* The Covered dray runs on a short two-axle wagon with larger rear wheels and bowed canvas. Its neighbour now has a basket and no wheels. The Felt carrier has crosswise rolls above the forks. The press keeps its rollers inside the travelling frame.
* The Runner has an exposed saddle, the Buggy has an open welded cage, the Breaker pushes a broad rail wedge and the Pinch cab has a split prow. The Road boss keeps the clean black saloon.
* The Toll collector lookout sweeps the road for loose wrecks. A yellow coat sits above a dark open hatch with a lid behind and a round work lamp in front. Press, boiler and other high watches share the work lamp. The dray hand uses binoculars. These are visual cues only.
* The Chain tractor trails separate carts. Last Draw has a taller, plated cab and tank trailers. The ice runner carries runners under the nose, the valve van has hose loops and the boiler carries its steam drum high.

[Original 19 crews before and after staffing](Watch.png) · [Two additional watches](../branch/)

## Who stays on watch

Six posts run unattended once the Union has set them up. Their moving hardware uses the shift clock and pauses with traffic. Fifteen need hands, including the two new watches. The same assembly feeds the field guide, training and road. In [the paired sheet](Watch.png) the left sample omits the watch fittings and the right uses the current assembly. [Previous staffed sheet](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/54c02e8/review/roster/Crews.png).

|Post|Decision and visible reason|
|---|---|
|Ratchet|Automatic. A salvaged traverse head follows one cab. A hooded feed box and scanning eye replace the chair.|
|Road comb|Automatic. The axle trips the striped rocker. The reel draws in the strip.|
|Stovepipe|Loader. Ear cups, a round in the glove and a low worked screen identify the pit. The loader ducks and comes back up.|
|Tow hook|Winch hand. A harnessed fitter chooses between a tow and a wreck and works the crank. Right of way adds an independent second drum.|
|Pitch pot|Pourer. Leather bib, shield and gauntlets protect the operator leaning into the sweep.|
|Cloudburst|Automatic. Twin hollow acoustic horns follow the flight line.|
|Long sight|Marksman. A pale field shirt and scarf show beneath the awning. The prone watch settles behind the supported sight after the flash.|
|Bottle rack|Loader. The rail hand lifts a fresh bottle between volleys. Ear defenders stay on.|
|Night watch|Lamp hand. A seated watcher in oilskins turns with the lamp and calls the target.|
|Standpipe|Valve hand. A braced operator checks the sweep and returns the wheel.|
|Line gang|Rope fitter. A harness and gauntlets suit the exposed winch deck.|
|Stop block|Automatic. A counterweighted flag rocks when the axle trips the brake.|
|Stand scale|Weigh hand. The fitter watches the sight tube and draws off the extra load.|
|Shift bell|Porter. The worker pulls the line to call a particular partner through the blinds.|
|Rag picker|Sorter. A visor and gloves protect the attendant feeding the stripping rolls.|
|Checkweigher|Automatic. A load trips the balance beam. The jaw and poise above the dial make the weighing cycle visible.|
|Mooring post|Dock hand. A harnessed worker takes up slack on the falls under the sheer legs.|
|Condenser|Automatic. The steam cycle drives an exposed extraction fan behind a guard.|
|Gritter|Road hand. A winter coat and high collar suit the operator working the hopper gate.|
|Blade crew|Saw operator. A shielded fitter rides the turntable and pulls back as the boom drops.|
|Gun nest|Three independent hands at the parapet. The wide gallery adds hands up to five. The other path keeps three firing positions and adds a loader.|

At Play the silhouette and movement do most of the work. Ear cups, straps and the small tools need close zoom. Long sight still loses part of the body under the shade at Overhead.

## Work clothes and refits

[Before the kit pass](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/e8ceec4/review/roster/Crews.png) · [After](Crews.png)

Read the amber shoulder stripe as the Union mark. The headwear separates the jobs. Look for the canvas hoods, ear cups, peaked caps, shields and the variation between the three seats. Through cut has two spaced discs under one wide bolted shroud. The machine carries its ballast behind the pivot. The gallery's brown and teal boxes are strapped stores. Look below the near rail for the spare and beside the ladder for the water can. Stand scale has an outside dial and level marks. The Condenser has an exposed return coil and a bolted grille.

[Cab and stance comparison against e8ceec4](Fleet-third.png) pairs both distances on the same sheet. Follow the rooflines even when the paint is hard to see. The dray has an open hoop and folded canvas, the carrier a long blue bonnet and two rolls, the press an overhanging cab and tall travelling frame, and the Service van a sloping winter cab and hose bank. The Service van works on The thaw line. The Rag mill repairer is the Patch balloon. The three fast fighting vehicles now sit nose down, with larger rear tyres and different front and rear rotation rates.

The final stance check samples both shoulders and the middle of every tyre at 48 positions. It also checks both steering limits against the shell and fitted ironwork. The Runner's fork opens around the rim, the Buggy and Breaker have wider wheel arches, and the nose braces meet the inner crossmember. The snow and harbour Runner take the same hub lift as the desert model. Reissuing the same vehicle leaves axle height unchanged.

[Acceleration · Runner, Buggy and Breaker](Acceleration.mp4) is a silent 25 fps motion test at 35°. Each camera follows one cab. The bottom trace is speed. Compare frame 0 at rest, 15 under acceleration, 32 on the hit and 65 after braking. The drive clock turns each wheel at its own rolling radius. A burst at the stack lip follows a change in speed, then decays. This test uses a controlled speed and damage trace. [Play](../anim/) shows the normal traffic controller.

```
godot --resolution 320x180 --audio-driver Dummy -s test/frontier/line/convoy_review.gd -- /tmp/acceleration.rgb
ffmpeg -f rawvideo -framerate 25 -video_size 1536x500 -pix_fmt rgb24 -i /tmp/acceleration.rgb -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags faststart Acceleration.mp4
```
