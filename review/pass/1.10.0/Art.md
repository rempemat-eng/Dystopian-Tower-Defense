# Stops 13–16 · Working plant and clearances

Every pair shows an earlier build on the left and the revised build on the right. The images use the same rectangular crops from native 1920 × 1080 game frames. There is no resampling. These are opening-wave views of the changed areas. The [orders](Balance.md) give the pressure tests on the complete routes.

### 13 · Filter beds

[Bridge approach and water tank · Fit](comparisons/13-beds.png)

The old lane ended in bare concrete. The new branch crosses a green settling channel and feeds the wash tank. The final Rail jack swept 0.163 m into the plinth. The tank and its reserved ground moved 0.452 m east. The access ladder now runs up the east face, with the first rung clear of the intake. A bike passing on the shoulder had only 0.019 m to the bridge side. Both parapets moved out by 0.109 m.

The check in `test/season/beds_motion.gd` swept 15,264 traffic poses across eight ground types. Minimum clearance was 0.289 m at the tank, 0.128 m at the parapet and 0.539 m at the valve. Over 95 seconds both rake arms made full opposing turns. Their wheels stayed on their seats and the teeth cleared the settling floor by 9 mm. The tightest road margin is the passing bike. The backwash changes which apron can release wrecks, with the sound tied to the change of bank.

### 14 · Snow gallery

The upper turnout clears the plough fleet for an avalanche roof built over the middle traverse. Guard the roof mouths and the exposed return to the oil tank. The train's two plough plates stop unassisted Gun nest fire. The Bore gun can break them and cover several vehicles along a straight. Upper banks close on odd waves and lower banks on even waves, except for the Travelling boiler escort, which clears the upper turn. On **Lower works**, the upper return yard cannot take a post.

| Inspection | Result |
|---|---|
| First gameplay survey | Suppressing everything before the roof made the last third too quiet. Reworked orders use the second portal, long-range fire down the valley or a blade trap with anti-air cover. |
| Live 1× mechanic | W2 starts its lower closure at 37.5 seconds, W5 its upper closure at 14.3 seconds. Both held two riders in 10.5 seconds. A rider already outside can finish passing. |
| Motion | 7,008 sampled poses of the Clearing train, Cornice, Service van and Travelling boiler. Minimum margins 0.407 m to the overhead beam, 0.665 m to a gallery support, 0.287 m extra hardstanding at the blade. Closest observed post centre 1.146 m. |
| Corrections | The cutter swept 1.424 m from road centre. Widened the compacted outside edge of both bends, kept posts out of the curve and pulled snow piles clear of passing bikes. The nearest tested bank now starts 1.375 m out. |
| Material and use | Replaced the white edge ribbon with dirty blue slush. The rock-cut ledges carry wind-pruned spruce. Changed loose racks to oil skids, wire winches and stacks of plough knives. Added a west access cabinet and ladder to the braced steel snow shed. |
| Animation and sound | Heating fans, live steam over the two flues, opening damper, runners throwing snow, auger and track links. Pilot lamps follow the plough's chute before the cascade, and a scrape and steam rush mark the two events. |
| Limitations | The frame grid and section of covered roof can briefly occlude a cab in the steepest view. In Standard the open valley side and projected gauges keep it trackable. A hull sweep samples each pose and tests the travel envelope. It does not certify every vertex of articulated exhaust or particle effects. |

[Plough bank and skid winch · Play](comparisons/14-roof.png) · [West access · Play](comparisons/14-service.png)

Both captures use the same order with 14 vehicles and 12 scrap, about 22 seconds into the first wave. The cabs moved a fraction between frames. The new directional shadow meshes follow the same joints and damage creases. Fine tread or seam shadows may differ by a texel. Camera-facing geometry is unchanged. See the [bake notes](../../../tools/powder/README.md).

### 15 · Kilometre zero

[Spring plinth · Play](comparisons/15-spring.png) · [West approach · Play](comparisons/15-lamp.png)

Three approaches converge in a red canyon. The lamp turns to a new approach every five seconds, with one locked approach in Challenge. Previously the projected beam and post plates could stay at the old screen position after a frozen camera jump. The air layer now redraws on that jump. The same 5.8-second frame shows the corrected projection, service approach, working lamps and rinse yard.

The longest noses reached 0.715 m into the spring plinth just before leaving play. The tank and its footing moved 1.2 m back onto the apron. The repeat sweep across 4,131 poses left 0.480 m clear. We also checked 1,360 moving approach cases. Nine removable skids sit at least 1.67 m off the road centre and 1.35 m from the surveyed post sites.

### 16 · Tap street

[Street lamps and aqueduct · Fit](comparisons/16-block.png) · [Reservoir kiosk · Play](comparisons/16-depot.png)

The 24-second frames show the service runs beside the aqueduct, supported street lights and WATER stencil moved clear of the kiosk. The stopcock opens both outlets when a dispatch starts. The gauge falls on a loss and the street lights pulse together.

The Manifold truck lines up over sockets on its own avenue, slides out two hose couplings and lifts the sockets. Tow hook can interrupt the 2.2-second connection. The hose retracts before departure. The west Patch balloon repairs from the air. Head of line follows four hinge pins. A broken joint releases the next east escort early, with fallback departures at five and ten seconds. The 42 rule checks cover the connection and reserve. Testing both avenues and the articulated stages over 3,330 poses left a minimum 0.361 m clearance.

The earlier [action films](Actions/) show one more obstruction. The bath roof could hide the tab on the third-tier crew at site 8. The bath has moved and the Tap street clearance test now checks roof clearance at that site. The articulated sweep still passes at the same minimum margin.

### Shared checks and limits

The moving survey through 198 crew fittings sampled 26,464 poses, checking 3,349,074 operator pairs and 545,039 fitting pairs. The Bore gun also ran through all nine steps under live transforms. No contact was rejected in that pass. The repeated gun and saw parts were compared at 4,368 joint poses over 24 setups. A two-nest and chain-saw study dropped from 324 to 140 calls with all 199,768 primitives retained. The Filter beds opening Fit, Play and clear frames matched pixel for pixel across that batching change.

These checks cover the stated poses, traffic hulls and camera frames. A thin exhaust, moving cable or particle between samples can still need visual review. The gallery roof in Overhead and the narrow bike margin on the bridge are the two places to watch in motion. The Mac hardware test is still due at 2.0.
