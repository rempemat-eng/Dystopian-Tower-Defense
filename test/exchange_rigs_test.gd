extends SceneTree
## Exercise the same detector and recovery events used by the Salt Exchange.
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
	var heads := {}
	for level in [1,2,3]:
		for branch in ([-1] if level==1 else [0,1]):
			var live := rigs.spawn("axle"+str(level),rigs.world,branch) as Gear.Counter
			var slot := Rect2(1400,0,100,100) if level==1 else Rect2((10+branch)*120,100+(level-2)*116,120,116)
			var icon:Gear.Counter
			for item in rigs.portraits.get_children():
				if item is Gear.Counter and item.head.mesh==live.head.mesh:
					icon = item
			check(icon!=null and _in_slot(icon,slot),"Signal portrait reuses the live assembly and stays in its cell")
			check(_reach(live,true)<=Game.TOWER_SPACING*.5,"Signal and sleepers fit the pad")
			heads[live.head.mesh.get_instance_id()] = true
			live.free()
	check(heads.size()==5,"Five distinct signal assemblies")
	rigs.preview("axle",Vector2.ZERO,true)
	var ghost := rigs.ghost as Gear.Counter
	var stock := rigs.portraits.get_node("Axle1") as Gear.Counter
	check(ghost.plinth.mesh==stock.plinth.mesh and ghost.plinth.material_override!=stock.plinth.material_override,
		"Placement ghost has the stock footprint and independent paint")
	rigs.preview("",Vector2.ZERO,false)

func _lit(signal_box:Gear.Counter) -> int:
	var n := 0
	for lens in signal_box.lamps:
		if lens.visible: n+=1
	return n

func _signals():
	var g := Game.new(2)
	g._place(g.map.sites[1],"axle")
	var tower := g.towers.back() as Dictionary
	g.rules.after_move(g)
	rigs.sync(g,0)
	rigs.sync(g,1.)
	var counter:Gear.Counter = rigs.instances[-tower.id].counter
	var resting := counter.blade.rotation.z
	var tread := counter.treadles.position.y
	check(_lit(counter)==0,"New detector starts dark before the first shot exists")
	for i in 3:
		var e := g._make_enemy(g.convoy.r,400)
		e.x=tower.x+2
		e.z=tower.z+i*.5
		g.rules.after_move(g)
		rigs.sync(g,1.2+.2*i)
		check(_lit(counter)==i+1,"One lens for each real crossing, including the firing beat")
		if i==1:check(counter.blade.rotation.z>resting+.5,"Semaphore rises on approach")
	check(counter.treadles.position.y<tread-.08 and counter.blade.rotation.z<resting,
		"Treadle drops and signal snaps back on discharge")
	var pose := counter.blade.transform
	rigs.sync(g,1.6)
	check(counter.blade.transform.is_equal_approx(pose),"Frozen clock preserves the pulse pose")
	rigs.sync(g,2.)
	check(_lit(counter)==0 and is_equal_approx(tread,counter.treadles.position.y),"Lights release after a pulse")
	tower.ticks=1
	tower.shots=0
	rigs.sync(g,2.2)
	check(_lit(counter)==1,"Resetting shot count is not a second discharge")
	g.rules.finish_wave(g)
	rigs.sync(g,2.4)
	check(_lit(counter)==0,"End of wave clears the tally")

func _upgrades():
	var g := Game.new(2)
	g.scrap=1000
	for branch in 2:
		var id := branch+2
		g.build(g.map.sites[1+branch*4],"axle")
		check(g.upgrade(id,branch) and g.upgrade(id),"Both refits install on a live signal")
	g.rules.after_move(g)
	rigs.sync(g,0.)
	rigs.sync(g,1.)
	var scale:Gear.Counter = rigs.instances[-2].counter
	var echo:Gear.Counter = rigs.instances[-3].counter
	var angle := scale.needle.rotation.z
	var heavy := g._make_enemy(g.convoy.h,500)
	heavy.x = g.tower_at(2).x
	heavy.z = g.tower_at(2).z
	g.rules.after_move(g)
	rigs.sync(g,1.3)
	check(_lit(scale)==2 and scale.needle.rotation.z<angle,"Double treadle advances the dial twice for a Bowser")
	check(_lit(echo)==0,"The other signal stays dark")
	for i in 3:
		var buried := g._make_enemy(g.convoy.c,500)
		buried.burrowed=true
		buried.x=g.tower_at(3).x
		buried.z=g.tower_at(3).z
	g.rules.after_move(g)
	rigs.sync(g,1.4)
	var before := echo.reply.rotation.z
	rigs.sync(g,1.56)
	check(_lit(echo)==3 and echo.reply.rotation.z<before-.4,"Return signal echoes a buried crossing")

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
		g.spill={"x":e.x,"z":e.z}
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
