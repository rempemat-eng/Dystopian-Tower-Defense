# Dry Dock 12 and The thaw line · service clearance review

I compared the NW and SE grid captures for [Dry Dock 12](../../logic/dock/) and [The thaw line](../../logic/thaw/) with measurements of the site builders in Godot. Those captures predate these repairs. Both stops keep their roads, pads, heights and wave rules.

## Dry Dock 12

| Area | Finding and repair |
|---|---|
| Ship and quay | A shore bollard intersected the lift brake housing. Another sat inside a derrick foot. Moved both onto the clear strip and tied the mooring lines to the same locations. Added the missing bow pin. |
| Ship access | Guard rails crossed the gangway and pinched the landing at the trestle. Opened both ends and gave the first piles footings where the bridge meets the quay. |
| Ship deck | Three ribs crossed each of the three hatch collars. Split those ribs at the covers, seated the lids and shortened the valve branches clear of the coamings. |
| Derrick | The access ladder went through the drive. It now lands between the drive and cab. Set the boom pivots farther from the windows, seated the mast braces on the housing and led the cable to a winch. |
| Receiving gate | The fuel gauge bit into the tank footing, the fill line crossed a portal foot and the fence had posts inside the columns. Separated these, connected the gauge and raised the hanging spout from 1.845 to 2.26 m. |
| Wash apron | The pump crowded the feed and the return pipes crossed two fence panels. Moved the skid, added the short inlet and dropped the pipes under the fence in marked sleeves. |
| Stores and repair bays | The cable reels sank into their cradles and six drums floated about 22 mm above their pallets. Reset reels and chocks and lowered the drums. Checked parked vehicles, motors, shed edges, the lift and pads against adjacent assemblies. |

## The thaw line

| Area | Finding and repair |
|---|---|
| Oil gate | The fill riser and northern portal upright shared almost the same centre. The riser now stands 0.69 m ahead of the upright. The opposite branch reaches the boiler hall wall. |
| Tank crowns | Ladder rungs ran through the bands and into a continuous railing. Stood the ladders 0.204 m off both shells on brackets, opened the top rails at the landings and seated the hatch caps. |
| Boiler yard | Timber packs cut into the east edge of the repair bay. Moved and strapped them. Routed the motor inlet around the steps to the wall and removed unnecessary timber pipe stands inside machinery. |
| Pump platforms | Both pickups faced west, putting one on the bank. Mirrored the wet ends, moved both pickups clear of the deck, split the return pipes above the sill and cleared the handrails and valve wheels. |
| Return station | The sign intersected the valve bodies and both stems stopped short of their wheel spokes. Bracketed the sign in front of the valves and extended both stems. |

## Verification and limits

A temporary bounds scan included 2,764 dock and 1,047 thaw records after the changes. These include individual blocks, beams and pipes and some aggregate bounds such as motors, roofs and parked vehicles. A record is not a unique asset. I compared neighboring assemblies, checked the dimensions of suspect parts inside the same assembly and tested clearance around build pads. Joined pipework, foundations, supported deck plates and rail joints intentionally meet.

The regression [test](../../../test/frontier/winter_clearance_test.gd) measures actual vertices from the site builders. It checks clearance and contact at the repaired clusters, including both pool intakes and all numbered pads. The regular [dock](../../../test/frontier/dock/gear_test.gd) and [thaw](../../../test/frontier/thaw/inspection.gd) checks cover the moving lift and actors, changing ice and installed crews. All three passed on this revision with 69, 288 and 83 checks respectively.

The scan is a broad check of fixed geometry. A bounding box can include empty space around a sloped stair, cable or round tank. The tests sample service spaces and moving states. They cannot establish continuous collision clearance for every triangle, every animated frame, or every overlapping line of sight.
