extends "res://src/regional/yard.gd"
## A standalone desk. No extension of Book.IDS and no production profile.
## Any site can run directly, or the test-only route can supply a return action.
const Gate=preload("res://test/season/gate.gd")

class ReserveSignal extends "res://src/regional/feel/signals.gd":
	var pin:=Vector3.ZERO
	func sync(site:Node3D,state:Game):
		var gate:Vector2=state.map.DEPOT
		pin=site.stock_pin() if site.has_method("stock_pin") else Vector3(gate.x,1.24,gate.y)

	func _shortfall(board,state:Game):
		var tip:=Map.screen(Map.projected_foot(pin))
		Notes.loss(board,state,tip,state.map.DEPOT.y<pin.z,amount,age,travel(age))

class LocalStage extends Stage:
	func stage_local(state:Game):
		super(state)
		if state.map.id=="ferry":climate="coast"

	func _vehicle(e:Dictionary,time:float,dt:float):
		# The local road owns the folding shutters and ferry crane.
		if e.get("machine",e.type) in ["ward","ballast","lineboat","ferry_cart"]:return
		super(e,time,dt)

class Desk extends Board:
	func _build_role(job:String)->String:
		if job=="ball":return "Shove"
		if job=="ferry_hand":return "Cross"
		return super(job)

	func _register_icon(cell:int,center:Vector2,span:int,opacity:=1.):
		if _cargo not in ["lineboat","ballast","ferry_cart","shutter","ward"]:
			super(cell,center,span,opacity)
			return
		# Repeat the identifying silhouettes from the guide at ticket size.
		var ink:=Color(IVORY,opacity)
		var badge:=Color(GOLD,opacity)
		draw_set_transform_matrix(_zone*Transform2D(0,Vector2.ONE*span/32.,0,center))
		if _cargo in ["lineboat","ballast"]:
			draw_colored_polygon([Vector2(-16,0),Vector2(16,-3),Vector2(10,7),Vector2(-11,7)],ink)
			box(-13,9,24,2,badge)
			box(2,-10,8,9,ink)
			if _cargo=="ballast":
				box(-12,-10,12,8,badge)
				box(-9,-14,6,4,badge)
			else:
				draw_polyline([Vector2(-15,-9),Vector2(-8,-9),Vector2(-5,0)],badge,2.,true)
		else:
			box(-14,3,28,3,ink)
			for x in [-9,9]:draw_circle(Vector2(x,8),3.,ink,true,-1.,true)
			if _cargo=="ferry_cart":
				slab(Rect2(-11,-7,22,9),badge,3)
				box(-3,-10,6,4,badge)
			else:
				slab(Rect2(7,-6,8,8),ink,2)
				if _cargo=="shutter":
					for y in [-9,-5,-1]:box(-14,y,18,3,badge)
				else:
					box(-14,-8,4,11,ink)
					for x in [-12,-6,0]:
						draw_line(Vector2(x,-7),Vector2(x+4,1),badge,2.,true)
						draw_line(Vector2(x,1),Vector2(x+4,-7),badge,2.,true)
		draw_set_transform_matrix(_zone)

	# Don't offer Infinite on a site without an Overtime book.
	var actions:=false
	func _contract()->int:return -1 if actions else super()
	func route_name()->String:return "FIELD STOPS"
	func objective_line()->String:
		return "FIELD TEST    /    HOLD %d WAVES    •    2 STARS AT 12 %s    •    3 AT 18"%[game.waves.size(),_stock()]
	func result_actions(retry:bool,following:String,route_text:String,extra:String):
		actions=true
		super(retry,following,"FIELD STOPS" if route_text else "",extra)
		actions=false

func _boot():
	board.free()
	board=Desk.new()
	# The stock Stage allocates these before it enters the tree.
	for child in [rigs.terrain,rigs.dust.veils,rigs.dust,rigs.pass_world,rigs.world,rigs.portraits,rigs.contacts]:
		if is_instance_valid(child) and not child.get_parent():child.free()
	rigs.free()
	rigs=LocalStage.new()
	signals=ReserveSignal.new()
	# No old local test contracts in the sandbox.
	contracts_open=false
	line_issue=func(_state,_legacy):pass
	super()

func contract_title()->String:return "Field test"

func local_status(_state:Game)->String:return "Direct duty"

func instructions(state:Game)->String:
	return state.dispatch().get("brief","Cover the route into the depot.")

func entries()->Dictionary:
	return {"Campaign":"Hold the depot through the final machine."}

# Time the same callback as play. No synthetic step or script-only substitute.
var measuring:=false
var update_us:=0
func _process(delta:float)->bool:
	if not measuring:return super(delta)
	var started:=Time.get_ticks_usec()
	var done:=super(delta)
	update_us=Time.get_ticks_usec()-started
	return done

# The cut cart has its own travelling hitch. All other portable rig
# strokes use the shared moving rope, including chases beyond the bend.
func show_step(dt:float):
	if rigs.lines:
		for event in g.events:
			if event.kind!="act" or event.type not in ["gang","capstan"]:continue
			for enemy in g.enemies:
				if enemy.id!=event.target_id:continue
				if event.type!="gang" or enemy.type!="chain":rigs.lines.released(event,elapsed)
				break
	super(dt)
	_fleet_paint()

# Borrow the study pigments, not its detached photo materials. Each moving
# cab keeps its own shader for damage, char, variant and hit response.
const Livery=preload("res://test/concepts/field_light.gd")
const Enamel=preload("res://src/district_finish.gd")
const DISTRICTS={"siphon":9,"draw":10,"registry":11,"ferry":12}

func _wear(shell:Node3D,job:String,stop:String):
	if not shell or job=="chief" or shell.has_meta("survey_paint"):return
	var at:int=DISTRICTS[stop]
	var row:Array=Livery.BOOK[at]
	# Reassign study stock (e.g. the armoured ferry) to its field district
	# before weathering. This keeps shared plate and cloth separate per stop.
	Enamel.dress(shell,job,stop)
	var stamped:={}
	for piece:MeshInstance3D in shell.find_children("*","MeshInstance3D",true,false):
		var coat:=piece.material_override as ShaderMaterial
		if not coat or coat.shader!=Enamel.ENAMEL or coat in stamped:continue
		if coat.get_shader_parameter("depot_staff"):continue
		for i in 3:
			coat.set_shader_parameter(["shop_red","shop_blue","fallout"][i],Enamel._pigment(row[i+6]))
		coat.set_shader_parameter("deposit",row[9])
		coat.set_shader_parameter("brine",at in [11,12])
		stamped[coat]=true
	shell.set_meta("survey_paint",at)

func _fleet_paint():
	var district:String=g.map.id
	if district not in DISTRICTS:return
	for e in g.enemies:
		var shell=rigs.instances.get(e.id)
		if not shell:shell=rigs.travellers.returns.fixtures.get(e.id)
		if not shell:shell=rigs.travellers.relief.fixtures.get(e.id)
		if not shell and "fleet" in rigs.scenery:shell=rigs.scenery.fleet.get(e.id)
		if shell is Array:
			for member in shell:_wear(member,e.type,district)
		elif shell:_wear(shell,e.type,district)
