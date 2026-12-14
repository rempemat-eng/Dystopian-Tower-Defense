extends SceneTree
## Exercise the actual GLB joints, atlas layout and per-instance attachments.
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

func _models():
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
				var origin := Vector2(600,66)
				var visible := true
				for part in portrait.find_children("*","MeshInstance3D",true,false):
					var pose:Transform3D = part.global_transform
					for v in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
						var world:Vector3 = pose*v
						var pix := origin+Vector2(world.x,world.z*.75-world.y*sqrt(1-.75*.75))*32
						if not slot.grow(-3).has_point(pix): visible = false
				check(visible,key+" portrait clear of neighboring cells")
				model.free()
	check(unique_feet.size()==5 and unique_tools.size()==20,"Five footprints and twenty distinct specialist/cap meshes")
	rigs.preview("mortar",Vector2.ZERO,true)
	var ghost:MeshInstance3D=rigs.ghost.find_child("Plinth",true,false)
	var live:=rigs.spawn("mortar1")
	check(ghost.mesh==live.find_child("Plinth",true,false).mesh and ghost.material_override!=live.find_child("Plinth",true,false).material_override,"Ghost retains live footprint with independent paint")

func _animation():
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

func run():
	root.add_child(rigs)
	_models()
	_animation()
	_buggies()
	rigs.queue_free()
	await process_frame
	print("Tower models: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
