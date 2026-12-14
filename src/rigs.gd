extends SubViewport
## Every object in the pass, from tarmac to aircraft, shares one orthographic
## camera, a directional shadow map, the same vertex paint and the same grade.
const Map = preload("res://src/map.gd")
const Fittings = preload("res://src/fittings.gd")
const Game = preload("res://src/game.gd")
var dust := preload("res://src/ambient.gd").new()
var sun:DirectionalLight3D
var models := {}
var instances := {}
var world := Node3D.new()
var beam:Node3D
var rotor:Node3D
var buoy:Node3D
var ghost:Node3D
var ghost_type := ""
var portraits := SubViewport.new()
var red := StandardMaterial3D.new()
var green := StandardMaterial3D.new()

func _ready():
	_setup(self,Vector2i(1280,720),Map.ORIGIN)
	world.add_child(preload("res://src/terrain.gd").new())
	world.add_child(dust)
	for item in Map.SCENERY:
		var model:Node3D
		if item[0] in ["pole","wreck","boiler","valve","buoy","yard","derrick"]:
			model = preload("res://src/scenery.gd").new()
			model.make(item[0])
			world.add_child(model)
		else:
			model = spawn(item[0])
		model.position = Vector3(item[1].x,0,item[1].y)
		model.rotation.y = item[3]
		match item[0]:
			"pump": beam = model.find_child("Beam",true,false)
			"mill": rotor = model.find_child("Rotor",true,false)
			"buoy": buoy = model
	for mat in [red,green]:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("ff5547ae") if mat==red else Color("57ffdfbc")
	add_child(portraits)
	_setup(portraits,Vector2i(1200,216),Vector2(600,66))
	portraits.transparent_bg = true
	portraits.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in Game.TYPES.size():
		var model := spawn(Game.TYPES.keys()[i]+"1",portraits)
		model.position = Vector3((i*100-550)/32.0,0,0)
		model.rotation.y = -.68
		model.scale *= 1.12
		for branch in 2:
			var type:String = Game.TYPES.keys()[i]
			var preview_model := spawn(type+"2",portraits)
			Fittings.fit(preview_model,type,branch,2)
			preview_model.position = Vector3(((i*2+branch)*120-540)/32.0,0,115.0/24.0)
			preview_model.rotation.y = -.82
			preview_model.scale *= 1.19
	for i in Game.CONVOY.size():
		var spec = Game.CONVOY.values()[i]
		var car := spawn(spec.type,portraits)
		car.position = Vector3((i*100-50)/32.0,0,0)
		car.rotation.y = -.4
		car.scale *= minf(1.32,2.26/spec.length)
		if spec.type=="kite": car.scale *= .81

func _setup(view:SubViewport,dimensions:Vector2i,origin:Vector2):
	view.size = dimensions
	view.own_world_3d = true
	if view==self: add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.far = 56
	camera.size = dimensions.x/32.0
	view.add_child(camera)
	var center := Vector3(0,0,(dimensions.y/2.0-origin.y)/24.0)
	camera.position = center + Vector3(0,.75,sqrt(1-.75*.75))*35
	camera.look_at(center)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e0cffd")
	env.ambient_light_energy = .53
	camera.environment = env
	var light := DirectionalLight3D.new()
	view.add_child(light)
	light.position = Vector3(-9,14,-7)
	light.look_at(Vector3.ZERO)
	light.light_color = Color("ffedcc")
	light.light_energy = 1.18
	if view==self: sun = light
	light.shadow_enabled = view==self
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance = 62
	light.shadow_bias = .19
	light.shadow_normal_bias = 1.4

func spawn(key:String,container:Node=world) -> Node3D:
	if not models.has(key):
		models[key] = load("res://art/%s.glb" % key)
	var model:Node3D = models[key].instantiate()
	for part in model.find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():
			var mat = part.get_active_material(i)
			if mat is StandardMaterial3D and not mat.vertex_color_use_as_albedo:
				mat.vertex_color_use_as_albedo = true
				mat.vertex_color_is_srgb = false
	container.add_child(model)
	return model

func preview(type:String,pos:Vector2,valid:bool):
	if type!=ghost_type:
		if is_instance_valid(ghost): ghost.queue_free()
		ghost_type = type
		if type:
			ghost = spawn(type+"1")
			ghost.rotation.y = PI
	if type:
		ghost.position = Vector3(pos.x,.12,pos.y)
		for part in ghost.find_children("*","MeshInstance3D",true,false):
			part.material_override = green if valid else red
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func sync(game,time:float):
	dust.advance(time)
	beam.rotation.z = sin(time*1.3)*.23
	rotor.rotation.z = -time*1.3
	buoy.position.y = .053+sin(time*2.8)*.035
	buoy.rotation.z = cos(time*2.8)*.07
	var visible_ids := {}
	for t in game.towers:
		var key := "%d_%s%d_%d" % [t.id,t.type,t.level,t.branch]
		if not instances.has(key):
			var node := spawn(t.type+str(t.level))
			Fittings.fit(node,t.type,t.branch,t.level)
			node.position = Vector3(t.x,0,t.z)
			node.set_meta("head",node.find_child("Head",true,false))
			instances[key] = node
		instances[key].get_meta("head").rotation.y = -t.angle
		visible_ids[key] = true
	for e in game.enemies:
		if not instances.has(e.id):
			instances[e.id] = spawn(e.type)
		var car:Node3D = instances[e.id]
		var h := .05+sin(17*time+e.id)*.019
		if e.type=="kite":
			h = 1.7+.16*sin(time*3+e.id)
			car.rotation.x = .12*sin(time*3)
		if e.burrowed:
			h = -.63
		car.position = Vector3(e.x,h,e.z)
		car.rotation.y = -e.angle
		visible_ids[e.id] = true
	for w in game.wrecks:
		var key := "wreck%d"%w.id
		if not instances.has(key):
			var wreck := spawn("hauler")
			wreck.scale = Vector3(.68,.52,.8)
			wreck.rotation = Vector3(.25,-w.angle-.35,PI)
			wreck.position = Vector3(w.x,.54,w.z)
			instances[key] = wreck
		visible_ids[key] = true
	for key in instances.keys():
		if not visible_ids.has(key):
			instances[key].queue_free()
			instances.erase(key)
