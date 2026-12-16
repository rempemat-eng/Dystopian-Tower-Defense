# Motion review · Main 06

Extract the review ZIP and open [Review.html](Review.html) locally in a browser. Keep the **anim** and **roster** folders together. Pick a recording, click a cue, then step with the arrow keys or the −1 and +1 buttons. Space plays and pauses. Frame numbers start at zero. **100% pixels** uses the source dimensions and the display pixel ratio. Scroll to compare the three columns on a smaller screen.

## Play

Each silent MP4 covers 32 consecutive frames at 15 fps. These are campaign runs at 35°, Play 165%, native 1920 × 1080. The clock advances four simulation ticks per frame. The driver hands over at the corresponding [grid](../logic/) tick. No extra traffic, interpolation or post-sharpening.

|Stop|Dispatch and first tick|What to follow|
|---|---|---|
|[Salt Exchange](maps/salt.mp4)|8 · 3489|Watch the queue split at the railway, then follow the turn at the east pan.|
|[Ropewalk](maps/canal.mp4)|10 · 1866|Count the axles coming off the moving table. Watch the couplers, wheels and the crossing stop.|
|[Low Tide Works](maps/coast.mp4)|9 · 3978|Follow traffic from the quay to the flooded bank and across the span.|
|[Deadwater Pass](maps/deadwater.mp4)|9 · 3141|Follow the turns and braking at the approach to the junction.|
|[Rag mill](maps/mill.mp4)|10 · 2823|Follow the drays, the basket and the press at the merge.|
|[Limekiln Cut](maps/limekiln.mp4)|10 · 4212|Watch the shoulder and the final machine on the grade.|
|[Dry Dock 12](maps/dock.mp4)|10 · 1320|Follow the raised load near the lift.|
|[The thaw line](maps/thaw.mp4)|10 · 2625|Follow the boiler through the hairpin under fire.|

The [first moving Pass sample](../roster/Road.mp4) predates the articulated searchlight. The [mill repair detail](../branch/polish/Patch.mp4) shows a complete lowering and return.

## Close release checks

Each lane check runs at 25 fps. Left to right, Issue, Q and E. Frame 0 starts at rest. The ivory tick at frame 20 (0.80 s) marks first release. The three columns use the same models, working joints and effects painters as the game. The lane boards are hinged dummies. Their swing is a contact witness, independent of damage. The bench orders a single release and waits for the longest reset. Targets stay still so timing and origin are easy to compare.

The soundtrack uses the isolated game cue at release. Gun nest plays its three Issue voices. On Stovepipe, count 420 ms from launch to impact. The 60 Hz simulation applies the hit on the first tick at or after that delay. In these 25 fps recordings the first sampled impact is frame 31. Later particles at the edge of the shot can travel outside the close camera.

|Post · open the MP4|Pass or fix|Watch at release and on the return|
|---|---|---|
|[Blade crew](crews/blade.mp4)|Fixed|Boom follows the cab, drops, sheds filings on contact and lifts. Check Q’s second disc and E’s bar.|
|[Gun nest](crews/nest.mp4)|Fixed|Each seat sweeps, braces, flashes and settles on a separate clock. Gloves follow the travelling grip.|
|[Ratchet](crews/repeater.mp4)|Pass|Sight turns, carriage checks back, trigger resets. No idle trigger chatter.|
|[Stovepipe](crews/mortar.mp4)|Fixed|Loader braces, lifts the charge in the glove and settles as the carriage rises. Follow the second sound.|
|[Long sight](crews/sight.mp4)|Fixed|Prone shooter follows the post, yields at the shoulder and returns over the bipod.|
|[Pitch pot](crews/pitch.mp4)|Fixed|Masked pourer leans with the arm. Check both wrists as the sweep reverses.|
|[Cloudburst](crews/flak.mp4)|Pass|The head slews, pitches back and seats as the trip resets.|
|[Road comb](crews/comb.mp4)|Pass|Reel takes the strip in and returns it. The trigger moves only on contact.|
|[Line gang](crews/gang.mp4)|Fixed|Watch the lever hand pull through the working stroke and let the arm back.|
|[Mooring post](crews/capstan.mp4)|Fixed|Check the winch hand against the lever as the drum works and settles.|
|[Bottle rack](crews/rack.mp4)|Fixed|The loader moves with the rack and takes up the next load after the kick.|
|[Standpipe](crews/standpipe.mp4)|Fixed|Follow the pressure stroke, the jet at the moving tip and the return to idle.|
|[Tow hook](crews/winch.mp4)|Fixed|Drum turns outward, pays out slack, takes the line in and stops. Also check the separate live Picker and wreck lines on regional roads.|
|[Night watch](crews/watch.mp4)|Fixed|Shutter opens on the mark, sweeps briefly, then shuts. The lamp does not recoil.|
|[Checkweigher](crews/scale.mp4)|Fixed|The balance arm releases and the load returns. Check clearance above the jaw in E.|
|[Shift bell](crews/bell.mp4)|Fixed|The hand draws the cord before the bell settles. The glint marks the called cab.|
|[Stand scale](crews/decant.mp4)|Fixed|Watch the operator and the stroke at the tank, then the release at the board.|
|[Stop block](crews/block.mp4)|Pass|The weighted trip works once, gravel skips at the axle and the flag comes back.|
|[Gritter](crews/grit.mp4)|Pass|Watch the gate hand and the short scatter low at the contact point.|
|[Rag picker](crews/sorter.mp4)|Fixed|The rollers take the load and scraps come off the board. Check headroom at the top of E.|
|[Condenser](crews/condenser.mp4)|Fixed|The guarded fan runs through the pressure stroke. The last vapour drifts after release.|

## Vehicle checks

“Pass” covers the named check at the sampled pose or in the linked road section. “Fixed” flags a changed rig, attachment, effect or capture. The [acceleration clip](../roster/Acceleration.mp4) compares all three changes of stance. Parked [close and Play plates](../roster/) cover all 30. The eight live excerpts are short and do not include every special state.

|Haul Board job|Result|Check|
|---|---|---|
|Runner|Fixed|Rear tyre circumference, saddle pitch and return from lean.|
|Buggy|Fixed|Raked cage, rear hub, outside rider and brake lid travel.|
|Bowser|Pass|Tank moves with the springs. Look along the straps on braking.|
|Picker|Fixed|Hook and tow lines persist on regional roads and in Clear.|
|Toll collector|Fixed|The lit search head and watcher turn on the hatch bearing.|
|Glider|Fixed|Check bank and offset shadow. The flight path leaves no road dust.|
|Auger|Pass|Drill follows travel, then the rig sinks at the marked stretch.|
|Lime tipper|Pass|The bed pitches with travel and dust follows the truck.|
|Breaker|Fixed|Rear hubs stay grounded as the front buffers load.|
|Kiln rake|Pass|Compare the rake action with the chalk on both grades.|
|Recovery flatbed|Pass|The ramp travels with the rear bed during recovery.|
|Road boss|Pass|Saloon body settles on the axles in a queue.|
|Rail jack|Pass|The hoist remains on its chassis during the lift.|
|Amphibious tender|Pass|Compare the bank departure, platform and return at the span.|
|Pontoon van|Pass|Look along the float mounts as the cab turns.|
|Gate tug|Pass|Watch the load at the tide warning and during the surge.|
|Chain tractor|Pass|The two carts track the bend separately at the table.|
|Pinch cab|Fixed|Side rider travels with the step across the crossing.|
|Skin cart|Pass|Check the cargo on the turn into a queue.|
|Lock dredger|Pass|Check the low attachment at the transfer stop.|
|Covered dray|Fixed|The folded hood stays on its own open cab.|
|Patch balloon|Fixed|The fitter lowers from the basket to the tank and returns. No wheel dust.|
|Felt carrier|Fixed|Check the two rolls against the new bonnet on the bend.|
|Felt press|Fixed|Watch the raised cab, rider, rollers and stack assembly.|
|Sling carrier|Pass|The suspended load clears the truck on landing.|
|Last Draw|Pass|Inspect both pivots and the detached load on the road.|
|Floating workshop|Pass|The raised load follows the ferry stop.|
|Service van|Fixed|Winter cab and hose bank stay together under pitch.|
|Ice runner|Pass|Look for the skid contact and spray on acceleration.|
|Travelling boiler|Pass|Compare the high stack and watch position on the south bend.|

## Reproduction and limits

Use a windowed Godot 4.7.2 session and FFmpeg. Pass one or more job IDs after the output directory to record a subset.

```
godot --resolution 320x180 --audio-driver Dummy -s test/frontier/line/cycle_review.gd -- /tmp/dust-motion
python3 tools/encode_motion.py /tmp/dust-motion review/anim/crews
```

The cycle test exercises 63 variants. Attachment tests cover origins, timings and moving anchors. The convoy test samples each model at rest, on acceleration, on damage, during pause and after braking. A pose test cannot detect every possible intersection in traffic. The lane plates show the production impact effects and a mechanical contact witness. They have no health pool or floating damage numbers. Use the Play clips for actual targets and the timing tests for damage. The Play clips use the revised cabs and crew poses. The Pass, Cut and mill takes predate the last small wheel-arch and brace adjustments. The [road test](../roster/Acceleration.mp4) shows the final clearances. The current snow take includes the chained Runner kit.


## Frame notes · 1.4.2

|Take|Frames to compare|What changed|
|---|---|---|
|Blade crew|16, 20, 23, 31|Nested sleeves and travelling guides support the boom. Look for the tooth marks passing the guard, the filings at contact and the full return of the E bar.|
|Stovepipe|16, 20, 26, 31|Removed the loose red dial. Watch the carriage move, the release flash and broken smoke ring, the dark projectile at 26 and the first impact at 31.|
|Long sight|16, 20, 23, 31|The prone operator stays behind the bags. The dark, shorter silhouette sits on a support. The recovery hand now travels close to the stock under the awning.|
|Gun nest|20, 23, 25|The three Issue releases are 84 ms apart. These are the first frames on or after those releases at 25 fps.|
|Convoy|0, 15, 32, 65|Look for the changing rear tyre speed, exhaust pulse, the outside rider and settling on the front springs.|

The most visible remaining compromise is scale. At Play the operator's posture and the motion of the machine are clearer than the hands. The stacked covers and short hand travel are easier to inspect at close scale. The impact tick is exact in the simulation. Recorded video samples it at 40 ms intervals on the bench and about 67 ms on the road.

Run `python3 tools/check_motion.py` from the project root. It checks the index, file dimensions, frame counts, release audio, motion above the lane in all three columns and duplicate frames in each Play sequence. It cannot decide whether a grip or a cable looks right.
