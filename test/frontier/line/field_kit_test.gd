extends SceneTree
## Model revisions (1/2/3) and paid stages (1…6) are intentionally
## different. Verify the four combinations of bolt-ons per job, including
## same-rig upgrades and rollback, on the current map roster.
const Mark=preload("res://src/union_mark.gd")
const Field=preload("res://src/field_kit.gd")
var failed:=0
var checks:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failed+=1
func _initialize():
	for job:String in Mark.DEPTS:
		var base:=Node3D.new()
		var bed:=MeshInstance3D.new()
		bed.name="Plinth"
		bed.rotation.y=.86
		base.add_child(bed)
		var forms:=[]
		for fork in [0,1]:
			for step in range(1,7):
				var path:int=-1 if step<4 else fork
				Field.fit(base,job,step,path)
				var kit:MeshInstance3D=base.get_node_or_null("FieldKit")
				var tag:="%s %d/%d"%[job,step,path]
				if step==1:
					check(not kit,tag+" issue stays bare")
					continue
				check(kit!=null and kit.mesh!=null,tag+" attached")
				if not kit or not kit.mesh:continue
				if not forms.has(kit.mesh):
					forms.append(kit.mesh)
					var limit:=.0
					for v:Vector3 in kit.mesh.get_faces():
						var at:=kit.transform*v
						limit=maxf(limit,Vector2(at.x,at.z).length())
					check(limit<1.07 and kit.mesh.get_aabb().position.y>=0.,tag+" inside footings")
				var offset:=PI*.5 if job in Field.REAR else PI if job=="condenser" else 0.
				check(kit.visible and absf(angle_difference(kit.rotation.y,bed.rotation.y+offset))<.0001,tag+" aligned to sill")
				var shape:=kit.mesh
				Field.fit(base,job,step,path,.19)
				check(not kit.visible and shape==kit.mesh and base.get_child_count()==2,tag+" shares in-progress kit")
		check(forms.size()==4,job+" II, III, Q2 and E2")
		base.free()
	print("Field equipment: %d jobs, %d checks, %d failed"%[Mark.DEPTS.size(),checks,failed])
	quit(int(failed>0))
