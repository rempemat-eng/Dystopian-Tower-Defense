extends "res://test/frontier/mill/play.gd"
## Native service views. Release the drying screens with the actual local control.
func samples():
	var views:=[[Vector2(20.,5.),"MillCistern"],[Vector2(9.8,10.2),"WashReturn"]]
	if "--blind" in OS.get_cmdline_user_args():views=[]
	for item in views:
		goto(item[0],3.)
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await shot(item[1]+".png",true)
	back=false
	relief=true
	_reset()
	if not g.build(g.map.sites[1],"decant"):
		push_error("No stand installed")
		quit(1)
		return
	for frame in 8:tick(.1)
	goto(g.map.sites[1],3.)
	for frame in ["TurnOpen","TurnClosed"]:
		rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
		await shot(frame+".png",true)
		key(KEY_F)
		for i in 6:tick(.1)
