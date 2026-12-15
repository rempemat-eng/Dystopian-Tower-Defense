extends "res://test/frontier/thaw/play.gd"
## Native scenery inspection in the first build phase, before crew placement.
func samples():
	lens.tilt(0,true)
	for view in [["Rack",Vector2(21.,-.4),2.3],["Glass",Vector2(22.,-2.),3.],["Heat",Vector2(22.,5.24),3.],["Valve",Vector2(7.,-4.45),3.]]:
		goto(view[1],view[2])
		tick(0.)
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await shot(view[0]+".png",true)
