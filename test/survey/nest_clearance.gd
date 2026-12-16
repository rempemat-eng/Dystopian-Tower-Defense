extends "res://test/survey/orders.gd"
## Use exactly the clip's starting positions, production armatures and 20 Hz camera.
## Test the overhead hull of every visible solid on the two vehicles at Play.
const SKIP=["StackHeat","Contact","Shadow","Underside","Fall"]

func footprint(rig:Node3D)->PackedVector2Array:
	var points:=PackedVector2Array()
	var world:Transform3D=app.rigs.world.global_transform.affine_inverse()
	for skin:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		if not skin.mesh or not skin.is_visible_in_tree() or skin.name in SKIP:continue
		var pose:=world*skin.global_transform
		for i in skin.mesh.get_surface_count():
			var vertices:PackedVector3Array=skin.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			for v in pose*vertices:points.append(Vector2(v.x,v.z))
	return Geometry2D.convex_hull(points)

func nearest(a:PackedVector2Array,b:PackedVector2Array)->PackedVector2Array:
	var pair:=PackedVector2Array()
	var least:=INF
	for i in a.size()-1:
		for j in b.size()-1:
			var p:=Geometry2D.get_closest_points_between_segments(a[i],a[i+1],b[j],b[j+1])
			var ds:=p[0].distance_squared_to(p[1])
			if ds<least:
				least=ds
				pair=p
	return pair

func record(_live:Dictionary,path:String):
	var targets:=arrange("nest")
	if not targets:return
	for i in 2:app._process(0.)
	var runner:int=targets.find_key("bike")
	var bowser:int=targets.find_key("hauler")
	var frames:=[]
	for frame in 19:
		app._process(.05)
		if frame<12:continue
		var a:=footprint(app.rigs.instances[runner])
		var b:=footprint(app.rigs.instances[bowser])
		if a.size()<4 or b.size()<4 or Geometry2D.is_point_in_polygon(a[0],b) or Geometry2D.is_point_in_polygon(b[0],a):
			error("Missing or contained hull at %d"%frame)
			return
		var pair:=nearest(a,b)
		var gap:=pair[0].distance_to(pair[1])
		print("Play ",frame," gap ",gap)
		if gap<.001:
			error("Bike touched Bowser at %d"%frame)
			return
		frames.append([frame,a,b,pair,gap])
	if options.has("--out"):
		DirAccess.make_dir_recursive_absolute(path)
		var file:=FileAccess.open(path.path_join("Runner.svg"),FileAccess.WRITE)
		if not file:
			error("Cannot save projection")
			return
		file.store_string(drawing(frames))
	print("Play hulls: %d checks, 0 failed"%frames.size())

func drawing(frames:Array)->String:
	var svg:='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 388" width="1200" height="388">\n'
	svg+='<rect width="1200" height="388" fill="#222d2f"/><g font-family="monospace" fill="#f3eddc">\n'
	svg+='<text x="24" y="36" font-size="22">MAIN 06    /    GUN NEST    /    OVERHEAD MODEL CLEARANCE</text>\n'
	svg+='<text x="24" y="63" font-size="16"><tspan fill="#f4b573">Runner</tspan>    ·    <tspan fill="#86c6be">Bowser</tspan>    ·    Shortest distance between the moving outlines, in metres</text>\n'
	for i in 3:
		var row:Array=frames[i*3]
		var center:=Vector2(208+i*392,226)
		var box:=Rect2(row[1][0],Vector2.ZERO)
		for hull in [row[1],row[2]]:
			for pt in hull:box=box.expand(pt)
		svg+='<rect x="%d" y="86" width="376" height="244" fill="#131f21"/>'%int(center.x-188)
		svg+='<text x="%d" y="114" font-size="16">FRAME %02d    /    %.3f m</text>\n'%[int(center.x-171),row[0],row[4]]
		for k in [1,2,3]:
			var points:=PackedStringArray()
			for p in row[k]:
				var screen:Vector2=(p-box.get_center())*82.+center
				points.append("%.2f,%.2f"%[screen.x,screen.y])
			if k==3:svg+='<polyline stroke="#fbefd1" stroke-width="3" points="%s"/>\n'%" ".join(points)
			else:svg+='<polygon stroke="%s" fill="%s" points="%s"/>\n'%["#f4b573" if k==1 else "#86c6be","#955831" if k==1 else "#3b7774"," ".join(points)]
	svg+='<path d="M24 358h82" stroke="#f3eddc" stroke-width="3"/><text x="122" y="363" font-size="16">1 m    /    Shared scale, vehicle mesh hulls at Play. No shadows or exhaust.</text></g></svg>\n'
	return svg
