extends SceneTree
## Stock on an actual trial rig, through refit, sale and restart. A
## photographed model can miss the extra frame installed by the live yard.
const Yard=preload("res://test/frontier/yard.gd")
const Dock=preload("res://test/frontier/dock/definition.gd")
const Thaw=preload("res://test/frontier/thaw/register.gd")
const Issue=preload("res://test/frontier/regions/issue.gd")
const Car=preload("res://src/line_vehicle.gd")
var checks:=0
var errors:=0

func _initialize():call_deferred("run")
func check(ok:bool,note:String):
	checks+=1
	if not ok:
		errors+=1
		if errors<10:push_error(note)

func _post(stage,g,t,tier:int)->MeshInstance3D:
	var rig:Node3D
	match t.type:
		"condenser":rig=stage.scenery.cases[-t.id]
		"scale":rig=stage.scenery.hardware[-t.id]
		_:rig=stage.instances[-t.id]
	var fitting:MeshInstance3D=rig.get_meta("anchorage")
	check(fitting.mesh==Issue.Berth.hardware(stage.climate,t.type,tier),"Correct post on "+t.type)
	check(fitting.material_override!=null and fitting.visible,"Finished material "+t.type)
	var b:=fitting.get_aabb()
	check(b.position.y<0. and b.end.y>.25 and b.end.y<.62,"Seated hardware "+t.type)
	check(fitting.get_parent()==rig or t.type=="comb","Under the fixed post "+t.type)
	check(fitting.get_parent()==rig.head.get_parent() if t.type=="comb" else true,"Moving with strip house")
	if tier==1 and "--sweep" in OS.get_cmdline_user_args():check(_gap(rig,fitting,t.type),"clear of "+t.type)
	return fitting

func _issue(book,climate:String):
	var stage:=Yard.Stage.new()
	root.add_child(stage)
	var g=book.make()
	stage.stage_local(g)
	check(stage.climate==climate,"New duty issues correct stock")
	g.scrap=9999
	for letter in ["b","h","s"]:
		var e:Dictionary=g._make_enemy(g.convoy[letter],184)
		e.distance+=9.+e.id*3.
		g._position(e)
	var clock:=0.
	for branch in 2:
		if branch:
			for post in g.towers.duplicate():check(g.sell(post.id),"Remove old crew")
		for job in g.tower_types():
			if job=="repeater" and branch==0:continue
			var placed:=false
			for point in g.map.sites:
				if g.build(point,job):
					placed=true
					break
			check(placed,"Hire "+job)
		var fittings:={}
		for level in range(1,4):
			for t in g.towers:
				if level>1:check(g.upgrade(t.id,branch),"Upgrade "+t.type)
				t.cooldown=.047
				t.stroke=.114
			for tier:int in [1,2,0]:
				stage.set_quality(tier)
				for e in g.enemies:
					e.hook=1 if tier==1 and e.type=="scrapper" else -1
					e.tow=1 if tier==2 and e.type=="scrapper" else -1
				stage.sync(g,clock)
				stage.scenery.sync_local(g,clock)
				Issue.furnish(stage,g,tier)
				for post in g.towers:
					var kit:=_post(stage,g,post,tier)
					if tier==1:
						fittings[post.id]=kit.get_instance_id()
					else:check(fittings[post.id]==kit.get_instance_id(),"Quality change keeps anchors")
				for e in g.enemies:
					var rig:Node=stage.instances[e.id]
					check(rig.get_meta("district","")==climate,"Correct vehicle "+e.type)
					check(rig.van.bed.low==(tier==0),"Correct graphics "+e.type)
				clock+=.42
				await process_frame
	for post in g.towers.duplicate():check(g.sell(post.id),"Sale")
	stage.sync(g,clock)
	stage.scenery.sync_local(g,clock)
	Issue.furnish(stage,g,1)
	await process_frame
	for piece in stage.world.find_children("*","MeshInstance3D",true,false):
		if piece.name in ["SteamReturn","PileHeads"]:check(false,"Orphan "+piece.name)
	stage.free()
	await process_frame

func run():
	await _issue(Dock,"coast")
	await _issue(Thaw,"snow")
	print("Regional fittings: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))

# Steel tie plates and the lower edge of a sole intentionally interlock.
# Higher up, the heater, ropes and chains must clear every crew mesh,
# including the deck when the rig is being turned to follow a vehicle.
func _gap(rig:Node3D,kit:MeshInstance3D,job:String)->bool:
	var shell:=kit.mesh.generate_triangle_mesh()
	var box:=kit.get_aabb()
	var local:=kit.global_transform.affine_inverse()
	var above:=.053
	for part:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		if part==kit or part.name=="Contact" or not part.mesh or not part.visible:continue
		var placement:=local*part.global_transform
		var bounds:AABB=placement*part.get_aabb()
		if bounds.end.y<above or not box.intersects(bounds):continue
		var corners:PackedVector3Array=placement*part.mesh.get_faces()
		for i in range(0,corners.size(),3):
			var p:=corners[i+2]
			for q in range(i,i+3):
				var v:=corners[q]
				if (v.y>above or p.y>above) and box.intersects_segment(p,v):
					var hit:=shell.intersect_segment(p,v)
					if hit and hit.position.y>above:
						print(job," crossed ",part.name," at ",hit.position)
						return false
				p=v
	return true
