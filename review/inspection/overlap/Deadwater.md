# Deadwater Pass · equipment and access

[Original valve and repairs](../crossing/) · [New pumpyard view](Current/deadwater-Close.png) · [Reservoir landing](Current/reservoir-Close.png) · [Regression tests](../../../test/pass_fittings_test.gd)

| Place | Problem | Repair |
|---|---|---|
| Sand filters and west tanks | Both inherited a drive sized for an open skid. The handwheel entered the left vessel and the motor entered the right. | Moved the 40 cm wheel to the aisle, sized the drives for the gap and connected the discharge. Opened the west fence onto the grate. |
| Road to the reservoir | The overhead conductors sagged into traffic. Power poles obscured the pump and two service drops entered roofs. | Buried the crossing, marked its ends, kept the junction boxes and set the service drops below the rooflines. |
| Wind pump | Rotating sails swept through the ladder and service deck. | Put the rotor forward on an extended shaft with its bearing. |
| Beam lift | The counterweights swept into the drive housing. The bottom of the bridle grazed the rail. | Separated the crank, links, motor and gearbox. Shortened the bridle and retained the connection to the moving rod. |
| Both kilns | The straight flue bench occupied the rear of the insulated pot. Two exposed feeds rose past the ports. | Sat each chimney on a separate plinth with a shallow return behind the pot. Seated the feed elbows in the near face. |
| Loading shed | The surface supply passed through the unloading wall and barrel storage. The roof lacked contact with the framing. | Took the branch under the loading bay and brought it up at the outlet and meter. Added bearing timbers and steel above the posts. |
| Reservoir tank | The rail closed off the climb. Even after opening it, the meter was too close to the rungs. The intake ran up through the deck. | Moved the ladder, foot, grips and opening to the west quarter. The riser passes outside the rim with a short plugged cleanout. |
| Workshop and parked stock | Fence wires entered the skirt and awning. Upright seedheads came through stored drums. | Set the return fence outside both surfaces and kept the ground cover low beneath the stock. |

## How to repeat the checks

Run `godot --headless -s test/pass_fittings_test.gd` from the project root. It tests the emitted meshes at 48 angles each for the wind pump and beam lift. It checks intersecting bounds for all 17 registered scenery entries plus the receiving stand. Where bounds meet, it tests edges against faces in both directions. The attached parts may meet at the drive pins, shaft, rod and water outlet.

The depot, receiving stand, workshop, wreck and both kilns also get edge checks against the static surface above 14 cm. The test probes all nine ladder rungs, the opening through the rim and the working space in front of the ladder. It checks both flue supports against the vat. Other tests cover the fence, service feeds, tank walls and legal crew sites.

These checks do not establish that every pair of faces inside a single batched object is clear. A fully enclosed element can have no edge crossings, and a short clash can occur between motion samples. The frames show the equipment at rest.
