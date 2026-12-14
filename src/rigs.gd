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
var _ghost_meshes: Array[Node] = []
var _ghost_valid := false

# A presentation-only rig owns the imported model. Cache its joints once so
# the simulation, portraits and other instances of the mesh stay untouched.
class Rig extends Node3D:
	var head: MeshInstance3D
	var plinth: MeshInstance3D
	var seat: Vector3
	var level := 0
	var seen := 0
	var created := -INF
	var fired := -INF
	var recoil := 0.0
	var hp := 0
	var struck := -INF
	var submerged := 0.0

var _last_time := 0.0
var _session := 0
var _frame := 0
var _expired: Array[int] = []
var _shots: Dictionary[int, float] = {}
var _hits: Dictionary[int, float] = {}
var _flashes: Array[StandardMaterial3D] = []

func _ready():
	_setup(self,Vector2i(1280,720),Map.ORIGIN)
	world.add_child(preload("res://src/terrain.gd").new())
	world.add_child(preload("res://src/soft_ground.gd").new())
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
	# Discrete highlight strengths match the colour steps of the ink shader.
	# The first entry clears the overlay entirely between impacts.
	_flashes.append(null)
	for i in range(1,9):
		var glow := StandardMaterial3D.new()
		glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow.albedo_color = Color(1.0,.71,.38,i*.057)
		_flashes.append(glow)
	add_child(portraits)
	_setup(portraits,Vector2i(1200,332),Vector2(600,66))
	portraits.transparent_bg = true
	portraits.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in Game.TYPES.size():
		var model := spawn(Game.TYPES.keys()[i]+"1",portraits)
		model.position = Vector3((i*100-550)/32.0,0,0)
		model.rotation.y = -.68
		model.scale *= 1.12
		for branch in 2:
			var type:String = Game.TYPES.keys()[i]
			for level in [2,3]:
				var model_key:String=type+str(level)
				var preview_model := spawn(model_key,portraits)
				Fittings.fit(preview_model,type,branch,level)
				preview_model.position = Vector3(((i*2+branch)*120-540)/32.0,0,(115.0+(level-2)*116)/24.0)
				preview_model.rotation.y = -.82
				preview_model.scale *= 1.19 if level==2 else 1.08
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
	env.ambient_light_energy = .53 if view==self else .88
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
	var changed := type != ghost_type
	if changed:
		if is_instance_valid(ghost): ghost.queue_free()
		_ghost_meshes.clear()
		ghost_type = type
		if type:
			ghost = spawn(type+"1")
			ghost.rotation.y = PI
			_ghost_meshes = ghost.find_children("*","MeshInstance3D",true,false)
	if type:
		ghost.position = Vector3(pos.x,.12,pos.y)
		if changed or _ghost_valid != valid:
			_ghost_valid = valid
			for part in _ghost_meshes:
				part.material_override = green if valid else red
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Events arrive before sync. A new tower may already have fired or the target
# may have died during this tick. Store IDs only until their next render pass.
func animate(event: Dictionary, time: float) -> void:
	if event.kind != "shot":
		return
	if not event.get("jump",false):
		_shots[event.tower_id] = time
	_hits[event.target_id] = time

func _attach(key: int, model: String) -> Rig:
	var rig := Rig.new()
	world.add_child(rig)
	spawn(model,rig)
	instances[key] = rig
	return rig

# A brief overshoot and settle. Scaling about the base keeps feet on the sand.
static func _lift(t: float) -> float:
	var x := clampf(t,0,1) - 1.0
	return 1.0 + x*x*(2.5*x + 1.5)

func _tower(game: Game, t: Dictionary, time: float, dt: float) -> void:
	var key: int = -t.id
	var rig: Rig = instances.get(key)
	if not rig or rig.level != t.level:
		var starting_angle: float = -t.angle
		if rig:
			starting_angle = rig.head.rotation.y
			rig.queue_free()
		rig = _attach(key,t.type+str(t.level))
		rig.position = Vector3(t.x,0,t.z)
		rig.level = t.level
		if t.id != 1 or t.level > 1:
			rig.created = time
		Fittings.fit(rig,t.type,t.branch,t.level)
		rig.head = rig.find_child("Head",true,false)
		rig.plinth = rig.find_child("Plinth",true,false)
		rig.seat = rig.head.position
		rig.head.rotation.y = starting_angle
	rig.seen = _frame
	if _shots.has(t.id):
		rig.fired = _shots[t.id]
	var since := time - rig.fired
	var age := time - rig.created
	var yaw: float = -t.angle
	# Hold the firing line briefly, then follow the next legal target while
	# recharging. Simulation targeting and damage are never delayed by motion.
	if since > .09 and not game.enemies.is_empty():
		var target := game._target(t)
		if not target.is_empty():
			yaw = -atan2(target.z-t.z,target.x-t.x)
	yaw = lerp_angle(rig.head.rotation.y,yaw,1.0-exp(-dt*(39.0 if since < .09 else 19.0)))

	var base_lift := 1.0
	var head_lift := 1.0
	var pulse := 0.0
	if age < .42:
		if t.level == 1:
			base_lift = .22 + .78*_lift(age/.23)
			head_lift = .08 + .92*_lift((age-.074)/.3)
		else:
			pulse = sin(PI*age/.42)
			head_lift += .135*pulse
			base_lift += .056*pulse
	rig.plinth.scale = Vector3(1.0,base_lift,1.0)
	rig.head.scale = Vector3.ONE*head_lift
	var glow := _flashes[roundi(pulse*6)]
	if rig.head.material_overlay != glow:
		rig.head.material_overlay = glow
		rig.plinth.material_overlay = glow

	# Each mechanism has a different return stroke. Smooth the first impulse
	# and blend repeated shots instead of restarting a tween every shot.
	var duration := .19 if t.type == "mortar" else .095
	var stroke := 1.0 - smoothstep(.016,duration,since)
	rig.recoil = lerpf(rig.recoil,stroke,1.0-exp(-dt*63.0))
	var recoil := Vector3(-.157,-.014,0)
	match t.type:
		"mortar": recoil = Vector3(-.125,-.197,0)
		"arc": recoil = Vector3(0,-.13,0)
		"winch": recoil = Vector3(-.176,-.051,0)
		"flare": recoil = Vector3(-.038,-.041,0)
	rig.head.position = rig.seat*base_lift + recoil.rotated(Vector3.UP,yaw)*rig.recoil
	rig.head.rotation = Vector3(0,yaw,.052*rig.recoil if t.type!="arc" else 0.0)

func _vehicle(e: Dictionary, time: float, dt: float) -> void:
	var rig: Rig = instances.get(e.id)
	if not rig:
		rig = _attach(e.id,e.type)
		rig.head = rig.find_child("Paint",true,false)
		rig.rotation.y = -e.angle
		rig.hp = e.max_hp
	rig.seen = _frame
	# Direct impacts and chained hits arrive in events. Splash only lowers HP.
	rig.struck = _hits.get(e.id,time if e.hp < rig.hp else rig.struck)
	rig.hp = e.hp
	var impact := 1.0 - smoothstep(.014,.105,time-rig.struck)
	var glow := _flashes[roundi(8*impact)]
	if rig.head.material_overlay != glow:
		rig.head.material_overlay = glow

	# Travel rather than elapsed time drives the suspension. A vehicle in
	# slow traffic bounces less often, while gliders still ride the thermals.
	var phase: float = e.distance*5.7 + e.id*1.77
	var yaw := lerp_angle(rig.rotation.y,-e.angle,1.0-exp(-dt*24.0))
	var turn := clampf(angle_difference(yaw,-e.angle),-.16,.16)
	var pitch := .021*sin(phase+.85) + impact*.062
	var roll := .034*sin(phase*.61) + turn*(.55 if e.type!="bike" else -1.85)
	var h := .054 + sin(phase)*.019 - impact*.032
	if e.type == "kite":
		h = 1.7+.16*sin(time*3+e.id) - impact*.09
		roll = .094*sin(time*3+e.id) - turn*1.93
	elif e.type == "crawler":
		rig.submerged = move_toward(rig.submerged,1.0 if e.burrowed else 0.0,dt*5.0)
		h = lerpf(h,-.63,smoothstep(0,1,rig.submerged))
		pitch += sin(PI*rig.submerged)*(-.185 if e.burrowed else .185)
	rig.position = Vector3(e.x,h,e.z)
	rig.rotation = Vector3(roll,yaw,pitch)

func sync(game: Game,time: float) -> void:
	if _session != game.get_instance_id():
		for rig in instances.values():
			rig.queue_free()
		instances.clear()
		_session = game.get_instance_id()
		_last_time = time
	var dt := maxf(0,time-_last_time)
	_last_time = time
	_frame += 1
	dust.advance(time)
	beam.rotation.z = sin(time*1.3)*.23
	rotor.rotation.z = -time*1.3
	buoy.position.y = .053+sin(time*2.8)*.035
	buoy.rotation.z = cos(time*2.8)*.07
	# IDs are unique per session. Towers use negative keys, vehicles positive,
	# and static wrecks use a separate range to avoid per-frame string keys.
	for t in game.towers:
		_tower(game,t,time,dt)
	for e in game.enemies:
		_vehicle(e,time,dt)
	for w in game.wrecks:
		var key: int = (1 << 32) + w.id
		var wreck: Rig = instances.get(key)
		if not wreck:
			wreck = _attach(key,"hauler")
			wreck.scale = Vector3(.68,.52,.8)
		wreck.rotation = Vector3(.25,-w.angle-.35,PI)
		wreck.position = Vector3(w.x,.54,w.z)
		wreck.seen = _frame
	for key in instances:
		if instances[key].seen != _frame:
			_expired.append(key)
	for key in _expired:
		instances[key].queue_free()
		instances.erase(key)
	_expired.clear()
	_hits.clear()
	_shots.clear()
