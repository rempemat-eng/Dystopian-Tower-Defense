extends "res://test/survey/all_stages.gd"
## Exercise the actual west and east assemblies, including the freely
## oriented strip shed. The camera looks along -Z at every tilt.
const Tab=preload("res://src/stage_plate.gd")
const Mark=preload("res://src/union_mark.gd")
const Map=preload("res://src/map.gd")
var views:=0
func run():
	root.add_child(rigs)
	root.add_child(yard)
	var total:=0
	for job in Active:
		for spec in STEPS:
			prepare(job,spec[0],spec[1])
			var holder:Node3D=rigs.instances[-t.id] if western else body
			var faces:=get_nodes_in_group(Tab.SILL).filter(func(n):return holder.is_ancestor_of(n) or n==holder)
			require(faces.size()==1,"one active shield")
			if faces.size()==1:exercise_plate(faces[0])
			if western:
				holder.free()
				rigs.instances.clear()
			else:support.reset(g)
			total+=1
	require(total==Active.size()*STEPS.size(),"missing purchase")
	print("Facing shields | %d fittings | %d views | %d failed"%[total,views,errors])
	quit(int(errors>0))

func exercise_plate(face:MeshInstance3D):
	var sill:=face.get_parent() as Node3D
	t.training=3
	Hands.training(sill,t)
	require(face.get_child_count()==1,"one set of training marks")
	var radius:=0.
	for p:Vector3 in face.mesh.get_faces():radius=maxf(radius,Vector2(p.x,p.z).length())
	require(face.mesh.get_aabb().end.y<.21,"casting above step")
	require(radius<1.07,"casting radius "+str(radius))
	for step in (12 if t.type=="comb" else 1):
		if t.type=="comb":body.rotation.y=step*TAU/12.
		Hands.training(sill,t)
		var x:=face.global_basis.x.normalized()
		var z:=face.global_basis.z.normalized()
		require(x.is_equal_approx(Vector3.RIGHT) and z.is_equal_approx(Vector3.BACK),"casting turned away")
		for zoom in [1.,1.65,3.]:
			for tilt in Map.TILTS:
				Map.pitch=tilt
				var edge:=Mark.SHIELD_FACE+Vector3.RIGHT*.226
				var p:=Vector2(edge.x,edge.z)*Map.pixels(zoom)-Vector2(0.,edge.y*cos(tilt)*Map.pixels(zoom).x)
				for density in [1.,1.5,2.7]:
					var r:=Tab.tab_at(p,density)
					require(r.size==Vector2(16,12),"zoom dependent stage size")
					require(absf(r.position.x-p.x-.5)<=.501/density and absf(r.get_center().y-p.y)<=.501/density,"edge alignment")
					require((r.position*density).is_equal_approx((r.position*density).round()),"pixel alignment")
					views+=1
	Map.pitch=Map.PITCH
