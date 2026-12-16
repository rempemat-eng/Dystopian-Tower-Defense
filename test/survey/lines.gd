extends "res://test/survey/orders.gd"
## Right of way on the Pass. One Bowser in hand, one overturned on the
## approach. Exercise the real dual drum, salvage price and shared rig pool.
func record(_live:Dictionary,path:String):
	DirAccess.make_dir_recursive_absolute(path)
	app.new_run(false,[0,1,0])
	app.overlay.hide()
	app.navigation.hide()
	var g=app.game
	g.towers.clear()
	g._place(g.map.sites[2],"winch")
	var t=g.towers[0]
	g.scrap=1000
	if not g.upgrade(t.id,1) or not g.upgrade(t.id,1):error("Missing refit")
	if not t.reel:g.toggle_reel(t.id)
	g.start_wave()
	g._spawn_in=100.
	var near:=INF
	var chainage:=0.
	for i in range(1,g.map.road.size()):
		var a:Vector2=g.map.road[i-1]
		var p:=Vector2(t.x,t.z)
		var contact:=Geometry2D.get_closest_point_to_segment(p,a,g.map.road[i])
		var cost:=contact.distance_to(p)
		if cost<near:
			near=cost
			chainage=g.map.distances[i-1]+a.distance_to(contact)
	var w=g._make_enemy(g.convoy.h,1)
	w.distance=chainage-1.36
	g._position(w)
	g._kill(w)
	var e=g._make_enemy(g.convoy.h,1000)
	e.distance=chainage+1.05
	g._position(e)
	g._shoot(t)
	for i in 95:g._reel()
	app.clock=3.
	var centre:=Vector2(t.x+e.x+w.x,t.z+e.z+w.z)/3.
	for view in ["Play","Close"]:
		app.surveyor.goto(centre,1.65 if view=="Play" else 3.)
		for i in 12:app.surveyor.advance(.15)
		app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
		for i in 3:
			app._process(0.)
			if dry:await process_frame
			else:await RenderingServer.frame_post_draw
		var rig=app.rigs
		print("LIVE ",view," ropes ",rig.lines.spans," winding ",t.winding," latch ",t.latch)
		if rig.lines.spans!=2:error("Missing winch span")
		if not dry:await snapshot(path,view+".png")
