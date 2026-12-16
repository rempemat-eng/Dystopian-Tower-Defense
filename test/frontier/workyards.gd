extends SceneTree
const Thaw=preload("res://src/regional/thaw/register.gd")
const Yard=preload("res://src/regional/workyards.gd")
const Mill=preload("res://src/regional/mill/register.gd")
const Canal=preload("res://src/regional/canal/definition.gd")
const Dock=preload("res://src/regional/dock/definition.gd")

func _initialize():
	var failed:=false
	for run in [[Yard.thaw,Thaw.SITES,[Thaw.ROAD]],[Yard.mill,Mill.SITES,[Mill.RETURN,Mill.FREIGHT]],[Yard.canal,Canal.PLOTS,[Canal.EXIT,Canal.APPROACH]],[Yard.dock,Dock.PLOTS,[Dock.TRESTLE,Dock.QUAY,Dock.OUT]]]:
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
	print("4 checks, ",int(failed)," failed")
	quit(int(failed))
