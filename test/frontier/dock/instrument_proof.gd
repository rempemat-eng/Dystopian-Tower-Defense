extends "res://test/frontier/dock/play.gd"
## Native scenery inspection in the first build phase, before crew placement.
func samples():
	lens.tilt(0,true)
	for view in [["Diesel",Vector2(20.,-4.),3.],["Intake",Vector2(23.,4.),3.],["Quay",Vector2(12.,7.),3.]]:
		goto(view[1],view[2])
		tick(0.)
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await shot(view[0]+".png",true)
