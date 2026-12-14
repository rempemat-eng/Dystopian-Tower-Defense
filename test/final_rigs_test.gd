extends SceneTree
## The boss keeps its traffic class. Only its local machinery changes.
const Game = preload("res://src/game.gd")
const Rigs = preload("res://src/rigs.gd")
const Final = preload("res://src/final_rigs.gd")
var rigs := Rigs.new()
var failed := 0
var checks := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func _in_slot(icon:Node3D,slot:int) -> bool:
	var camera:=rigs.portraits.get_camera_3d()
	var bounds:=Rect2(slot*100+3,3,94,94)
	for part in icon.find_children("*","MeshInstance3D",true,false):
		if not part.visible: continue
		var pose:Transform3D=part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if not bounds.has_point(camera.unproject_position(pose*v)): return false
	return true

func _fits(model:Node3D,length:float) -> bool:
	for part in model.find_children("*","MeshInstance3D",true,false):
		if not part.visible: continue
		var pose:Transform3D=model.global_transform.affine_inverse()*part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var point:Vector3=pose*v
			if absf(point.x)>length*.5+.073 or point.y<-.084: return false
	return true

func _boss(key:String,slot:int):
	var game:=Game.new()
	var e:=game._make_enemy(game.convoy.X,600)
	if key!="": e.machine=key
	e.armor=4
	rigs.sync(game,0)
	rigs.sync(game,.6)
	var rig:Rigs.Rig=rigs.instances[e.id]
	check(rig.plates.size()==4 and rig.plates[3].visible,"Four bolted plates on "+key)
	if key=="":
		check(rig.machine==null and rig.head!=null,"Pass keeps its original Toll collector")
		return
	var icon:=rigs.portraits.get_node(key.capitalize()) as Final.Machine
	check(icon.get_node("Paint").mesh==rig.head.mesh and _in_slot(icon,slot),"Live chassis and fitted portrait for "+key)
	check(_fits(rig.machine,e.length),"Road footprint at rest for "+key)
	var rake:=rig.machine as Final.Rake
	var jack:=rig.machine as Final.Jack
	e.warning=.9
	e.armor=1
	e.hp-=8
	rigs.sync(game,1)
	check(rig.head.material_overlay and rig.plates[0].visible and not rig.plates[1].visible,
		"Hit flash and corresponding armor loss on "+key)
	check(_fits(rig.machine,e.length),"Warning footprint for "+key)
	if rake:
		check(rake.blade.rotation.z>.48 and rake.grate.visible and not icon.get_node("Firebox").visible,
			"Raise bucket and light grate without changing portrait")
	elif jack:
		check(jack.shoes[1].position.z>.9 and jack.field.visible and jack.hook.position.y<2,
			"Spread outriggers and lower charged magnet")
	var parts:=rig.machine.find_children("*","Node3D",true,false)
	var poses:=parts.map(func(node):return node.transform)
	rigs.sync(game,1)
	check(parts.map(func(node):return node.transform)==poses,"Simulation pause freezes "+key)
	e.warning=0.
	rigs.animate({"kind":"rush","x":e.x,"z":e.z},1.08)
	rigs.sync(game,1.32)
	check(not rig.head.material_overlay and _fits(rig.machine,e.length),"Flash fades and rush stays in lane on "+key)
	if rake:
		check(rake.blade.rotation.z<-.1 and rake.jets[0].visible and rake.jets[0].position.z<-.5 and rake.jets[1].position.z>.5,
			"Rake drops and flues fire to both sides")
	elif jack:
		check(jack.shoes[1].position.z<.7 and jack.hook.position.y>2.21 and jack.hook.rotation==Vector3.ZERO,
			"Crane lifts on a plumb cable and retracts shoes")
	e.rush=.4
	rigs.sync(game,2.)
	check(rig.machine.actuating(e,2.),"Drought rush sustains discharge on "+key)
	e.rush=0.
	rigs.sync(game,2.8)
	if rake: check(not rake.grate.visible and not rake.jets[0].visible,"Furnace idles")
	if jack: check(not jack.field.visible and jack.hook.position.y<2.17,"Magnet discharges")

func run():
	root.add_child(rigs)
	_boss("",11)
	_boss("rake",16)
	_boss("jack",17)
	rigs.queue_free()
	await process_frame
	print("Final rigs: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
