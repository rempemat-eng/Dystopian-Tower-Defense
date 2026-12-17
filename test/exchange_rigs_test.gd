extends SceneTree
## Exercise the same strip and recovery events used by the Salt Exchange.
const Game = preload("res://src/game.gd")
const Rigs = preload("res://src/rigs.gd")
const Gear = preload("res://src/exchange_rigs.gd")
var rigs := Rigs.new()
var checks := 0
var failed := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func _in_slot(model:Node3D,slot:Rect2) -> bool:
	var camera := rigs.portraits.get_camera_3d()
	for part in model.find_children("*","MeshInstance3D",true,false):
		var pose:Transform3D = part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if not slot.grow(-3).has_point(camera.unproject_position(pose*v)):
				return false
	return true

func _reach(model:Node3D,radial:bool) -> float:
	var reach := 0.
	for part in model.find_children("*","MeshInstance3D",true,false):
		var pose:Transform3D = model.global_transform.affine_inverse()*part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p:Vector3 = pose*v
			reach = maxf(reach,Vector2(p.x,p.z).length() if radial else absf(p.x))
	return reach

func _atlas():
	var wagon := rigs.portraits.get_node("Flatbed") as Gear.Flatbed
	check(_in_slot(wagon,Rect2(1500,0,100,100)) and not wagon.beacon.visible,
		"Recovery portrait shows the stowed ramp and stays inside slot 15")
	var heads:={}
	for level in [1,2,3]:
		for branch in ([-1] if level==1 else [0,1]):
			var live:=rigs.spawn("comb"+str(level),rigs.world,branch)
			var slot:=rigs.depot.stock_slot(1) if level==1 else Rect2((2+branch)*120,100+(level-2)*116,120,116)
			var icon:Node3D
			for item in rigs.portraits.get_children():
				if item.has_node("Head") and item.get_node("Head").mesh==live.get_node("Head").mesh:icon=item
			check(icon and _in_slot(icon,slot),"Road comb portrait reuses the live assembly and stays in its cell")
			check(_reach(live,true)<=Game.TOWER_SPACING*.5,"Strip shelter fits the pad")
			heads[live.get_node("Head").mesh.get_instance_id()]=true
			live.free()
	check(heads.size()==5,"Five distinct strip assemblies")
	rigs.preview("comb",Vector2.ZERO,true)
	var ghost:MeshInstance3D=rigs.ghost.get_node("Plinth")
	var stock:MeshInstance3D=rigs.portraits.get_node("comb1/Plinth")
	check(ghost.mesh==stock.mesh and ghost.material_override!=stock.material_override,
		"Placement ghost has the stock footprint and independent paint")
	rigs.preview("",Vector2.ZERO,false)

func _signals():
	var g:=Game.new(2)
	g._place(g.map.sites[1],"comb")
	var tower:=g.towers.back() as Dictionary
	check(not tower.strip.is_empty(),"Salt deployment reaches the lane")
	if not tower.strip:return
	rigs.sync(g,0.)
	rigs.sync(g,1.)
	var unit:Rigs.Rig=rigs.instances[-tower.id]
	var mat:=unit.mat
	check(mat.visible and mat.get_parent()==unit.verge,"World-space tread on the road")
	var parked:=mat.transform
	var intact:=mat.mesh
	for zoom in [1.,1.65,2.,3.,1.]:
		rigs.set_view(zoom,Vector2.ZERO)
		rigs.sync(g,1.)
		check(parked.is_equal_approx(rigs.world.global_transform.affine_inverse()*mat.global_transform),"Camera never pulls mat off road")
		check(mat.global_position.distance_to(rigs.world.to_global(Vector3(tower.strip.x,mat.position.y,tower.strip.z)))<.0001,"Strip follows the lane even during Fit correction")
		var mouth:Vector3=unit.head.get_parent().global_transform*(rigs.depot.MOUTH*unit.head.get_meta("assembly").size)
		check(unit.lead.visible and unit.lead.get_parent()==unit.verge and mouth.is_equal_approx(unit.lead.global_position),"Splice remains on the crew reel")
		var end:Vector3=unit.lead.global_transform*Vector3.BACK
		var local:=mat.to_local(end)
		check(absf(local.x)<.001 and is_equal_approx(absf(local.z),.95),"Return reaches the road clamp at every zoom")
	var lane:=Vector2.from_angle(tower.strip.angle)
	var edge:=mat.basis.z
	check(absf(lane.dot(Vector2(edge.x,edge.z)))<.0001,"Strip is across its lane")
	check(is_equal_approx(mat.scale.z,.75),"Standard strip stops short of the shoulder")
	tower.teeth-=1
	rigs.sync(g,1.01)
	check(mat.mesh!=intact,"Spending a section changes its paint")
	tower.deploy=.5
	rigs.sync(g,1.03)
	check(is_equal_approx(mat.scale.z,.375),"Halfway through unrolling")
	var pose:=unit.head.transform
	rigs.sync(g,1.03)
	check(pose==unit.head.transform,"Frozen clock preserves the reel pose")
	tower.retracted=true
	tower.deploy=0.
	rigs.sync(g,1.27)
	check(not mat.visible and not unit.lead.visible,"Submerged strip and lead are stowed")
	g.sell(tower.id)
	rigs.sync(g,1.4)
	check(not rigs.instances.has(-tower.id),"Selling removes the road mark with its parent")

func _upgrades():
	for branch in 2:
		var g:=Game.new(2)
		g.scrap=1000
		g._place(g.map.sites[1],"comb")
		check(g.upgrade(2,branch) and g.upgrade(2),"Both refits install on the crossing crew")
		rigs.sync(g,0.)
		rigs.sync(g,1.)
		check(is_equal_approx(rigs.instances[-2].mat.scale.z,1.35 if branch==0 else .75),"Only Both verges covers the shoulder")
		var pose:Transform3D=rigs.instances[-2].mat.global_transform
		rigs.set_quality(0)
		rigs.sync(g,1.)
		check(not rigs.instances[-2].detailed,"Low selects the overview model")
		rigs.set_quality(1)
		rigs.sync(g,1.)
		check(rigs.instances[-2].detailed and rigs.instances[-2].mat.global_transform==pose,"Medium retains the complete mesh at Fit")
		rigs.set_quality(2)
		rigs.sync(g,1.)
		check(rigs.instances[-2].detailed and rigs.instances[-2].mat.global_transform==pose,"Refined mesh preserves the strip")

func _recovery(wet:bool):
	var g := Game.new(2)
	var e := g._make_enemy(g.convoy.d,107)
	var id:int=e.id
	var bowser := g._make_enemy(g.convoy.h,40)
	bowser.distance=11.4
	g._position(bowser)
	e.distance=10.
	g._position(e)
	g._kill(bowser)
	rigs.sync(g,0)
	var old:Rigs.Rig=rigs.instances[id]
	var truck:=old.flatbed
	check(not truck.beacon.visible and truck.ramp.rotation.z<0,"Ramp upright until a wreck is claimed")
	g.rules.step(g)
	var reach:=0.
	for i in range(1,12):
		rigs.sync(g,i*.03)
		reach=maxf(reach,_reach(truck,false))
	check(reach<=e.length*.5,"Ramp stays inside convoy spacing throughout deployment")
	check(truck.beacon.visible and truck.ramp.rotation.z>.75,"Working truck drops its ramps and lights the cab")
	var angle := truck.beacon.rotation.y
	rigs.sync(g,.38)
	check(not is_equal_approx(angle,truck.beacon.rotation.y),"Work beacon turns")
	if wet:
		check(g.start_wave() and g.use_spill(Vector2(e.x,e.z)),"A paid Spillway reaches the loaded ramp")
		g.rules.step(g)
		rigs.sync(g,.79)
		check(not truck.beacon.visible and truck.ramp.rotation.z<0,"Wetting stops work and folds the ramp")
		check(rigs.instances[id]==old,"Interrupted crew keeps the original truck")
		return
	for i in 151:g.rules.step(g)
	rigs.sync(g,2.6)
	var replacement:Rigs.Rig=rigs.instances[id]
	check(e.type=="buggy" and e.id==id and replacement.racer and not replacement.flatbed,
		"Successful recovery changes the visible chassis under the same ID")
	check(old.is_queued_for_deletion() and not old.visible,"No frame with both truck and buggy visible")
	check(replacement.racer.get_node("Paint").mesh==rigs.portraits.get_node("Buggy/Paint").mesh,
		"The rebuilt Buggy uses its live driving mesh")

func run():
	root.add_child(rigs)
	_atlas()
	_signals()
	_upgrades()
	_recovery(true)
	_recovery(false)
	rigs.queue_free()
	await process_frame
	print("Exchange rigs: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
