extends SceneTree
## Test the original vertices against the actual livery lookup. No labels or
## screen-space samples are necessary for this part of the fit-camera check.
const Rigs = preload("res://src/rigs.gd")
const Paint = preload("res://src/traffic_paint.gd")
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failed := 0
var rigs := Rigs.new()

func check(ok:bool,description:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(description)

func _initialize():
	call_deferred("run")

func coverage(key:String,model:String,branch:int):
	var body:=rigs.spawn(model,rigs.world,branch)
	rigs.finish.mount(body,key,branch>=0)
	var material:ShaderMaterial=rigs.finish.materials[key]
	var sample:Vector3=material.get_shader_parameter("sample_paint")
	var matches:=0
	for part:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if part.material_override!=material:
			var stock:=part.material_override as StandardMaterial3D
			check(stock!=null and (stock.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED or stock.transparency!=0),key+" preserves signals")
			continue
		var data:=part.mesh.surface_get_arrays(0)
		for color:Color in data[Mesh.ARRAY_COLOR]:
			var delta:=(Vector3(color.r,color.g,color.b)-sample).abs()
			if delta[delta.max_axis_index()]<.005:matches+=1
	check(matches>=3,model+" branch "+str(branch)+" has painted enamel")
	body.free()

func run():
	root.add_child(rigs)
	for key in Paint.PAINT:
		if key in Game.TYPES:
			for level in [1,2,3]:
				for branch in (1 if level==1 else 2):
					coverage(key,key+str(level),branch)
		else:coverage(key,key,-1)
	check(rigs.finish.materials.size()==23,"One finish per machine type")
	var fills:={}
	for stop in Map.MAPS.size():
		var game:=Game.new(stop)
		game._place(Vector2.ZERO,"repeater")
		var tower:Dictionary=game.towers.back()
		tower.level=3
		tower.branch=0
		var car:=game._make_enemy(Game.CONVOY.r,80)
		var next:=game._make_enemy(Game.CONVOY.r,80)
		rigs.sync(game,0.)
		rigs.sync(game,1.)
		var unit:Rigs.Rig=rigs.instances[-tower.id]
		var truck:Rigs.Rig=rigs.instances[car.id]
		var finish:=truck.head.material_override as ShaderMaterial
		check(finish!=null and finish==rigs.instances[next.id].head.material_override,"Buggies share a finish")
		var portrait:=rigs.portraits.get_node("Buggy/Paint") as MeshInstance3D
		check(portrait.mesh==truck.head.mesh and portrait.material_override is StandardMaterial3D,"No atlas bleed")
		var fill:=Paint.FILL[game.map.id] as Vector2
		fills[fill]=true
		check(finish.get_shader_parameter("exposure")==fill.y and unit.head.material_override.get_shader_parameter("exposure")==fill.x,"Map-specific value")
		var pose:=Map.actor(car)
		var size:=car.length as float
		rigs.preview("repeater",Vector2.ZERO,true)
		for zoom:float in [1.,1.375,1.75,3.,1.]:
			rigs.set_view(zoom,Vector2.ZERO)
			check(is_equal_approx(unit.scale.x,Map.tower_scale(zoom)) and unit.scale.is_equal_approx(rigs.ghost.scale),"Placed and preview scale together")
			var extent:=.0
			for v:Vector3 in unit.plinth.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				extent=maxf(extent,Vector2(v.x,v.z).length())
			check(unit.plinth.scale.x*unit.scale.x*extent<=Game.TOWER_SPACING*.5+.0001,"Clearance mid zoom")
			check(is_equal_approx(truck.scale.x,1.) and is_equal_approx(truck.scale.y,Map.vehicle_height(zoom)),"Keep bumper gap")
			check(finish.get_shader_parameter("fit")==Map.fit_boost(zoom),"Follow zoom without respawn")
		check(pose==Map.actor(car) and size==car.length,"Unchanged road pose")
		check(rigs.contacts.multimesh.visible_instance_count==rigs.instances.size(),"Live contact shadows on every board")
	check(fills.size()==4,"Four local values")
	check(is_equal_approx(Map.tower_scale(1.),1.12) and is_equal_approx(Map.tower_scale(1.65),1.12) and Map.tower_scale(2.5)==1.,"Keep readable scale until play zoom, taper through 250 percent")
	rigs.queue_free()
	await process_frame
	print("Traffic paint: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
