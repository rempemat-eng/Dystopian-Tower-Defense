# Dustline 1.4.3 · eight-stop field review

[Native Play frames](maps/) · [Rendering and M4 test](Render.md) · [All 39 shifts](Balance.md) · [People](People.png) · [Equipment off the post](Weapons.png) · [Play index](Index.png) · [Greyscale](Value.png)

The most useful comparison is the [previous Pass crossing](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/ea1a30e/review/pass/maps/Pass-final.png) beside the [new crossing](maps/Pass-final.png). Both are High at 35° and 165%. The new orders and spacing change arrival times. The two busy views are 21 simulation ticks apart. The [previous sheets](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/ea1a30e/review/pass) and the [first colour correction](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/99c7c30/review/pass) remain available for comparison.

![Blind return, wave 9 at Play](maps/Pass-final.png)

## What I would check first

* **Impact and recovery.** In the [Stovepipe clip](mortar.mp4) the first impact blooms near 0.45 s. At 0.7 s the separated brown dust and dark fragments show the point of contact. By 1.3 s the truck has moved and the smoke remains behind. The plume rises and fades over two seconds. Small impacts use short sparks and dirt. The muzzle effect and unheaded tracer replaced the four-point flares and orange darts. The [turning watch](Turn.mp4) shows the revised profile in three directions.
* **Queue clearance.** In the [Gun nest split](nest.mp4), check the Runner behind the Bowser at frames 12–18. At this angle the tank hides part of the bike. I checked every frame from 12 through 18. The tightest gap between the [two model outlines viewed from above](maps/Runner.svg) is **0.316 m**. The separate 60 Hz traffic test finds **0.354 m** between simplified rounded footprints during these 21 ticks and **0.216 m** over the encounter. The model test includes the projecting parts. Neither test excludes camera occlusion or certifies every vehicle pairing.
* **Crew colour.** The glyph plates keep the original stencil. The backing timbers and sill now show between short patches of oxide. The bright end of the automatic post is gone. The low net and prone watch, broad open parapet and tall automatic head are the first three marks I look for in [Gunnery](Crews-01.png). The ladder has a clear arrival point. The high perch now moves with Cloudburst. Look at the [equipment sheet](Equipment-01.png) at its native size. Small fittings remain far easier to distinguish up close.
* **People.** The fingertips now curl separately around the shared control poses. Seams split the knuckles and the elbows have separate guards. The two Board hands have lighter scarves, layered shoulders, knee straps and different silhouettes. A coat and belt rise clear of the roof opening. [People](People.png) isolates these poses. The hand details still disappear first at Play.
* **Fleet.** A stone brow braces the tipper. A roof hand on the Felt carrier now clears the moving rolls. The Sling carrier has a dock hand and tied lifting links. The Pontoon van has paired push knees and tyre fenders. Reusing the mill wagon used to drop nested animated parts. Every copy now gets its own rider and exhaust material. The road test instantiates two, then checks animation, pause and acceleration across the fleet.
* **Wear and crossings.** I traced the remaining figure south of the Pass crossing to a circular pit touching a separate skid. A regression projects the round mark back into the affected road section. Pits and their chips now stay out of braking runs, including on crossing approaches. Skipping a pit still consumes its random samples so repairs farther down the road do not jump. Deposits break up the shoulder and the bright edge grit is smaller. Salt’s ramp caps sit below the surface and the crane holds mixed offcuts. The Gate tug lost the floating wave symbol.
* **Forecast.** Read the unshortened vehicle names on [Low Tide Works](maps/coast.png), [Rag mill](maps/mill.png) and [The thaw line](maps/thaw.png). Long names use two baselines inside the same strip.
* **Performance.** The [two-preset census](Render.md) records geometry and submissions per stop. The Works submitted the most draw calls on High (670). The Pass submitted the most primitives (2.16 million, including 1.08 million for shadows). The 24-row Mac reporting path and 358 benchmark checks passed here. The Linux machine uses software rasterization. I have no M4 timings.

**Test scope.** The closing run covered 17 targeted gameplay, road, scenery and rig suites with 6,577 checks. Separate checks covered vehicle motion, materials, forecast text, hit effects and the benchmark. I did not repeat every historical control replay.

The material changes keep a deliberate separation between top and side faces. In [the Cut](Fleet-02.png) dust collects on a dark chassis. In [the mill](Fleet-04.png) indigo and madder sit apart from the Union trim. At Play the weakest distinctions are still the two weighing jobs and the small monitor fittings. A crowded shoulder can be physically clear but difficult to read. The campaign orders win without training. Two still take very little damage before wave nine.

## Supporting checks

The following detail notes cover the work leading to this revision. The [plant studies](plant/), [cable investigation](lines/), [release triptychs](releases/) and [four-quadrant captures](../logic/) are earlier inspection records. Use the eight native frames and the two Play clips above for current effects and colours.

## What crossed the road

I replayed the ninth wave from the earlier capture. At tick 3141 the brass endpoint belonged to the cab held by Tow hook 3. The yellow sleeve belonged to its return line on wreck 362. The cab was 383. The +33 belonged to a payment. That particular post had the final **Right of way** refit with two drums. Its two jobs were legitimate. Their shared screen origin and pale strokes obscured that distinction.

The [new Play shot](lines/Play.png) and [close shot](lines/Close.png) isolate an equivalent pull in the simulation. Ordinary posts must release the cab before winding. Two rollers on Right of way can pay out separate wires. Each wire has a depth-tested curve, a load fitting, slack and a shadow or ground trace. The wreck skids towards the post and takes its click area with it. I limited the movement to a short skid so the wreck still occupies the same lane for traffic decisions. The UI only draws the short dashed leader to a displaced claim label on hover. The receipt, claim timer and price remain visible.

The same check covered the Picker, visiting Line gang and Mooring post, the transfer table at Ropewalk and the Patch balloon. The last two already had world geometry. The balloon has its own worker on a line. I removed the redundant overlay. The close inspection lane also needed to call the travelling crews' wire animation, since it previously drew only their impact cues.

**Limit.** The contact point uses the load's oriented footprint. A bumper with an unusual overhang can leave a gap. Depth testing hides a line behind traffic, but there is no collision solver to bend wire around an intervening vehicle or obstacle.

## 1 · Form, people and materials

[Original clothes study](paint/First-shift.png) · [People at work](People.png) · [Four sides of each variant](angles/) · [Scale plates](scale/) · [Paint adjustments](paint/)

The standing checker is the same 1.75 m figure across the 21 posts and 30 road and air jobs. Quarter-metre divisions share a baseline. The adjacent close portraits fill their individual frames. Judge relative heights on the scale plates. The raised and crouched poses can make two workers of equal height look very different. The Gun nest hands stand on a raised deck with knees flexed. The earlier isolated portraits omitted the equipment carried by their parent meshes. That omission made them appear to hold a belt in space.

I built the clothes and articulated figures in this project. The faces, scarf, chin, boots, trim, belt and gloves use the same underlying proportions. The Union issues role-specific headgear. The visible Board lookouts wear masks and scavenged armour. The newest check found that orange sleeve guards hid the gloves. I cut the cuffs back, tapered the sleeves and separated the fingers and thumb around the controls. The Long sight portrait exposed an air gap under the prone watch. A folded pad now supports the torso and elbows. The landing and working assembly stay together as it turns.

|Crew plates|Issue comparison at Play and close|Standing figure, close view and both refits at Play|
|---|---|---|
|Gunnery|[01](Crews-01.png)|[01](Equipment-01.png)|
|Road gang and first salvage post|[02](Crews-02.png)|[02](Equipment-02.png)|
|Weighing, remaining salvage posts and Signals|[03](Crews-03.png)|[03](Equipment-03.png)|

**Fleet.** [Six silhouettes](../play/Profiles.png) · [01](Fleet-01.png) · [02](Fleet-02.png) · [03](Fleet-03.png) · [04](Fleet-04.png) · [05](Fleet-05.png)

The six lookalikes now include a canvas trike, a bonneted carrier, a forward cab over the press roller, a half-track van, an open sling tug and a workshop with an elevated bridge and split bow. Worn leading edges and lighter outside riders make acceleration and the nose of a push easier to follow. I took the redundant lookout off the workshop. The repeated slat guard is limited to two jobs. The Board's cleaner officer remains an exception.

The Pass gets oxidised paint and dust, the Cut lime, the Exchange salt bloom, Ropewalk pitch and hemp, the mill stained cloth, the Works and Dock marine finishes, and the thaw road high visibility cloth and frost. The common fleet gets the finish of the stop it visits. During review I found an over-broad material replacement that discarded the installed camera and preset settings on some assemblies. Installed materials now keep those settings.

**Limits.** The climate difference between dry salt and lime is subtle on small cabs. A change in paint does not mean a different chassis. The closed-cab drivers and the balloon fitter have less facial detail than the dedicated portraits. The gloves use articulated palms with shaped fingers, without individual finger joint animation. Some contacts can show a hairline gap. The height plates are visual comparisons, not certification of every door and rung.

### What changed after the first inventory

[First off-post sheet](paint/Weapons-before.png) · [Reissued inventory](Weapons.png) · [Three-direction inspection film](Turn.mp4) · [Earlier Board portraits](paint/Board-before.png)

* The first plate exposed a detached rotating piece on Ratchet. Its pivot had missed the height change of the parent assembly. The revised silhouette stays together at both detail levels. I toned down the striped supports. The three Gun nest silhouettes carry different loads. The earlier bright blocks are gone.
* The shade on Long sight and the person under it now turn together over low cover. The stationary furniture no longer rises across the rotating pose. The 1,829 checks include a full 360° in one-degree steps at each of the five configurations on an unobstructed site. External scenery still matters. The three-board clip uses the real crew on a controlled lane. The first recording projected its effects at Fit over a close camera, so I corrected the test lens and recorded again. A leftover canvas triangle in the isolated portrait came from the bedding in the same mesh batch. It is excluded from the detached view.
* Blade crew's chain appeared as a bunch of teeth in a still because the first animation tick supplied their positions. The exposed loop now has the same resting and running path. The rack, pourer and pit have distinct working surfaces. The twin open horns and the steam whistle replace solid caps. The steel grab replaces the brightly tipped horseshoe. The lamp post lost two redundant supports and the automatic post lost the spare light.
* A pole crossed the Buggy rider. The revised handrail sits behind the new working pose. The Toll collector's old hatch and inspection lamp obscured the lookout. Both are smaller. The two carried Board props change the character silhouette only.
* The smallest carried items are still several pixels long in the inventory's Play strip. At this scale I recognise the whole post more reliably than an individual part. The working end of an assembly can disappear behind its own canopy when viewed from behind.

### Detail audit by stop

[Paired Play crops, made before and after the last scenery pass](plant/) · [Full frames and 16 × 9 grid notes](maps/)

The standard was one identifiable moving part, a visible load path to ground, then a few joints and material changes that survive the Play camera. New grime follows panel runoff and the foot of a wall. Weathered lips catch the sky. The road surface breaks up at its edge and stays quieter in the wheel paths. These use existing texture samples. Low retains native geometry coverage and the lighter material path. The table separates changes from things I only inspected.

|Stop|Building, props and terrain|Motion, effect and decision at Play|Remaining concern|
|---|---|---|---|
|Deadwater Pass|The bore beam needed an identifiable top face. A bolted repair strap and witness marks now move with it. Checked the tank yard and sandstone rim.|The rotor changes speed in gusts. The buoy rolls behind the swell. Cover both visits to the crossing and leave room for recovery.|Two busy approaches can occupy the same few pixels.|
|Limekiln Cut|Moved the shed and sign away from the shoulder and pit. Existing saves can relocate affected posts. Added jacket joints against the pale quarry face.|The conveyor used to lose its load at the lip. An early correction lifted stones off the belt and failed the test. The carrier now stays seated and the outgoing stone drops into the kiln. Watch both grades before the merge.|The top approach is tight against the forecast.|
|Salt Exchange|The cab roof lacked a seam. Its hatch now travels with the carriage. Checked rails, pale shoulders, causeway and pit.|Fixed the parked hook's changing cable length. Weigh the value of banking a wreck against keeping a jam.|Pale vehicles lose their top edge on salt.|
|Low Tide Works|Checked the intake guard, separate pipe run, flyover footings and wet quay. Added an inspection mark to the rotating cap.|The blades run independently of the fixed guard. Flooded pockets still give Tenders a way past a queue. Save the pump for the threatened bank.|The high deck hides a short stretch below it.|
|Ropewalk|Checked paired rails, landing, capstan base and cut banks. The working drum has separate keepers and an inspection stripe.|The drum snapped back at the end of the 0.86 s recovery. It now completes one turn before release. Cover traffic before and after transfer.|The projected wing can mask the landing.|
|Rag mill|The receiving gate was too low for the carrier. Raised its canopy and checked the actual carrier envelope. Repaired the roof vent and separated dye-stained dust from desert sand.|The blinds eased poorly. Cloth, hem, weight and roller now use a single eased travel value. Watch which return is screened.|A closed blind can cover a post's lower fittings.|
|The thaw line|Flue collars and fixings interrupt the tall columns. Checked tapered ladder supports, scattered snow, yard and ice edge.|Fans coast when steam switches ponds and stop on pause. Choose which approach to expose before the Service van stops.|Steam can hide part of the pond and visually merge at the road edge.|
|Dry Dock 12|Added wear shoes to the cradle and marked the brake drum. Checked lift guides, fence ends and quay fenders.|The cradle follows the load through descent, hold and return. Save the brake for a secured load. The diesel alarm remains separate from a manual spend.|The workshop can cover part of the pit from the low side.|

### Detail audit by category

|Category|Inspection and correction|Limit of evidence|
|---|---|---|
|People and posts|21 jobs, issue and both final branches in four views. Repositioned the lamp station, riser hand, saw operator, scale fitter, Line gang and sorter. Gave separate landings and job-specific headgear to the working poses.|The same shoulder and elbow rig is visible in several jobs.|
|Fleet and aircraft|30 entries. Six silhouettes changed, climate paint now follows district, and the new lookout poses clear the rail. Checked the airborne shadows, recovery line, wheel travel and suspension in the motion suite.|Most visibly distinct changes are on the outside riders. Covered occupants are simpler.|
|Working plant|Checked pause, winding, rolling, transfer, lift travel, sight screens and changes in load. The new machinery suite ran 141 checks. The regional fittings suite ran 1,536.|Closed gates are fixed boundaries. A powered drive moves when engaged. A distant stand-in motor or sealed pump can still have no independently animated parts.|
|Signals and effects|Checked the 21 release triptychs, including both final refits. The physical-effects test still looked for the old overlay. It now samples the links, raised load, slack, withdrawal and clearing across presets. All 590 checks passed.|Three frames per action are samples. See the [release notes](releases/) for the individual limits.|
|Screen and copy|Checked department icons, forecast, target text, role and tutorial terms. Narrow forecast corrected. The guide and copy suites ran 4,457 and 1,053 checks.|Small cards still require reading the short rule for the two weighing jobs.|

## 2 · Playability

[Split order](nest.mp4) · [Heavy preference](mortar.mp4) · [All 39 first-visit outcomes and ten waves per run](Balance.md)

The clips use controlled traffic on the actual road at Play. They isolate a decision. The map evidence uses complete dispatches. These are scripted first visits with no purchased training. They include deliberate salvage and equipment use. They do not establish how a first-time player will perform.

* In the first minute I look for the entrance, the resource at the gate, the number of waves, the incoming cost per vehicle and the damage a leak causes. Water applies through the mill, heating oil on the thaw line and diesel at the dock. Losing the last unit ends the shift. The existing first-shift practice teaches placement and a recovery.
* A crew card and guide entry use the same short targeting note. The survey preview tests the actual selected footprint. Manual orders still work. The strip responds to a crossing, independent of aim orders.
* The default tracks fast light traffic, heavy loads, exposed riders, damaged cabs or the appropriate regional threat by job. It breaks otherwise equal choices by loss at the gate, then progress. The nest can share a lone target. With several targets it spreads its first passes and checks remaining health after committed damage. A delayed impact is a prediction. A shunt can change who is there when it lands.
* The middle of the Pass now puts more strain on an unrefitted first post. Limekiln gives the grades more separation on Drought. The dock opens more space between early slings and asks for the next fitting before the late ferry. Depot repair opens on wave five with 80, 125 and 180 scrap as the three base prices.
* On Standard the lowest finish moved from 3 to 8. On Drought it moved from 2 to 4. Average Standard scrap at the end of waves 2–8 fell from 192.5 to 106.7. Lower deck still reaches wave six untouched on Standard. Empty return at Ropewalk can reach wave eight untouched. Those orders feel easier than a blind first visit.
* Ropewalk has twelve marked sites. The old grid script stopped hiring after wave six. It then showed 793 scrap while build sites remained open. Removing the cutoff and letting the script spend through the wave brought the new live capture down to 9 scrap. Expansion and refits already fit on the existing road. I left its footprint and prices alone.

## 3 · Physical checks

[Grid and timing evidence](maps/) · [Release evidence](releases/) · [Recovery and dual-service checks](lines/)

The automated test samples the actual moving mesh triangles every 40 ms through the bench cycle. It checks issue, both intermediate refits and both final refits for every job. The 105 configurations produced 420,936 candidate pairs with no reported crossing. I also repeated all five Long sight poses with the revised bedding. The 63 issue and final poses have a separate 10,776-check motion test. Other runs covered 2,251 attachment and timing checks, 519 built clearances, 293 convoy motion checks and the road effects cases.

The gate ignores self-intersection within a single person, the intended contact with that person's own control or carried load, and non-solid flashes and shadows. It catches crossing surfaces at the sampled poses. It cannot exclude total containment, a collision between samples, arbitrary simultaneous pans and target changes, or loose equipment outside the operator mesh. A four-view inspection still mattered. It caught two floating Night watch desk supports that passed the gate and a clipped top on the Shift bell scale proof.

I checked the four clear quadrants per stop in the existing [logic sets](../logic/) and verified the native files and pairing for the eight sets. The independent Play grid review is recorded in [maps](maps/). Each unmarked PNG there has 120 × 120 pixel cells. I used reduced gridded overview copies for the visual pass. A crowded cell and a hidden rear face still warrant inspection at native size.

## 4 · Consistency

[Union paint and staffing orders](../roster/) · [Colour grouping](Index.png) · [Greyscale grouping](Value.png)

The same cut stencil appears on the post and in the Ledger. The level markings remain on the plate. Short worn bands identify departments from behind. Pale top edges, dark cabs and rusty repair plates keep traffic separate from road and crew.

In colour I read the crew from the facing plate and working part. In greyscale I look for the low net, fan, saw, lamp or cradle. Small refit changes still need closer inspection, particularly at Fit.

### What this review cannot certify

This is my inspection against the four criteria, without a fresh player or a Mac hardware run. The release plates and height references are controlled renders. The campaign grids and Play clips show what survives in the game. The grids span several commits, with [capture notes](maps/) and a final Pass repeat after the second coat. The same silhouette can become unreadable behind a truck or beneath the flyover. I would keep the native files available for the next review. The automated checks below and the targeted suites were run in groups. I have no single end-to-end run of every historical suite at this revision.

### Recheck

Run these from the project root with Godot and a C++17 compiler. The first command fails on a detected crossing. The release player uses dummy catch boards, with no changes to the campaign.

```sh
bash test/survey/check.sh
godot --headless -s test/benchmark_test.gd
godot --headless -s test/play_gap_test.gd
godot --headless -s test/survey/nest_clearance.gd -- --stop=0 --dry --at=9:2439
godot --headless -s test/asphalt_test.gd
godot --headless -s test/frontier/line/convoy_motion_test.gd
godot --headless -s test/survey/traverse.gd
godot --headless -s test/survey/machinery.gd
godot --headless -s test/physical_fx_test.gd
godot --headless -s test/frontier/line/cycle_test.gd
godot --headless -s test/frontier/line/attachment_test.gd
godot --headless -s test/fx_test.gd
godot --resolution 320x180 -s test/frontier/line/cycle_review.gd -- /tmp/union-check --proof
```
