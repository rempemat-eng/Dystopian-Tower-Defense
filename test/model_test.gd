extends SceneTree
## Exercise the actual model joints, atlas layout and per-instance attachments.
const Rigs = preload("res://src/rigs.gd")
const Game = preload("res://src/game.gd")
var checks := 0
var failed := 0
var rigs := Rigs.new()

func _initialize():
	call_deferred("run")

func check(condition:bool,label:String):
	checks += 1
	if not condition:
		failed += 1
		push_error(label)

func _in_slot(portrait:Node3D,slot:Rect2) -> bool:
	var camera := rigs.portraits.get_camera_3d()
	for part in portrait.find_children("*","MeshInstance3D",true,false):
		var pose:Transform3D = part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var point := camera.unproject_position(pose*v)
			if not slot.grow(-3).has_point(point):
				return false
	return true

# One indexed draw per joint. Reallocate the 38,202-triangle catalogue
# allowance across all 30 variants. Lighter trusses on the signal, lamps
# and generator pay for the Ratchet deck and ladder, the curved courses of
# sacks in the pit, the wrecker hubs and Barlow signs in the same draws.
const TRIANGLES := {
	"repeater": [984, 1640, 1976, 1728, 2112],
	"arc": [760, 1144, 1280, 1064, 1288],
	"mortar": [1392, 1448, 1768, 1584, 1904],
	"winch": [1080, 1152, 1232, 1168, 1344],
	"flare": [856, 1000, 1184, 984, 1240],
	"axle": [744, 960, 1128, 1000, 1048],
}

func _geometry(model:Node3D,type:String,level:int,branch:int):
	var total := 0
	var draws := 0
	var indexed := true
	var solid := true
	for part in model.find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():
			var data := part.mesh.surface_get_arrays(i) as Array
			var count := (data[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if data[Mesh.ARRAY_INDEX]!=null else 0
			indexed = indexed and count>0
			if count:
				var ids:PackedInt32Array = data[Mesh.ARRAY_INDEX]
				var vs:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
				for j in range(0,count,3):
					var a:=vs[ids[j]]
					var area:=(vs[ids[j+1]]-a).cross(vs[ids[j+2]]-a)
					if not area.is_finite() or area.length_squared()<1e-16:
						solid=false
						break
			total += count
			draws += 1
	var variant := 0 if level==1 else level-1+branch*2
	check(indexed and total<=3*TRIANGLES[type][variant],"%s %d within triangle budget"%[type,variant])
	check(solid,type+" no collapsed or invalid faces")
	if type!="axle":
		check(draws==(2 if level==1 else 3),type+" one draw per joint")

func _models():
	var allowance:=0
	for family in TRIANGLES.values():
		for limit:int in family:allowance+=limit
	check(allowance<=38202,"Tower catalogue stays inside the previous aggregate triangle budget")
	var unique_feet := {}
	var unique_tools := {}
	# Simulate all 25 chassis and verify the bounds of their real portrait
	# copies, including the caps most likely to overrun their atlas cells.
	for i in Game.TYPES.size():
		var type:String = Game.TYPES.keys()[i]
		for branch in 2:
			var footprint := 0.0
			var height := 0.0
			var detail := 0
			for level in [1,2,3]:
				var key := type+str(level)
				var model := rigs.spawn(key,rigs.world,branch)
				var base:MeshInstance3D = model.find_child("Plinth",true,false)
				var head:MeshInstance3D = model.find_child("Head",true,false)
				var parts:MeshInstance3D = model.find_child("Fittings",true,false)
				if level>1 or branch==0: _geometry(model,type,level,branch)
				check(base and head and (parts!=null)==(level>1),key+" joints")
				var radius := 0.0
				var feet:PackedVector3Array = base.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				for v in feet:
					radius = maxf(radius,Vector2(v.x,v.z).length())
				check(radius <= Game.TOWER_SPACING*.5,key+" respects spacing")
				check(radius>footprint and head.position.y>height,key+" larger foundation and higher seat")
				footprint = radius
				height = head.position.y
				if level==1:
					unique_feet[hash(feet)] = true
				else:
					var vertices:PackedVector3Array=parts.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					check(vertices.size()>detail,key+" adds specialist/capstone geometry")
					unique_tools[hash(vertices)] = true
					detail = vertices.size()
				var slot := Rect2(i*100,0,100,100) if level==1 else Rect2((i*2+branch)*120,100+(level-2)*116,120,116)
				var portrait:Node3D
				for child in rigs.portraits.get_children():
					if not child is Node3D: continue
					var copy := child.find_child("Head",true,false) as MeshInstance3D
					if copy and copy.mesh==head.mesh:
						var match_parts := child.find_child("Fittings",true,false) as MeshInstance3D
						if (not parts and not match_parts) or (parts and match_parts and parts.mesh==match_parts.mesh):
							portrait = child
							break
				check(portrait!=null,key+" preview reuses live model")
				check(_in_slot(portrait,slot),key+" portrait clear of neighboring cells")
				model.free()
	check(unique_feet.size()==5 and unique_tools.size()==20,"Five footprints and twenty distinct specialist/cap meshes")
	rigs.preview("mortar",Vector2.ZERO,true)
	var ghost:MeshInstance3D=rigs.ghost.find_child("Plinth",true,false)
	var live:=rigs.spawn("mortar1")
	check(ghost.mesh==live.find_child("Plinth",true,false).mesh and ghost.material_override!=live.find_child("Plinth",true,false).material_override,"Ghost retains live footprint with independent paint")

class MenuHost extends Node:
	var rigs:Rigs

func _mainline():
	var host := MenuHost.new()
	host.rigs = rigs
	root.add_child(host)
	var menu := preload("res://src/title.gd").new()
	host.add_child(menu)
	var camera := menu.view.get_camera_3d()
	var marker:MeshInstance3D = menu.view.get_node("MainMarker/Paint")
	var tanker:MeshInstance3D = menu.rig.get_node("Paint")
	var in_frame := true
	for part in [marker,tanker]:
		var pose:Transform3D = part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if not Rect2(14,14,1252,692).has_point(camera.unproject_position(pose*v)):
				in_frame = false
	check(in_frame,"Block 01 marker and pump truck inside the title safe area")
	var runner:MeshInstance3D = menu.view.get_node("Bike/Paint")
	var rider_clear:=true
	for point in runner.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var screen:=camera.unproject_position(runner.global_transform*point)
		for zoom in [.9,1.,1.15]:
			var local:Vector2=(screen-Vector2(66,510))/zoom+Vector2(66,510)
			if Rect2(338,355,112,28).has_point(local):rider_clear=false
	check(rider_clear,"Title Runner clears the keyboard prompt at every interface size")
	var pass_marker:Node3D = rigs.world.find_child("MainMarker",true,false)
	check(marker.mesh==pass_marker.get_node("Paint").mesh,"Menu and road carry the same enamel panel")
	check(tanker.mesh==rigs.portraits.get_node("PumpTruck/Paint").mesh,"Convoy portrait reuses the menu truck")
	var icon := Image.new()
	var path:String = ProjectSettings.get_setting("application/config/icon")
	var decoded := icon.load_svg_from_string(FileAccess.get_file_as_string(path))
	check(decoded==OK and icon.get_size()==Vector2i(256,256),"Application seal renders at full size")
	for item in [[108,Color("fff0ca")],[162,Color("7de4d8")]]:
		var ink := icon.get_pixel(128,item[0])
		check(ink.to_html()==item[1].to_html(),"App seal carries both waterline colors")
		for part in [marker,tanker]:
			var paint:PackedColorArray = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			var found := false
			var expected := ink.srgb_to_linear()
			for c in paint:
				if absf(c.r-expected.r)+absf(c.g-expected.g)+absf(c.b-expected.b)<.015:
					found = true
					break
			check(found,"Convoy and marker share the seal's two-tone waterline")
	host.free()

func _animation():
	_mainline()
	var g := Game.new()
	g._place(Vector2.ZERO,"mortar")
	var boss := g._make_enemy(Game.CONVOY.X,1000)
	boss.armor = 4
	rigs.sync(g,0)
	var truck = rigs.instances[boss.id]
	var t = rigs.instances[-2]
	rigs.sync(g,1)
	check(truck.plates.size()==4 and truck.plates.all(func(p):return p.visible),"Four visible panels")
	boss.armor = 2
	rigs.animate({"kind":"shot","tower_id":2,"target_id":boss.id},1.03)
	rigs.sync(g,1.03)
	check(truck.plates.filter(func(p):return p.visible).size()==2,"Panel loss follows armor")
	check(t.head.position.y<t.seat.y-.15 and t.head.rotation.z>.06,"Stovepipe recoils on hit")
	rigs.sync(g,1.64)
	check(t.head.position.is_equal_approx(t.seat),"Stovepipe returns to seat")
	check(t.shade.visible and t.shade.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Ground shadow does not cast a second shadow")
	var crawler := g._make_enemy(Game.CONVOY.c,100)
	crawler.burrowed = true
	rigs.sync(g,2)
	check(not rigs.instances[crawler.id].shade.visible,"Buried Auger has no surface shadow")

func _buggies():
	var g := Game.new()
	var first := g._make_enemy(Game.CONVOY.r,84)
	var second := g._make_enemy(Game.CONVOY.r,84)
	first.chute = 0.0
	first.jammed = true
	rigs.sync(g,0)
	var leader: Rigs.Buggy = rigs.instances[first.id].racer
	var follower: Rigs.Buggy = rigs.instances[second.id].racer
	check(not leader.brake.visible, "A jam without a chute charge shows only the pack")
	var shell:MeshInstance3D = rigs.instances[first.id].head
	var portrait := rigs.portraits.get_node("Buggy") as Rigs.Buggy
	check(shell.mesh==portrait.get_node("Paint").mesh and not portrait.brake.visible,
		"Convoy portrait reuses the driving model with its sail packed")
	first.distance = .23
	first.chute = 1.42
	rigs.sync(g,.08)
	var start := leader.brake.basis
	check(leader.brake.visible and not follower.brake.visible and leader.brake.mesh==follower.brake.mesh,
		"Independent deployment even with a shared cloth mesh")
	check(leader.front.rotation.z < leader.rear.rotation.z and leader.rear.rotation.z < 0 and follower.front.rotation.z==0,
		"Wheel travel follows distance and tire radius")
	first.chute = .8
	rigs.sync(g,.7)
	var open := leader.brake.basis
	check(open.z.length()>.95 and open.z.length()>start.z.length()*3, "Canopy unfurls from the pack")
	first.chute = .77
	rigs.sync(g,.73)
	check(not leader.brake.basis.is_equal_approx(open) and leader.brake.position==Rigs.Buggy.PACK,
		"Cloth moves while its shrouds stay anchored")
	var reach := 0.0
	for yaw in [0.0,PI*.5,-PI*.5]:
		for t in 8:
			leader.advance(t*.14,.9-t*.036,yaw)
			for part in leader.get_children():
				for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					var point:Vector3 = part.transform*v
					reach = maxf(reach,absf(point.x))
	check(reach<=first.length*.5, "Even under flutter, the Buggy stays inside its convoy spacing")
	first.chute = .05
	rigs.sync(g,1.45)
	check(leader.brake.visible and leader.brake.basis.z.length()<.2, "Cloth folds before release")
	first.chute = 0.0
	rigs.sync(g,1.5)
	check(not leader.brake.visible and not portrait.brake.visible,"Release hides the sail even if still jammed")

func _envelope(model:Node3D,round_base:bool) -> float:
	var reach := 0.0
	for part in model.find_children("*","MeshInstance3D",true,false):
		if part.name.begins_with("Streamer"): continue
		var pose:Transform3D = model.global_transform.affine_inverse()*part.global_transform
		for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p:Vector3 = pose*v
			reach = maxf(reach,Vector2(p.x,p.z).length() if round_base else absf(p.x))
	return reach

func _kiln():
	var game := Game.new(1)
	var e := game._make_enemy(game.convoy.t,game.convoy.t.hp)
	rigs.sync(game,0)
	var truck:Rigs.Kiln.Tipper = rigs.instances[e.id].tipper
	var blower:Rigs.Kiln.Fan = rigs.instances[0].fan
	var truck_icon := rigs.portraits.get_node("Tipper") as Rigs.Kiln.Tipper
	var blower_icon := rigs.portraits.get_node("Fan") as Rigs.Kiln.Fan
	check(_in_slot(truck_icon,Rect2(1200,0,100,100)) and _in_slot(blower_icon,Rect2(1300,0,100,100)),
		"Kiln portraits stay inside the widened atlas")
	check(truck_icon.bed.mesh==truck.bed.mesh and blower_icon.wheel.mesh==blower.wheel.mesh,
		"Kiln portraits share the live bodywork")
	check(blower.global_position.is_equal_approx(Vector3(game.fan.x,0,game.fan.z)),
		"Crosswind fan sits on the preinstalled turntable")
	var idle := truck.bed.rotation.z
	var short_ram := truck.piston.scale.x
	var ribbon := blower.strips[0].rotation.z
	check(ribbon<-.85,"Cotton strips hang when idle")
	for angle in [0.,PI*.5,PI,-.55]:
		game.fan.angle = angle
		rigs.sync(game,0)
		var forward := blower.head.global_basis.x
		check(Vector2(forward.x,forward.z).is_equal_approx(Vector2.from_angle(angle)),
			"Fan outlet tracks the selected direction between waves")
	check(_envelope(blower,true)<=Game.TOWER_SPACING*.5,"Fan housing clears neighboring equipment")
	game.phase = "wave"
	var length := 0.0
	# At 120 Hz the presentation receives two copies of each movement sample.
	for frame in range(1,61):
		if frame%2==0: e.distance += .038
		rigs.sync(game,frame/120.0)
		if frame%10==0: length = maxf(length,_envelope(truck,false))
	check(truck.bed.rotation.z>idle+.16 and truck.gate.rotation.z<-.25 and truck.piston.scale.x>short_ram,
		"Tipper raises its load on the hydraulic piston and opens its gate at 120 Hz")
	check(length<=e.length*.5,"Raised bed and tailgate stay inside convoy spacing")
	var wheel := truck.front.rotation.z
	var rotor := blower.wheel.rotation.y
	check(absf(wheel)>.1 and blower.speed>8 and blower.strips[0].rotation.z>-.25,
		"Wheels roll and cotton strips extend in the wind")
	rigs.sync(game,.5)
	check(is_equal_approx(rotor,blower.wheel.rotation.y),"No impeller motion on a frozen tick")
	rigs.sync(game,.9)
	check(not is_equal_approx(rotor,blower.wheel.rotation.y) and is_equal_approx(wheel,truck.front.rotation.z),
		"Impeller keeps turning while truck is blocked")
	check(is_equal_approx(truck.bed.rotation.z,idle) and truck.gate.rotation.z==0,
		"Stopped tipper lowers its load and closes the gate")
	rigs.sync(Game.new(),0)
	check(not rigs.instances.has(0),"Returning to Deadwater removes the fan")

func _redline():
	var g:=Game.new()
	g.scrap=2000
	for branch in [0,1]:
		g._place(Vector2(3*branch,0),"repeater")
		var id:int=g.towers.back().id
		rigs.sync(g,0.)
		check(not rigs.instances[-id].drum,"Single shot starts without a drum")
		for level in [2,3]:
			check(g.upgrade(id,branch),"Fit branch for preview")
			rigs.sync(g,level)
			var device:=rigs.spawn("axle"+str(level),rigs.world,branch)
			_geometry(device,"axle",level,branch)
			device.free()
			var unit:Rigs.Rig=rigs.instances[-id]
			if branch==1:
				check(not unit.drum,"Sky watch keeps its dishes still")
				continue
			var pivot:=unit.drum.position
			rigs.animate({"kind":"shot","target_id":401,"tower_id":id},level+.01)
			rigs.sync(g,level+.05)
			var at:=unit.drum.rotation.x
			check(at>.1 and unit.drum.position==pivot,"Rotary winds up on its own axle")
			rigs.sync(g,level+.05)
			check(at==unit.drum.rotation.x,"Pause freezes winding")
			rigs.sync(g,level+.23)
			var spin:=unit.drum.rotation.x
			rigs.sync(g,level+.6)
			check(not is_equal_approx(at,spin) and spin==unit.drum.rotation.x,"Coast to rest after firing")

	var stock:=rigs.spawn("axle1")
	_geometry(stock,"axle",1,0)
	stock.free()

func run():
	root.add_child(rigs)
	_models()
	_animation()
	_buggies()
	_kiln()
	_redline()
	rigs.queue_free()
	await process_frame
	print("Tower models: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
