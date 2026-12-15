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
	check(rig.plates.size()==(8 if key=="jack" else 4) and rig.plates[3].visible,"Four bolted plates on "+key)
	if key=="":
		check(rig.machine==null and rig.head!=null,"Pass keeps its original Toll collector")
		return
	var icon:=rigs.portraits.get_node(key.capitalize()) as Final.Machine
	check(icon.get_node("Paint").mesh==rig.head.mesh and _in_slot(icon,slot),"Live chassis and fitted portrait for "+key)
	check(_fits(rig.machine,e.length),"Road footprint at rest for "+key)
	var rake:=rig.machine as Final.Rake
	var jack:=rig.machine as Final.Jack
	var tug:=rig.machine as Final.Tug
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
	elif tug:
		check(tug.lens.visible and tug.turns>.8 and tug.winches[0].rotation.y>0 and tug.winches[1].rotation.y<0,
			"Warning lights lamp and draws in both gate chains")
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
	elif tug:
		check(tug.lens.visible and absf(tug.lantern.rotation.y)<.06 and tug.turns>4.9,
			"Searchlight centers forward as gate opens and winches accelerate")
	e.rush=.4
	rigs.sync(game,2.)
	check(rig.machine.actuating(e,2.),"Drought rush sustains discharge on "+key)
	e.rush=0.
	rigs.sync(game,2.8)
	if rake: check(not rake.grate.visible and not rake.jets[0].visible,"Furnace idles")
	if jack: check(not jack.field.visible and jack.hook.position.y<2.17,"Magnet discharges")
	if tug:
		var at_rest:=tug.turns
		rigs.sync(game,3.)
		check(not tug.lens.visible and is_equal_approx(tug.turns,at_rest),"Winches stop between surges")

func _tender():
	# The rendering interface needs only type, hull length and afloat.
	var game:=Game.new()
	var spec:Dictionary=game.convoy.r.duplicate()
	spec.type="tender"
	spec.length=1.85
	var e:=game._make_enemy(spec,83)
	rigs.sync(game,0)
	var rig:Rigs.Rig=rigs.instances[e.id]
	var tender:=rig.machine as Final.Tender
	var icon:=rigs.portraits.get_node("Tender") as Final.Tender
	check(icon.deployment==1 and icon.get_node("Paint").mesh==rig.head.mesh and _in_slot(icon,19),
		"Tender portrait shows her afloat in slot 19")
	check(_fits(tender,1.85) and tender.deployment==0 and tender.running.position.y==0,
		"Tender rides on wheels in the absence of water")
	var parked:=tender.floats[0].position
	e.afloat=true
	rigs.sync(game,.12)
	check(tender.deployment>0 and tender.deployment<1 and tender.floats[0].position.y<parked.y,
		"Skirts unfold through a partial stroke")
	rigs.sync(game,.44)
	check(tender.floats[0].position.z>.6 and tender.floats[1].position.z<-.6 and tender.running.position.y>.15,
		"Both pontoons extend clear of the retracted wheels")
	check(_fits(tender,1.85),"Tender fits lane length afloat")
	var afloat:=tender.transform
	rigs.sync(game,.44)
	check(afloat.is_equal_approx(tender.transform),"Pausing freezes the waterline")
	rigs.sync(game,.73)
	check(not afloat.is_equal_approx(tender.transform),"Tender bobs afloat")
	e.afloat=false
	rigs.sync(game,1.2)
	check(tender.floats[0].position==parked and tender.transform.is_equal_approx(Transform3D.IDENTITY),
		"Pontoons restow on dry road")

func _loads():
	for key:String in Rigs.Plant.ENTRIES:
		var surfaces:={}
		var outlines:={}
		for load_id in 3:
			var model:=rigs.spawn(key)
			var body:MeshInstance3D=model.get_node("Paint")
			var original:=body.mesh
			var bounds:=original.get_aabb()
			Rigs.Plant.fit(key,load_id,model)
			var live:=body.mesh
			var panel:=live.get_aabb()
			# Include the rear stack, short rail ballast, raised flag and
			# front guard. Keep the same tolerance as a working machine.
			var span:=1.3+.073
			if load_id!=2:
				check(maxf(absf(panel.position.x),absf(panel.end.x))<=span,key+str(load_id)+" rebuilt chassis stays over its road slot")
			outlines[Vector2i(roundi(panel.size.x*100.),roundi(panel.size.y*100.))]=true
			check(original!=live and live.get_surface_count()==1,key+" mounted load without donor edits")
			check(live.get_aabb().size.x<=bounds.size.x+.15,key+" load respects nose and tail")
			surfaces[live]=true
			model.free()
			var other:=rigs.spawn(key)
			Rigs.Plant.fit(key,load_id,other)
			check(other.get_node("Paint").mesh==live,key+" reuses geometry on next dispatch")
			other.free()
		check(outlines.size()==3,key+" three distinct silhouettes by length and height")
		check(surfaces.size()==3,key+" has three working configurations")

func run():
	root.add_child(rigs)
	_loads()
	_boss("",11)
	_boss("rake",16)
	_boss("jack",17)
	_boss("tug",18)
	_tender()
	rigs.queue_free()
	await process_frame
	print("Final rigs: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
