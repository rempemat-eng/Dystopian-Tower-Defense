extends "res://test/survey/gallery.gd"

## Optional full-frame drill report, with the 20 Hz camera capture clock.
## godot --headless -s test/survey/gallery_log.gd -- /tmp/Flash.csv
func _run():
	if OS.get_cmdline_user_args().size()!=1:
		push_error("Pass one output CSV path.")
		quit(2)
		return
	var tree:=Node3D.new()
	root.add_child(tree)
	var file=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	if file==null:
		push_error("Cannot write the firing log.")
		quit(2)
		return
	file.store_line("Frame,Seconds,Side,Gunner,Target at release,Azimuth degrees,Elevation degrees,Aim error degrees,Obstructions")
	for side in 2:
		var take:=scout("nest",side)
		var g=prepare("nest",side)
		var post:Dictionary=g.towers[0]
		for tick in take.start:
			g.step(1./60.)
			g.events.clear()
		var support:=Posts.new()
		var clock:float=take.start/60.+side*30.+2.
		support.sync(tree,g,clock-1.,2)
		support.sync(tree,g,clock,2)
		var body=support.live[post.id]
		meshes(body)
		var locks:={}
		for frame in 80:
			g.step(.05)
			for e in g.events:
				if e.has("seat"):locks[e.seat]=e.target_id
			g.events.clear()
			clock+=.05
			support.sync(tree,g,clock,2)
			for channel in post.hands:
				var i:int=body.station(channel)
				if not body.flashes[i].visible:continue
				var hand:Dictionary=post.chairs[channel]
				var mark:Vector3=body.transform*Rank.raised(hand.released,hand.air_release)
				var barrel:Transform3D=body.tools[i].global_transform
				var aim:=barrel.basis.x.normalized()
				var muzzle:Vector3=barrel*(Vector3.RIGHT*(body.flashes[i].position.x+.004))
				var before:=errors
				trace(body,channel,mark,0,{})
				var f:int=side*80+frame
				file.store_line("%d,%.2f,%s,%d,%d,%.2f,%.2f,%.5f,%d"%[f,f/20.,["L3","R3"][side],i+1,locks[channel],rad_to_deg(atan2(aim.z,aim.x)),rad_to_deg(asin(aim.y)),rad_to_deg(aim.angle_to(muzzle.direction_to(mark))),errors-before])
		support.reset(g)
	file.close()
	tree.free()
	quit(int(errors>0))
