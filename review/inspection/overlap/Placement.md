# Campaign crew and road clearances

An upgraded deck could clip a warning sign, lamp, fence or building even when the centre of the stock post was on legal ground. This especially affected off-mark purchases near the Cut scales and adit. The placement chalk, refusal text and purchase now use the same local reservations. Existing installations resume at their saved coordinates. If sold, their replacements must pass the new survey.

| Stop | Original samples | Still legal | Road stations | Where the survey changed |
| --- | ---: | ---: | ---: | --- |
| Deadwater Pass | 4,644 | 4,570 | 649 | Fence ends, workshop return and eave, repair apron, rock toes and the projecting edge of the soft-ground sign |
| Limekiln Cut | 4,047 | 3,956 | 1,586 | Adit, conveyor ladder, kiln walk, scale lamp heads, service pipes, rock face and warning panels |
| Salt Exchange | 11 | 11 | 649 | The existing numbered pads cleared the mesh check |
| Low Tide Works | 3,793 | 3,679 | 379 | Service gates, tide staff, landing bollards, raised handrails, signs, penstock corners and fence |

## Method and limits

- I exported the opaque scenery triangles from the live Godot stages and the 50 idle campaign crew configurations, including both branches at tiers two and three. I screened authored sites plus a quarter-metre sample of free build ground, treating a sold starter as absent. The mesh sweep used the largest display scale, 1.12× at Fit and Play. It deliberately included crews whose supply or verge rules might separately disqualify a site.
- I tested actual triangle crossings in three dimensions. The second sweep caught the revised kiln walk, conveyor ladder and penstock fence. No sampled crossing above 35 cm in either sweep remained a legal new purchase. Low ground dressing, contacts below this threshold, moving mechanisms and placements between sample points need separate inspection. An old installation in a newly reserved location can still show its original overlap until sold.
- I checked static scenery vertices, triangle centres and edge midpoints against the nearest sampled road station, including both grades and the Works deck height. No sample fell inside a 91 cm radius from the centreline between 16 cm and 1.63 m above the local surface. This screens the main traffic corridor. Shoulder riding, turning trailers, overhead clearance above that band and tow motion need separate checks.
- The ordered dry, strip and pressure survey marks stayed identical across the four stops. The counts above measure the sampled ground before and after the fixes, not a change to the number of recommended sites.

Run `godot --headless -s test/placement_overlap_test.gd` from the project root. Its 297 assertions cover individual contact sites, refusal before payment, continued access to marked sites, all scripted campaign shop orders with funding supplied, and an on-disk checkpoint restored and sold. The mesh sweep was a one-time inspection. The automated test pins representative contacts and exercises the shop and save paths without replaying combat.
