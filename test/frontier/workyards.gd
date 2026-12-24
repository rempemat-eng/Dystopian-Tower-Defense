extends SceneTree
const Thaw=preload("res://src/regional/thaw/register.gd")
const Yard=preload("res://src/regional/workyards.gd")
const Mill=preload("res://src/regional/mill/register.gd")
const Canal=preload("res://src/regional/canal/definition.gd")
const Dock=preload("res://src/regional/dock/definition.gd")

func _initialize():
	var failed:=false
	var samples:=4
	for run in [
		[Yard.thaw,Thaw.SITES,[Thaw.ROAD],Thaw],
		[Yard.mill,Mill.SITES,[Mill.RETURN,Mill.FREIGHT],Mill],
		[Yard.canal,Canal.PLOTS,[Canal.EXIT,Canal.APPROACH],Canal],
		[Yard.dock,Dock.PLOTS,[Dock.TRESTLE,Dock.QUAY,Dock.OUT],Dock]]:
		var b:=Yard.B.new()
		run[0].call(b)
		var lane:=INF
		var pad:=INF
		var point:=Vector2.ZERO
		var plot:=Vector2.ZERO
		var seen:={}
		for v in b.verts:
			var q:=Vector2(v.x,v.z)
			if seen.has(q):continue
			seen[q]=true
			for path in run[2]:
				for j in range(1,path.size()):
					var d:=q.distance_to(Geometry2D.get_closest_point_to_segment(q,path[j-1],path[j]))
					if d<lane:
						lane=d
						point=q
			for site in run[1]:
				var d:=q.distance_to(site)
				if d<pad:
					pad=d
					plot=q
		print(run[0].get_method()," nearest lane ",lane," at ",point," pad ",pad," at ",plot)
		if seen.is_empty() or lane<1.43 or pad<1.18:failed=true
		# Draw as individual loads exactly as a live map does. Registered
		# plots must keep their neighbours. A custom placement in the same
		# footprint moves the load away until the player sells that crew.
		# Junction fillets read the third road and the dressing reads the
		# district. Use the same complete definition as the live yard.
		var site:=preload("res://src/regional/site.gd").new(run[3].make().map)
		site._yard_stock(Yard.B.new(),run[0])
		var registered:=[]
		for p in run[1]:registered.append({"x":p.x,"z":p.y})
		if site._skids.is_empty():failed=true
		for slot in site._skids:
			var center:Vector2=slot[1].get_center()
			site._clear_stock(registered)
			if not slot[0].visible:
				print("Plot obstructs ",run[0].get_method()," load at ",center)
				failed=true
			site._clear_stock([{"x":center.x,"z":center.y}])
			if slot[0].visible:failed=true
			site._clear_stock([])
			if not slot[0].visible:failed=true
			samples+=3
		site.free()
	print("Working yards: ",samples," checks, ",int(failed)," failed")
	quit(int(failed))
