# Main 06 · field review

[Busy crossing before](../logic/deadwater/NW-HUD.png) · [Busy crossing after](maps/Pass-final.png) · [Earlier paired Play crop](../play/Deadwater.png) · [Cable investigation](lines/) · [Map checks](maps/) · [Balance ledger](Balance.md)

The silhouettes and the crew colours help most when the camera is moving. The toughest remaining read is the group around a stopped heavy vehicle. The most important logic fix is at the recovery post. Its intermediate refit could begin a second job in the last 0.2 seconds of a hold.

**Review verdict.** The scripted campaign is playable across all three modes. I would still flag crowd separation, the two weighing silhouettes and performance for human review. I cannot sign off real-time frame pacing here. The [Medium samples](maps/) on this shared Linux software renderer averaged 4,771 to 47,897 ms per frame. That is a failure on this host. There is no new result from the target Mac. A fast offline render or a clip encoded at 25 fps would tell us nothing about that machine.

[Latest equipment sheet](Weapons.png) · [Long sight in motion](Turn.mp4) · [All eight plant comparisons](plant/) · [All 21 releases](releases/) · [Family silhouettes](Value.png)

![Blind return, Standard, wave 9 at Play](maps/Pass-final.png)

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
* Seven first-visit runs failed immediately after changing the defaults. I adjusted the spacing of late groups on the grades, salt road and coast and the overlapping health increases at the mill and in snow. I also moved the suggested Low Tide opening after a Tender escaped in the pump lesson. That exercise now passes in all three modes.
* The matrix retains some thin margins. The quarry and two dock orders can finish Drought with just two units. The Salt order finishes Standard with only three. Several lighter orders still leave over 100 scrap. These results show a route through every stop, without proving equal value for every loadout.
* The old four-stop control replays use their original first-in-line choice. The Sun control needed a new site after its clear time fell below the pacing floor. The old timing constraint remains in force. They are separate from the Regional Line campaign results above, which use smart orders.

## 3 · Physical checks

[Grid and timing evidence](maps/) · [Release evidence](releases/) · [Recovery and dual-service checks](lines/)

The automated test samples the actual moving mesh triangles every 40 ms through the bench cycle. It checks issue, both intermediate refits and both final refits for every job. The 105 configurations produced 394,656 candidate pairs with no reported crossing. I also repeated all five Long sight poses with the revised bedding. The 63 issue and final poses have a separate 10,776-check motion test. Other runs covered 2,251 attachment and timing checks, 519 built clearances, 293 convoy motion checks and the road effects cases.

The gate ignores self-intersection within a single person, the intended contact with that person's own control or carried load, and non-solid flashes and shadows. It catches crossing surfaces at the sampled poses. It cannot exclude total containment, a collision between samples, arbitrary simultaneous pans and target changes, or loose equipment outside the operator mesh. A four-view inspection still mattered. It caught two floating Night watch desk supports that passed the gate and a clipped top on the Shift bell scale proof.

I checked the four clear quadrants per stop in the existing [logic sets](../logic/) and verified the native files and pairing for the eight sets. The independent Play grid review is recorded in [maps](maps/). Each unmarked PNG there has 120 × 120 pixel cells. I used reduced gridded overview copies for the visual pass. A crowded cell and a hidden rear face still warrant inspection at native size.

## 4 · Consistency

[Union paint and staffing orders](../roster/) · [Colour grouping](Index.png) · [Greyscale grouping](Value.png)

The glyph cut is common to the department plate and the Ledger. Refits add vertical marks and training uses cross marks. I kept the approved plate colours and moved most of the other paint to worn sills, trim and short bands. The first repaint covered too much of the body, especially the quarry shields and paired horns. The [comparison](paint/) shows the correction. I also caught a clipped Patch balloon caption at Rag mill. Its narrow forecast uses BALLOON. The card and the guide give the full name.

In colour the department is my quickest cue. In greyscale the saw, lamp, horn pair and fan still read. The two weighing jobs and the smaller road fittings take longer. The taller Ratchet and the low shade over Long sight separate better from above than from the gate side. Scale, work clothing and symbols help distinguish small figures, but the hand poses are legible mainly at close zoom. Some operators still share the same underlying weight transfer. Weathered red and orange also occur on rust and hulls, so hue alone cannot tell the sides apart.

### What this review cannot certify

This is my inspection against the four criteria, without a fresh player or a Mac hardware run. The release plates and height references are controlled renders. The campaign grids and Play clips show what survives in the game. The grids span several commits, with [capture notes](maps/) and a final Pass repeat after the second coat. The same silhouette can become unreadable behind a truck or beneath the flyover. I would keep the native files available for the next review. The automated checks below and the targeted suites were run in groups. I have no single end-to-end run of every historical suite at this revision.

### Recheck

Run these from the project root with Godot and a C++17 compiler. The first command fails on a detected crossing. The release player uses dummy catch boards, with no changes to the campaign.

```sh
bash test/survey/check.sh
godot --headless -s test/survey/traverse.gd
godot --headless -s test/survey/machinery.gd
godot --headless -s test/physical_fx_test.gd
godot --headless -s test/frontier/line/cycle_test.gd
godot --headless -s test/frontier/line/attachment_test.gd
godot --headless -s test/fx_test.gd
godot --resolution 320x180 -s test/frontier/line/cycle_review.gd -- /tmp/union-check --proof
```
