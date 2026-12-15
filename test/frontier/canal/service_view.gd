extends "res://test/frontier/canal/play.gd"
## Native view of the inlet, mechanical glass and exit deck.
func samples():
	goto(Vector2(21.,-4.8),3.)
	rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	await shot("CanalCistern.png",true)
