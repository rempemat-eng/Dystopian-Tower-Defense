extends "res://src/regional/yard.gd"
## Shared controller for the upper line. Keep the active campaign book
## when replacing the display and stage for local equipment.
class ReserveSignal extends "res://src/regional/feel/signals.gd":
	var pin:=Vector3.ZERO
	func sync(site:Node3D,state:Game):
		var gate:Vector2=state.map.DEPOT
		pin=site.stock_pin() if site.has_method("stock_pin") else Vector3(gate.x,1.24,gate.y)

	func _shortfall(board,state:Game):
		var tip:=Map.screen(Map.projected_foot(pin))
		Notes.loss(board,state,tip,state.map.DEPOT.y<pin.z,amount,age,travel(age))

class LocalStage extends Stage:
	const Powder=preload("res://src/regional/gallery/powder.gd")
	# The uninsulated yards berth one chassis between arrivals. Its serial
	# selects the same donor parts as a normal spawn. Store it outside the
	# live dictionary so targeting, picking, shadows and contacts ignore it.
	var waiting:Delivery
	var ticket:=-1
	var manifest:=-1
	var previous:=-1

	func _obtain(id:int,key:String,serial:int)->Delivery:
		if id==ticket and is_instance_valid(waiting) and key==waiting.van.key and serial==id and not instances.has(id):
			var rig:=waiting
			waiting=null
			ticket=-1
			instances[id]=rig
			_size(rig,id)
			rig.show()
			return rig
		return super(id,key,serial)

	func _berth(game:Game):
		var next:=game._next_id
		if is_instance_valid(waiting) and (manifest!=game.get_instance_id() or ticket!=next or game.phase!="wave"):
			waiting.queue_free()
			waiting=null
			ticket=-1
		manifest=game.get_instance_id()
		var just_arrived:=previous!=next
		previous=next
		if just_arrived or waiting or game.phase!="wave" or game._spawn_in<.17 or instances.has(next):return
		var sequence:String=game.dispatch().formation
		if game._cursor>=sequence.length():return
		var key:String=game.convoy[sequence[game._cursor]].type
		if key not in ["buggy","bike","hauler","scrapper"]:return
		waiting=super._obtain(next,key,next)
		ticket=next
		waiting.hide()
		instances.erase(next)
		var region:int=DISTRICTS[game.map.id]
		Livery.finish(waiting,region,key)
		waiting.set_meta("survey_paint",region)

	var hauls:=preload("res://src/regional/return/fleet/hauls.gd").new()
	func sync(game:Game,time:float):
		var dt:=maxf(0.,time-_last_time)
		super.sync(game,time)
		if game.map.id in ["beds","zero","taps"]:_berth(game)
		if game.map.id in ["gallery","taps"]:
			hauls.sync(world,game,time,dt)

	func regional_finish()->Shader:return Livery._paint_shop()

	func stage_local(state:Game):
		super(state)
		if state.map.id=="ferry":climate="coast"
		elif state.map.id=="gallery":climate="snow"

	func _vehicle(e:Dictionary,time:float,dt:float):
		# The local road owns the folding shutters and ferry crane.
		if e.get("machine",e.type) in ["ward","ballast","lineboat","ferry_cart","clearing","cornice","manifold","mainhead"]:return
		super(e,time,dt)
		if climate=="snow":
			var delivery=instances.get(e.id)
			if delivery is Delivery and (_quality==2 or delivery.van.has_meta(Powder.Key)):
				Powder.animate(delivery.van)

class Desk extends Board:
	func _build_role(job:String)->String:
		if job=="bore":return "Pierce"
		if job=="ball":return "Shove"
		if job=="ferry_hand":return "Cross"
		return super(job)

	func _register_icon(cell:int,center:Vector2,span:int,opacity:=1.):
		if _cargo not in ["lineboat","ballast","ferry_cart","shutter","ward","clearing","cornice","manifold","mainhead"]:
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
			if _cargo in ["clearing","cornice"]:
				slab(Rect2(-10,-8,15,11),ink,2)
				draw_colored_polygon([Vector2(7,-8),Vector2(14,2),Vector2(7,4)],badge)
				if _cargo=="cornice":
					for x in [-11,-6]:box(x,-13,3,8,badge)
				else:box(-13,-3,7,5,badge)
			elif _cargo in ["manifold","mainhead"]:
				slab(Rect2(6,-7,8,10),ink,2)
				for x in [-14,-4]:slab(Rect2(x,-5,9,8),badge,3)
				if _cargo=="mainhead":
					box(5,-10,10,3,badge)
					box(-9,-12,3,8,ink)
			elif _cargo=="ferry_cart":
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

var plant:=preload("res://src/regional/line/site_sound.gd").new()

func _boot():
	var old=board
	board=Desk.new()
	board.bind_line(old.line_book,old.line_index)
	old.free()
	# The stock Stage allocates these before it enters the tree.
	for child in [rigs.terrain,rigs.dust.veils,rigs.dust,rigs.pass_world,rigs.world,rigs.portraits,rigs.contacts]:
		if is_instance_valid(child) and not child.get_parent():child.free()
	rigs.free()
	rigs=LocalStage.new()
	signals=ReserveSignal.new()
	super()
	plant.fit(audio,g.map.id)

func instructions(state:Game)->String:
	return state.dispatch().get("brief","Cover the route into the depot.")

func entries()->Dictionary:
	return {"Campaign":"Hold the depot through the final machine."}

# The cut cart has its own travelling hitch. All other portable rig
# strokes use the shared moving rope, including chases beyond the bend.
func show_step(dt:float):
	if dt>0. and audio:
		for cue in plant.cues(g,elapsed):sound(cue)
	if rigs.lines:
		for event in g.events:
			if event.kind!="act" or event.type not in ["gang","capstan"]:continue
			for enemy in g.enemies:
				if enemy.id!=event.target_id:continue
				if event.type!="gang" or enemy.type!="chain":rigs.lines.released(event,elapsed)
				break
	super(dt)
	paint_fleet(rigs,g)

# Borrow the study pigments, not its detached photo materials. Each moving
# cab keeps its own shader for damage, char, variant and hit response.
const Livery=preload("res://src/regional/return/fleet/field_light.gd")
const DISTRICTS={"siphon":9,"draw":10,"registry":11,"ferry":12,"beds":13,"gallery":14,"zero":15,"taps":16}

static func _wear(shell:Node3D,job:String,stop:String):
	if not shell or job=="chief" or shell.has_meta("survey_paint"):return
	var at:int=DISTRICTS[stop]
	Livery.finish(shell,at,job)
	shell.set_meta("survey_paint",at)

static func paint_fleet(stage:LocalStage,state:Game):
	var district:String=state.map.id
	if district not in DISTRICTS:return
	if district=="siphon":
		for cart in stage.scenery.carts.values():_wear(cart,"chain",district)
	for wreck in state.wrecks:
		if not wreck.get("cart",false):_wear(stage.instances.get((1 << 32)+wreck.id),"hauler",district)
	for e in state.enemies:
		var shell=stage.instances.get(e.id)
		if not shell:shell=stage.travellers.returns.fixtures.get(e.id)
		if not shell:shell=stage.travellers.relief.fixtures.get(e.id)
		if not shell and "fleet" in stage.scenery:shell=stage.scenery.fleet.get(e.id)
		if shell is Array:
			for member in shell:_wear(member,e.type,district)
		elif shell:_wear(shell,e.type,district)

func _reset():
	super()
	if g.phase=="build" and g.towers.is_empty():
		chosen=g.loadout[0]
		say("Place your first crew on clear ground.")
