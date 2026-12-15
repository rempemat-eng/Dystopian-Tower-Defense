# Haul Board • body register

Each draw ticket has two field rebuilds and one priority vehicle. Read **down** each column. The top row is the earlier [marshalling register](../board/README.md). The lower row is the replacement at exactly the same scale, light and heading. The little window beside each name is the actual 165% Play projection on a 1920 × 1080 display. Open the original PNG at 100% to judge it.

The plates use Godot’s Medium materials, a 29° camera and native 4× MSAA. Each before cell is checked byte for byte against the original PNG. These are model comparisons on a shared apron. The separate [road inspection](../logic/README.md) uses actual shift traffic.

| Job | First field rebuild | Second field rebuild | Priority |
|---|---|---|---|
| [01 Runner](01-bike.png) | High docket box behind a stripped fork | Low sample drums and a wash pennant | Last pilot gets the matched lamps |
| [02 Buggy](02-buggy.png) | Crew hand in the bed, cage over the open cab | Salvaged cask, grille and one surviving hood wing | Head escort keeps the closed bonnet |
| [03 Bowser](03-hauler.png) | Engine beside a single seat, three strapped return drums | Whole hose lengths, roof roller and a tram visor | Sealed drinking water |
| [04 Picker](04-scrapper.png) | Two spares over a caged cab, sling basket below the boom | Short open cab and outrigger spares for roadside lifting | Enclosed tool lockers |
| [05 Auger](05-crawler.png) | Fallen-rock hood braced off the tracks | Cut-down cab between two dust filters | Survey cable drums and an enclosed operator |
| [06 Glider](06-kite.png) | Braced tailplane for the ridge run | Folded cloth extension and sealed floats | Dispatch keeps the light single wing |
| [07 Lime tipper](07-tipper.png) | Timber stakes brace a slumped tray | Canted bows hold a patched dust cover | Enclosed cab with intact high sides |
| [08 Recovery flatbed](08-flatbed.png) | Cradle lifts salvage on a short derrick | Donor wheels strapped over the roof and bed | Closed cab with a service lift |
| [09 Tender](09-tender.png) | Gate push knees and a return drum | Salvaged canopy and three tyre fenders for docking | Rescue launch with a working davit |
| [10 Water trike](10-trike.png) | Salvaged handcart with a cloth hood | Transverse drum and external pump | Small gatehouse tank |
| [11 Depot sedan](11-sedan.png) | Gate marshal with exposed engine, spare and bridge rail | Grafted rear roof for the surveying gang | **Chief clerk, column A** |
| [12 Service van](12-van.png) | Open repair bay for travelling tyre fitters | Long pipe sleeves in two cradles | Closed motor pool workshop |
| [13 Crew bus](13-bus.png) | Short cab and open bench cage for the day shift | Rock canopy and spare wheels for quarry passengers | Night coach with its factory roof |
| [14 Road train](14-train.png) | Cradled town tanks and a filling line | Long kiln drum behind a heat screen | Matched tanks and hose lockers |
| [15 Toll collector](15-boss.png) | Scale booth over the exposed pump and side dial | Exposed motor behind salvaged gate beams | Intact long-haul barrier kit |
| [16 Kiln rake](16-rake.png) | Broken brick in a side crib shields the crawler | Chimney sleeve and ash separator over the rear deck | Dry cab and slag screen |
| [17 Rail jack](17-jack.png) | Winding drums fill the cut-away switcher | Track hut and short rail counterweights | Enclosed electrical cabinet |
| [18 Gate tug](18-tug.png) | Salvaged ferry wheelhouse, mast and single fender | Exposed helm, line handler and three tyre fenders | Enclosed flood patrol |

Jobs 10–14 are proposals only. The register has **36 field conversions and 18 priority vehicles**. The condition is a cue to the crew’s supply arrangements, never a hidden health or speed modifier. The next road check includes maximum steering, tailboard travel and recovery. The longer noses, A-frame clearances and loaded springs are especially worth checking where two vehicles queue.

**Reproduce the submitted designs** at [92e8f4b](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/92e8f4b), before importing the corrected bumper clearances. Run `godot --audio-driver Dummy -s test/board/rebuild_proof.gd -- /absolute/output` in an imported source checkout. Pass the sheet numbers 1 through 6 after the path to select a subset. Three calls × 54 checks cover both projections and the source pixels of each previous pose. Use the same command on later builds to inspect production changes against that first register.

### Road clearance

The production fit shortens overhanging bumpers, the Glider tail brace and the Tender's push knees. On the two Buggy rebuilds the drum and cask moved away from the rising brake board. The wheels and cab seats keep their chainage. The shortest straight queue gap in the articulated envelope check is 68 mm including the tipped chalk canopy and braking dive. Steering, motion and tow tests still use the original road widths and gameplay spacing.

The open-motor Collector now measures 2.649 m end to end, down from 2.894. The two Rail jacks measure 2.624 and 2.644 m after moving the stack and rail weights inboard. The Gate tug’s signal cloth now meets its top bar. The five proposed jobs share the production fittings, with no changes to their submitted silhouettes.
