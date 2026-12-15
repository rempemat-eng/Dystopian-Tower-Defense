extends "res://test/frontier/mill/play.gd"
func samples():
	for step in ["Duty","Help","Pause","Watch","Blind","Arrival"]:
		match step:
			"Help":key(KEY_H)
			"Pause":
				key(KEY_H)
				key(KEY_P)
			"Watch":
				key(KEY_P)
				key(KEY_6)
				click(g.map.sites[2])
				tick(.1)
			"Blind":
				key(KEY_Q)
				tick(.1)
			"Arrival":
				key(KEY_SPACE)
				for i in 117:tick(.1)
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await shot(step+".png")
