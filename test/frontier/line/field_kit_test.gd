extends SceneTree
## Exercise the real gallery, guns, blade slides and eastern support frames.
## Check geometry content as well as cache identity. A fresh identical
## ArrayMesh is not a new model.
const Mark=preload("res://src/union_mark.gd")
const Field=preload("res://src/field_kit.gd")
const Stock=preload("res://src/regional/line/portrait_stock.gd")
var failed:=0
var checks:=0
var store:=Stock.new()
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failed+=1

# The crane and travelling cradle carry a separate articulated frame
# per paid step. Their equipment is integral to the frame, so the normal
# bolt-on mesh cache cannot describe their nine distinct silhouettes.
func articulated(job:String):
	var forms:={}
	for branch in [-1,0,1]:
		for stage in range(1 if branch<0 else 4,4 if branch<0 else 7):
			var tag:="%s %d/%d"%[job,stage,branch]
			var body:Node3D=store.local._plant(job,preload("res://src/field_refits.gd").RIG[stage],branch,stage)
			root.add_child(body)
			var meshes:=[]
			for part:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
				if part.mesh and part.is_visible_in_tree():meshes.append(hash(part.mesh.get_faces()))
			var stamp:=hash(meshes)
			check(meshes.size()>=4 and not forms.has(stamp),tag+" integral fittings")
			forms[stamp]=true
			check(not body.has_meta("fittings"),tag+" no duplicate bolt-on equipment")
			body.free()
	check(forms.size()==9,job+" nine separate paid steps")

func _initialize():call_deferred("run")
func run():
	for job:String in Mark.DEPTS:
		if OS.get_cmdline_user_args().size() and not job in OS.get_cmdline_user_args():continue
		if job in ["ball","ferry_hand","bore"]:
			articulated(job)
			continue
		var forms:=[]
		for setup in [[1,-1],[2,0],[2,1],[3,0],[3,1]]:
			var host:=Node3D.new()
			root.add_child(host)
			var branch:int=setup[1]
			var post:=store.crew(host,job,setup[0],branch)
			var count:=post.find_children("*","MeshInstance3D",true,false).size()
			var stages:Array=[[0],[2,3],[4,5],[6]][setup[0]]
			var last:=[]
			for stage:int in stages:
				var tag:="%s %d/%d"%[job,stage,branch]
				Field.fit(post,job,stage,branch)
				var parts:Array=post.get_meta("fittings",[])
				check(not parts.is_empty(),tag+" attached")
				if not parts:continue
				var print_:=[]
				for part:MeshInstance3D in parts:
					check(part.is_visible_in_tree() and part.mesh!=null and post.is_ancestor_of(part),tag+" visible with rig")
					var mesh:=part.mesh
					var points:=mesh.get_faces()
					print_.append(hash(points))
					if part.get_parent()==post:
						var bed:=post.get_node_or_null("Plinth") as Node3D
						if bed:
							var turn:=PI*.5 if job=="block" else 0.
							check(absf(angle_difference(part.rotation.y,bed.rotation.y+turn))<.0001,tag+" carrier angle")
						var radius:=0.
						var y:=INF
						for v:Vector3 in points:
							var p:=part.transform*v
							if p.y<.21:radius=maxf(radius,Vector2(p.x,p.z).length())
							y=minf(y,p.y)
						check(radius<1.07 and y>=-.001,tag+" footprint %.4f base %.4f"%[radius,y])
				check(print_!=last,tag+" visually different stage")
				last=print_
				if stage in [2,3,5]:
					check(not forms.has(print_),tag+" distinct II / III / Q2 / E2 fittings")
					forms.append(print_)
				Field.fit(post,job,stage,branch,.19)
				for part in parts:
					check(is_instance_valid(part) and not part.visible,tag+" shares in-progress kit")
				Field.fit(post,job,stage,branch,1.)
				for part in parts:check(part.visible,tag+" mounted")
				var skins:=parts.map(func(node):return node.mesh)
				Field.fit(post,job,1,-1)
				check(not post.has_meta("fittings") and post.find_children("*","MeshInstance3D",true,false).size()==count,tag+" rollback")
				if job=="nest":
					for feeder in post.feeds:check(is_instance_valid(feeder) and feeder.visible,tag+" restores original magazine")
				Field.fit(post,job,stage,branch)
				check(skins==post.get_meta("fittings",[]).map(func(node):return node.mesh),tag+" reuses mesh")
			host.free()
		check(forms.size()==4,job+" II, III, Q2 and E2")
	print("Field equipment: %d jobs, %d checks, %d failed"%[Mark.DEPTS.size(),checks,failed])
	quit(int(failed>0))
