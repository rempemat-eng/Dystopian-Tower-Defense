# The return contracts · regional running stock

The harbour crew guards diesel for the tide pumps. The boiler watch needs heating oil before the freeze. The Runner carries an order in a sealed tube that diverts one drum or boiler charge. The Picker takes stranded freight, and the Bowser takes the bulk order. The quantities and responses stay familiar.

| Job | Fuel berth | Boiler watch | Read on the road |
| --- | --- | --- | --- |
| [Runner](Runner.png) | Capped docket roll, corks on the steering fork, breather above the spray | Felt bar mitts, quilted starter apron and two rear chains | One open fork and a low saddle. Slips past a queue and takes one unit. |
| [Bowser](Bowser.png) | Three exchange drums on separate saddles with a common drain | Cloth jackets, shuttered radiator, insulated return and four chains | The four-axle pump truck crushes abandoned freight and takes three units. |
| [Picker](Picker.png) | Bare lookout deck, dock fenders and a web sling stowed over a stern roller | Side curtain, heated brake hood, four chains and a thaw blanket | A high lookout and a long working boom. Stops to hook, then tows a wreck. Takes two units if it gets through. |

## Reading the photographs

HUD and survey layers, including the road arrows, are hidden. The lower panels are native crops from a 1920 × 1080 frame at Play, 165%, High and Standard tilt. Open the PNG at original size. Each upper pair moves the same camera in for inspection, farther than the normal player zoom. The road, site light, shade, exposure and bearing are common to both columns. The sheet generator checks every pixel of the twelve crops after layout.

The vehicle is staged on the actual Low Tide Works road. Both districts use the same road to make differences in kit easier to judge. There is no new snow scenery in these photographs. The [earlier static studies](study/) used the Pass and an older cast. Reproduce those in a separate checkout of cd1ed03 to avoid overwriting these plates. The six moving variants are ready for review. The campaign still uses the desert bodies.

The clearest change from a distance is the Bowser. Three red drum ends become one jacketed tank. The Picker loses its sun fly at the wharf. The Runner relies heavily on the jacket, fork and document roll. The chain links, pipe collars and mitts become small texture marks at Play. Recognising those details never determines a move. A dark crack in the tarmac lines up with the free hook in the Picker close-ups. It is visible beside the Runner as well. The working tow line appears only once a Picker has a wreck in reach.

## Workshop checks

Every variant fits one ordinary campaign rig, leaving the mesh cache and the next vehicle untouched. The front wheels steer. The chains turn on their own rear wheels, the drivers turn their heads, and the travelling hook can leave the roller behind. The drum rack and the insulated tank use their own support profiles as they tip. Animation, bodywork, joints, wear coordinates and baked occlusion share the same detail tiers as the campaign.

| Job | Length × width in map units | Coast height | Snow height | Exposed crew | Play width |
| --- | --- | --- | --- | --- | --- |
| Runner | 1.200 × 0.487 | 0.612 | 0.612 | 1 | 62 px |
| Bowser | 2.000 × 0.793 | 1.275 | 1.396 | 2 | 111 px |
| Picker | 1.400 × 0.437 | 0.737 | 0.737 | 3 | 67–68 px |

The upper pump truck floor clears its wheel guards. The ladder reaches a stern landing with an opening in the rails. The loose coastal web returns to a cleat below the dock roller. It never attaches to a moving hook. The winter hood is open on the wire side. Three adjustments also apply to the shared desert vehicles.

* The Runner's starter box and its two bands used to swing into the tyre. A narrow central bracket now carries the box over the tread. The saddle ends farther forward.
* Two front tread blocks turned sideways near a vertical tangent. Both now lie across the tyre. A short spray guard keeps the previous forward extent.
* The Picker's front chain brushed the first rear tyre and its spare chain dipped into the tray. A new fastening ahead of the twins and a shorter stern drape clear both.

All 218 regional checks passed, along with 66 checks on the base models. The tests sample the packed shell, rotating tyres, seasonal fittings, impact and suspension limits, joints, pause, graphics quality, falling tanks and bridge headroom. They compare all six footprints with the working campaign slots. These checks cannot certify a gate or road on a future winter map.

**One older fitting remains.** The desert Bowser has a low cab. The inner floor, steps and crossmember enter the wheel envelope behind the mudguards. I could not see a tyre through the door in the [older cab study](../../roll/cabs/Bowser.png) or the [300% road sequence](../../feel/motion/Contact.png). The regular and trial Bowsers keep that cab. Both regional variants raise the floor and narrow the chassis. A hard strike while turning can still bring the tyre shoulder into the guard. These photographs show a normal pass. They cannot rule out brief contact at full compression.

## Reproduce

Godot 4, Blender with NumPy, ReportLab and PyMuPDF are sufficient. The packed models in stock.res already contain the baked shading. Start at the tests for an unmodified checkout.

```sh
out="$(mktemp -d)"
godot --headless -s test/frontier/regions/cast.gd -- "$out" runner bowser picker
blender -b -t 1 --python-exit-code 1 --python test/dry_road/bake.py -- "$out"/*.raw
godot --headless -s test/frontier/regions/pack.gd -- "$out"
godot --headless -s test/dry_road/cab_test.gd
godot --headless -s test/dry_road/runner_test.gd
godot --headless -s test/dry_road/tread_test.gd
godot --headless -s test/frontier/regions/region_test.gd
godot --windowed --resolution 1920x1080 -s test/frontier/regions/proof.gd -- "$out" runner bowser picker
python3 test/frontier/regions/plates.py "$out"
```
