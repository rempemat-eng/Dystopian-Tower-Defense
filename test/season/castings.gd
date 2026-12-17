extends SceneTree
## Exercise a live refit on a rotated post. Check both the ordinary draw
## and the shadow pass use only one copy of each moving joint.
const Model=preload("res://src/regional/line/watch_model.gd")
const Gate=preload("res://test/season/gate.gd")
var errors:={}
var count:=0
var stages:=0
var renders:=false

func _initialize():
	run.call_deferred()

func check(ok:bool,reason:String):
	if ok or reason in errors:return
	errors[reason]=true
	push_error(reason)

func verify(post)->int:
	var saved:=0
	for run in post.castings.runs:
		var present:=0
		for part in run.parts:
			check(part.layers==0 and part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Duplicate visible or casting")
			check(part.material_override==run.holder.material_override and part.mesh==run.copies.mesh,"Mesh or paint replaced")
			if not part.is_visible_in_tree():continue
			if renders:
				var t:Transform3D=run.holder.global_transform*run.copies.get_instance_transform(present)
				check(t.origin.distance_to(part.global_position)<.00001 and t.basis.is_equal_approx(part.global_basis),"Pose diverged")
			present+=1
			count+=1
		check(run.copies.visible_instance_count==present,"Hidden joint included")
		check(run.holder.cast_shadow==run.original_cast,"Lost shadow")
		saved+=maxi(0,present-1)
	return saved

func plan(job:String,branch:int):
	var g=Gate.issue("beds")
	g.scrap=9000
	check(g.build(g.map.sites[1 if job=="nest" else 3],job),"Crew unavailable")
	var t:Dictionary=g.towers[-1]
	var post:Node3D
	for step in range(1,7):
		if step>1:check(g.upgrade(t.id,branch if step>=4 else -1),"Illegal refit")
		if not post or post.revision!=t.level:
			if post:post.free()
			post=Model.new(t.type,t.level,t.branch)
			root.add_child(post)
			post.position=Vector3(-8.,.016,1.55)
			post.rotation.y=.558
		if job=="nest":Model.Watch.step(g,t)
		for i in 8:
			t.angle=1.38+.12*i
			if job=="nest":
				for h in t.chairs:
					h.pulse=fposmod(i*.035,1./t.rate)
					h.aim=Vector3(3.*cos(t.angle),.35,3.*sin(t.angle))
					h.lock=1
			else:
				t.lock=1
				t.drop=.25-.027*i
			post.act(t,g.TICK,i*g.TICK)
			var spared:=verify(post)
			if job=="nest":check(spared>=16,"Gun gallery not grouped")
			if job=="blade" and branch==1 and step>=4:check(spared>=35,"Chain not grouped")
			if i==7:print("%s %s%d | %d repeated parts"%[job,"L" if branch==0 else "R",step,spared])
		stages+=1
	post.castings.release()
	for part:MeshInstance3D in post.find_children("*","MeshInstance3D",true,false):
		check(part.layers>0,"Lost a joint when ungrouped")
	post.free()

func run():
	renders=DisplayServer.get_name()!="headless"
	for job in ["blade","nest"]:
		for path in 2:plan(job,path)
	check(stages==24 and count>900,"Aborted before full exercise")
	print("Castings | %d steps | %d joint poses | %d errors"%[stages,count,errors.size()])
	quit(int(not errors.is_empty()))
