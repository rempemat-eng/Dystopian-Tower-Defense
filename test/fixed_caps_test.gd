extends SceneTree
## Static solids are seen from above by the eye and by the directional light.
## Ray tests supplement the exact retained-triangle comparison, including the
## reversed construction order that places the upper cap in the first ring.
const Batch=preload("res://src/quarry_mesh.gd")
const Map=preload("res://src/map.gd")
var checks:=0
var failed:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func shape(a:Vector3,b:Vector3,pipe:bool,fixed:=false)->Batch:
	var batch:=Batch.new()
	if fixed:batch.fixed_upright=true
	if pipe:batch.pipe(a,b,.31,Color("586973"),11,.17)
	else:batch.beam(a,b,.22,.46,Color("703119"))
	return batch

func shielded(p:Vector3,d:Vector3,verts:PackedVector3Array)->bool:
	for k in range(0,verts.size(),3):
		if Geometry3D.ray_intersects_triangle(p,d,verts[k],verts[k+1],verts[k+2])!=null:
			return true
	return false

func compare(a:Vector3,b:Vector3,pipe:bool,vertical:bool):
	var closed:=shape(a,b,pipe)
	var fixed:=shape(a,b,pipe,true)
	var floor_y:=minf(a.y,b.y)
	var n:=0
	var skipped:=0
	var retained:=true
	var hidden:=true
	var v:=closed.verts
	var views:=[Vector3.UP,Vector3(-19.,12.5,9.4).normalized(),Vector3(-20.,.01,-3.).normalized()]
	for pitch in Map.TILTS:views.append(Vector3(0,sin(pitch),cos(pitch)))
	for i in range(0,v.size(),3):
		if vertical and v[i].y==floor_y and v[i+1].y==floor_y and v[i+2].y==floor_y:
			skipped+=1
			var p:=v[i]*.32+v[i+1]*.27+v[i+2]*.41
			for view in views:
				if not shielded(p,view,fixed.verts):hidden=false
			continue
		for j in 3:
			if n>=fixed.verts.size() or v[i+j]!=fixed.verts[n] or closed.normals[i+j]!=fixed.normals[n] or closed.colors[i+j]!=fixed.colors[n]:
				retained=false
			n+=1
	var title:="%s from %s to %s"%["Pipe" if pipe else "Beam",a,b]
	check(not closed.fixed_upright and closed.verts.size()==(120 if pipe else 36),title+" default batch remains closed")
	check(retained and n==fixed.verts.size(),title+" every exposed vertex, normal and colour stays in order")
	check(skipped==((9 if pipe else 2) if vertical else 0),title+" only the horizontal foot is removed")
	check(hidden,title+" retained shell shields every discarded triangle from above")

func _initialize():
	quit(1)
	var origin:=Vector3(1.,-.12,2.)
	for pipe in [true,false]:
		for offset:Vector3 in [Vector3.UP*2.,Vector3.RIGHT,Vector3(.32,1.,.12),Vector3(.000001,1.,0.),Vector3(0.,1.,.000001)]:
			var vertical:=offset.x==0. and offset.z==0.
			compare(origin,origin+offset,pipe,vertical)
			compare(origin+offset,origin,pipe,vertical)
	print("Fixed caps: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
