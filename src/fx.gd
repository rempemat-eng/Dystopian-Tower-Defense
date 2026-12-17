extends Node2D
const Frame=preload("res://src/window_frame.gd")
## All particles are a function of simulation age. Pausing and changing speed
## affect debris, smoke and damage cues together, without per-particle nodes.
const Survey = preload("res://src/survey.gd")
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const Exchange = preload("res://src/exchange_fx.gd")
const BossSignals = preload("res://src/boss_signals.gd")
const STENCIL = preload("res://art/fonts/barlow-900.ttf")
const FONT = preload("res://art/fonts/barlow-condensed.ttf")
const KEYLINE := Color("0e1213")
const INK := Color("181e20")
const ASH := Color("55585a")
const SAND := Color("cba573")
const EARTH := Color("906141")
const EMBER := Color("eb704a")
const GOLD := Color("eac05c")
const LIGHT := Color("eee9da")
const ICE := Color("85d4c5")
const COPPER := Color("c56f43")
const BRASS := Color("d4a654")
const STEEL := Color("cdcbb8")
const STEAM := Color("deebeb")
const SKY := Color("548891")
@onready var app = get_parent()
var occupied: Array[Rect2] = []
var bars := {} # Last frame's hit boxes keep a small bar inspectable.
var _faces: Array[Rect2] = []
var _density := PackedVector2Array()
var _weights := PackedFloat32Array()
var _samples := 0
var _focus := {}
var _firing := {}
var _inspect := -1
var _rewards: Array[Dictionary] = []
var _drivers := {}
var _first: Array[Dictionary] = []
var _rest: Array[Dictionary] = []
var _receipts: Array[Dictionary] = []
# Two rolling receipt buffers keep a completed pull on the same fairlead
# through a sale or refit. Only mounts with a live receipt survive a frame.
var _paid_reels:={}
var _last_reels:={}
var _quad := PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
const Edge=preload("res://src/particle_edge.gd")
const Chips=preload("res://src/road_debris.gd")
const RoadKit=preload("res://src/spell_fx.gd")
var _edge:=Edge.new(4)
var _nut_edge:=Edge.new(6)
var _hex := PackedVector2Array()
var _jet := PackedVector2Array()

const EMPTY := {}
const METAL := [Color("503528"),Color("322d27"),Color("3c4140"),Color("685342")]
const LOST := {"theft":"STOLEN","crush":"CRUSHED","drop":"RELEASED"}
const NEAR_X := [0,-7,7]
const NEAR_Y := [0,-8,-16]
const DEBRIS := [32,88,180]
const PERCENT := [32,64,100]
var tier := 2
var _particles := 0

# One shared allowance for secondary smoke, sparks and loose metal. The
# main trace, impact ring, brake lamps and gameplay signals bypass it.
func _count(wanted: int) -> int:
	var affordable := mini(DEBRIS[tier]-_particles,ceili(wanted*PERCENT[tier]*.01))
	_particles += affordable
	return affordable

static func _notches() -> Array[int]:
	var values: Array[int] = []
	var value := Game.WRECK_BASE
	while value < Game.WRECK_CAP:
		var gain := Game.crossing_gain(value)
		if gain <= 0: break
		value += gain
		values.append(value)
	return values

var _steps := _notches()

const BRAKE := Color("fa4937")
const SALT := Color("e1eae3")
const FOAM := Color("8bd6d3")
const WATER := Color("397989")

# Use the same live joints as the baked models, even on off-centre mounts.
const Depots:=preload("res://src/depots.gd")
static func _muzzle(type: String, level: int, branch:=-1, angle:=0.) -> Vector3:
	return Depots.origin(type,level,branch,angle)*Map.tower_scale()

# One reusable draw surface lets the loose nuts travel over the HUD. No
# extra objects per kill and no income logic in the animation.
var flights := Node2D.new()

func _ready() -> void:
	var print_material:=ShaderMaterial.new()
	print_material.shader=preload("res://src/impact_finish.gdshader")
	material=print_material
	_hex.resize(6)
	_jet.resize(11)
	add_child(flights)
	flights.z_index = 1
	flights.draw.connect(_fly_scrap)

# The high diffuse fill on these two dry yards compresses the tonal range.
# Trim only the ends of the shared print curve, on both physical layers.
func set_stock(site:String,world:ShaderMaterial):
	var fill:Vector2={"deadwater":Vector2(.021,.053),"mill":Vector2(.043,.007)}.get(site,Vector2.ZERO)
	if world:world.set_shader_parameter("fill_trim",fill)
	if material:material.set_shader_parameter("fill_trim",fill)

func _process(_dt: float) -> void:
	# Erase the last flight on the first empty frame, then leave this canvas
	# untouched between volleys.
	if _rewards or app.effects: flights.queue_redraw()

# Pivot heights use the vehicle's fitted vertical scale. The gauges and
# labels themselves stay in logical pixels, independent of camera tilt.
static func _cab_lift()->float:
	return Map.lift(.3*Map.vehicle_height()).y

static func _impact_lift(fx:Dictionary)->float:
	return Map.glider_lift(fx.get("flight",1.)) if fx.get("flying",false) else _cab_lift()

static func _paid(fx: Dictionary) -> bool:
	return fx.kind in ["kill","salvage","sell"] and fx.value > 0

static func _flight_point(start: Vector2, finish: Vector2, t: float) -> Vector2:
	var progress := smoothstep(.08,.82,t)
	var elbow := Vector2(lerpf(start.x,finish.x,.29),maxf(74.,start.y*.18))
	return start.bezier_interpolate(start+Vector2(25,-minf(130,start.y*.56)),elbow,finish,progress)

func _fly_scrap() -> void:
	if app.modal != "":
		return
	var destination := flights.to_local(app.overlay.to_global(app.overlay.SCRAP_POSITION))
	for fx in _rewards:
		if not _paid(fx):
			continue
		var t := clampf(fx.age/fx.duration,0.,1.)
		if t < .08:
			continue
		if t >= .82:
			var f := (t-.82)/.18
			# A short strike against the two sides of the ledger stamp.
			for side:float in [-1.,1.]:
				var tab:=destination+Vector2((11.+4.*f)*side,0)
				flights.draw_line(tab-Vector2(0,4),tab+Vector2(0,4),Color(GOLD,1-f),1.65,true)
			continue
		var start := Map.actor(fx)-Vector2(0,Map.glider_lift(fx.get("flight",1.)) if fx.get("flying",false) else Map.lift(.52).y)
		if fx.kind=="salvage" and _paid_reels.has(fx.get("reel",-1)):
			if t<RETURN_END:continue
			start=_attachment(_paid_reels[fx.reel])
			t=remap(t,RETURN_END,.82,.08,.82)
		var tip := _flight_point(start,destination,t)
		var trail := _flight_point(start,destination,t-.022)
		var tail := tip.move_toward(trail,21)
		flights.draw_line(tail,tip,Color(INK,.46),4,true)
		flights.draw_line(tail,tip,Color(GOLD,.83),2,true)
		# A hollow stamped hex nut echoes the counter, with a glint on the
		# upper edge as it rolls over. A whole wreck gets the larger part.
		var r := (8 if fx.kind == "salvage" else 6)*minf(1,(t-.08)*12)
		if r < 2: continue
		for i in 6:
			_hex[i] = tip + Vector2.from_angle(t*9+i*PI/3.)*r
		flights.draw_circle(tip,r+1.4,INK,true,-1.,true)
		_nut_edge.paint(flights,_hex,GOLD)
		flights.draw_line(_hex[0],_hex[1],LIGHT,2,true)
		flights.draw_circle(tip,r*.44,INK,true,-1.,true)

# Estimate crowding in screen space: an empty bend stays quiet even when
# the other side of the map is jammed. The falloff avoids grid boundaries.
static func _point(item: Dictionary) -> Vector2:
	return Map.actor(item)

func _pressure(p: Vector2) -> float:
	var score := 0.0
	for i in _samples:
		var distance := p.distance_squared_to(_density[i])
		if distance < 128*128:
			score += _weights[i]*(1.0-distance/(128*128.0))
			if score >= 4.5: return 1.
	return smoothstep(2.25,4.5,score)

func _survey(game: Game) -> void:
	_samples = 0
	var capacity: int = game.enemies.size()+game.towers.size()+game.wrecks.size()+app.effects.size()
	if _density.size() < capacity:
		_density.resize(maxi(capacity,2*_density.size()))
		_weights.resize(_density.size())
	_faces.clear()
	_focus = EMPTY
	_inspect = -1
	var cursor := to_local(app.cursor)
	var nearest := 20.0*20.0
	for e in game.enemies:
		if absf(e.x) > -Game.VISIBLE_FROM: continue
		var p := _point(e) - Vector2(0,Map.glider_lift(e.get("flight",1.)) if e.type=="kite" else Map.lift(.41*Map.vehicle_height()).y)
		var d := p.distance_squared_to(cursor)
		if bars.has(e.id) and bars[e.id].has_point(cursor): d = 0.0
		if d < nearest:
			nearest = d
			_inspect = e.id
		_density[_samples] = p
		_weights[_samples] = 1.
		_samples += 1
		_faces.append(Rect2(p-Vector2(15,9),Vector2(30,18)))
	bars.clear()
	_locks.clear()
	_signs.clear()
	for tower in game.towers:
		if tower.type=="sight" and tower.get("focus",0)>0:_locks[tower.lock]=true
		if app.selected == tower.id: _focus = game._target(tower)
		var p := _point(tower)
		_density[_samples] = p-Vector2(0,15)
		_weights[_samples] = .65
		_samples += 1
		_faces.append(Rect2(p-Vector2(15,35),Vector2(30,49)))
	for w in game.wrecks:
		var p := _point(w)
		_density[_samples] = p
		_weights[_samples] = 1.
		_samples += 1
	for fx in app.effects:
		if fx.kind != "shot": continue
		var p := Map.screen(Vector2(fx.tx,fx.tz))-Map.lift(fx.get("target_height",0.))
		_density[_samples] = p
		_weights[_samples] = .42*(1.-fx.age/fx.duration)
		_samples += 1
	if game.enemies.size()+game.wrecks.size() < 5 and app.effects.size() < 5:
		_samples = 0

func _urgent(e: Dictionary) -> bool:
	if e.get("foreman",false) or e.type == "boss" or e.hook >= 0 or e.tow >= 0 or Exchange.rebuilding(e): return true
	if e.id == _inspect or e.id == _focus.get("id",-1): return true
	# Estimate the last two seconds at normal pace, including the sky route.
	var g: Game = app.game
	var speed: float = e.speed * (g.map.glide_ratio(g.wave) if e.type == "kite" else 1.0)
	return g.map.distances.back() - e.distance <= 2.*speed

# Place the paint on the actual end of the traffic path. The tank itself
# stands beside the road, on a different side of the lane at each depot.
const Notes=preload("res://src/field_notes.gd")
const GatePaint=preload("res://src/gate_paint.gd")
const Reserve=preload("res://src/reserve.gd")

static func gate_position(map:Map)->Vector2:
	return Map.screen(map.road.back())

func _depot(game:Game)->void:
	var gate:=gate_position(game.map)
	var rig=app.get("rigs")
	if not rig or not rig.get("receiving") or game.phase=="lost":return
	var gauge:Rect2=rig.receiving.gauge_area()
	var south:=gate.y<gauge.get_center().y
	var point:=Vector2(gauge.get_center().x,gauge.end.y if south else gauge.position.y)
	var age:=INF
	for e in app.effects:
		if e.kind=="leak" and e.get("lost",e.value)>0:age=minf(age,e.age)
	if is_finite(age):
		var lost:=0
		for e in app.effects:
			if e.kind=="leak" and e.age-age<.43:lost+=int(e.get("lost",e.value))
		var ticket:Rect2=Notes.loss(self,game,point,south,lost,age,smoothstep(.04,.33,age))
		occupied.append(ticket.grow(3.))
		return
	# A depot is identified once on arrival, or again when inspected.
	# Moving traffic, empty stocks and a held crew have priority.
	if app.get("overlay") and app.overlay.self_modulate.a<.05:return
	if app.chosen or app.selected>=0 or app.modal!="":return
	var pointer:Vector2=app.cursor-position
	if not (game.phase=="build" and game.wave==1) and not gauge.grow(12).has_point(pointer):return
	var rect:=Rect2((point+Vector2(-38,13 if south else -37)).round(),Vector2(76,23))
	if Notes.AREA.encloses(rect) and _free(rect):
		Notes.leader(self,point,rect,Reserve.ink(game.reserve_id))
		Notes.tag(self,rect,"DEPOT",Reserve.ink(game.reserve_id))
		occupied.append(rect)

func _draw() -> void:
	_edge.half_pixel=.5/maxf(.5,get_screen_transform().get_scale().x)
	_nut_edge.half_pixel=_edge.half_pixel
	var game: Game = app.game
	var time: float = app.clock
	var spare:=_last_reels
	_last_reels=_paid_reels
	_paid_reels=spare
	_paid_reels.clear()
	occupied.clear()
	_particles = 0
	_surface(game.map.palette)
	_survey(game)
	if game.phase=="build" and game.wave==1 and not app.chosen and app.selected<0 and (not app.get("overlay") or app.overlay.self_modulate.a>.05):
		GatePaint.show(self,game,time,true)
	_depot(game)
	# The tank is a physical sign. Reserve its screen footprint before
	# position-dependent receipts compete for the space above the gate.
	var board=app.get("rigs")
	if board and board.get("receiving"):occupied.append(board.receiving.gauge_area())
	preload("res://src/stage_plate.gd").paint(self,game)
	if game.map.equipment.has("pockets"):preload("res://src/tide_signs.gd").paint(self,app)
	if game.spill:_wash(game)
	RoadKit.paint(self,game)
	_drivers.clear()
	_firing.clear()
	_first.clear()
	_rest.clear()
	var prefs = app.get("prefs")
	var contrast: bool = prefs != null and prefs.get("colorblind")
	for e in game.enemies:
		if Exchange.rebuilding(e):
			_brakes(e,time)
			_drivers[e.id] = e
		else:
			_dust(e,time)
			if e.type == "scrapper" and (e.hook != -1 or e.tow != -1):
				_drivers[e.id] = e
		_damage(e,time)
		if e.get("burn",0.)>0.: _embers(e,time)
		if game.line_contract>=0:
			var flags:=conditions(game,e,_locks.has(e.id))
			if flags:_signs[e.id]=flags
		if e.type == "boss": continue
		if _urgent(e):
			_first.append(e)
		elif e.hp < e.max_hp or _heat(e)>0 or e.marked or _signs.has(e.id) or e.get("spot",0.)>0.:
			_rest.append(e)
	for w in game.wrecks: _smoke(w, time)
	for fx in app.effects:
		var p := _point(fx)
		var t := clampf(fx.age / fx.duration, 0, 1)
		match fx.kind:
			"shot":
				if not fx.get("jump",false) and fx.has("tower_id"):
					# Several traces can coexist. Keep the most recent stroke
					# even when the pool recycles an older slot out of order.
					var strength := 1.-smoothstep(.48,1.,t)
					_firing[fx.tower_id] = maxf(strength,_firing.get(fx.tower_id,0.))
				_shot(fx,p,t)
			"act":_work(fx,t)
			"impact":
				if fx.type=="mortar":_shell_cloud(p,fx.age,_pressure(p),Chips.seed_for(fx.x,fx.z))
				else:_shock(p,t,fx.radius,_pressure(p))
			"detonate","breach": RoadKit.end_effect(self,fx,p)
			"returned": Exchange.restart(self,p,t)
			"crane": Exchange.hoist(self,p,t)
			"kill": _blast(p,t,_impact_lift(fx),Chips.seed_for(fx.x,fx.z))
			"build", "upgrade", "sell": _construction(p, fx.kind, t)
			"salvage": _pickup(fx,p,t)
			"wash":
				# Keep the protected cargo readable through a small fan of spray.
				var spray:=p-Map.lift(.23)
				_sparks(spray, Vector2.UP,t,FOAM,9,22.)
				_streak(spray-Vector2(8,0),spray+Vector2(8,0),2.,Color(STEAM,1.-t))
			"drop": _snap(p,t)
			"crush","plate": _breakup(p,t,fx.kind=="plate",Chips.seed_for(fx.x,fx.z))
			"shunt":_bumper(p,t,fx.get("angle",0.))
			"rush","jam": _skid(p,t,fx.kind == "rush")

	# Physical lines live in the 3D world. Reserve space for the actual hulls.
	# Reserve decisions before any routine stat bars or income captions.
	for w in game.wrecks:
		if _drivers.has(w.owner):
			var driver: Dictionary = _drivers[w.owner]
			if Exchange.rebuilding(driver): Exchange.weld(self,w,driver)
		var hull:=_point(w).round()
		var price:=_price_at(hull)
		occupied.append(Rect2(hull-Vector2(21,13),Vector2(42,30)).merge(Rect2(price-Vector2(17,10),Vector2(36,21))))
	for e in game.enemies:
		if e.type != "boss": continue
		if e.warning > 0 or e.rush > 0: BossSignals.paint(self,e,time)
		if e.get("trial","")!="train" and not e.rush and e.armor<=4 and BossSignals.warning(game,e)!="miss":
			_entry_name(game.map,e)
		_health(e,contrast,true)
	var pointed:Dictionary=app.wreck_at(app.cursor) if game.wrecks and app.has_method("wreck_at") else EMPTY
	for w in game.wrecks: _wreck(w,_drivers.get(w.owner,EMPTY),time,contrast,is_same(w,pointed))
	var cursor := to_local(app.cursor)
	for tower in game.towers:
		var hovered := cursor.distance_squared_to(_point(tower)+Vector2(19,15)) < 12*12
		_priority(tower,app.selected == tower.id,hovered)
	for e in _first: _health(e,contrast,true)
	_payments(app.effects,true)
	for fx in _rewards:
		if fx.kind not in ["kill","strip"]: _reward(fx)
	if game.fan and app.get("wind"): occupied.append_array(app.wind.markers)
	for e in _rest: _health(e,contrast,false)
	for fx in _rewards:
		if fx.kind in ["kill","strip"]: _reward(fx)

static func _aim_reason(game:Game, t: Dictionary, target: Dictionary) -> String:
	if t.type=="comb":
		if not t.get("strip",{}):return "NO ROAD"
		if t.get("retracted",false):return "FLOODED"
		if t.teeth<=0:return "RESET"
		if t.get("deploy",1.)<.999:return "LAYING"
		if t.level==3 and t.branch==1:return "HEAVY"
		return "%d / %d"%[t.teeth,t.level+2]
	if not target.is_empty():
		var rank:=game._specialty(t,target)
		if rank:
			match t.type:
				"sight": return "LOCK" if rank==2 else "IN LINE"
				"watch": return "OPEN CUT" if rank==3 else ("HOOK" if rank==2 else "SPOTTED")
				"flak": return "GLIDER"
				"rack": return "WARNING" if rank==2 else "HEAVY"
				"mortar": return "OPEN CUT"
				"winch":
					if rank!=2:return "MARK HEAVY"
					return "CUT CABLE" if Game.Crews.reachable_hook(game,t,target) else "PICKER"
	return t.priority.to_upper()

static func _priority_axis(priority: String) -> Vector2:
	match priority:
		"smart":return Vector2(.70710678,-.70710678)
		"last": return Vector2.LEFT
		"strongest": return Vector2.UP
		"weakest": return Vector2.DOWN
	return Vector2.RIGHT

static func _visible_anchor(p:Vector2) -> bool:
	return Map.magnification<=1.001 or Rect2(0,48-Frame.extra,1280,602+2.*Frame.extra).has_point(p)

func _priority(t: Dictionary, selected: bool, hovered: bool) -> void:
	if not _visible_anchor(_point(t)):return
	if not selected and not hovered:return
	var base:=_point(t).round()
	var caption:=Survey.stamp(_aim_reason(app.game,t,_focus if selected else EMPTY))
	const TYPE_SIZE:=12
	var width:=ceili(FONT.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,TYPE_SIZE).x)+6
	var span:=Map.pixels().x*Map.tower_scale()
	var cap:=Map.lift(Depots.height(t.type,t.level,t.branch)*Map.tower_scale()).y+.42*span
	# Try the dry side of the platform before allowing the label allocator
	# to move the stencil up. Anchor the line on metal at every zoom.
	var side_tag:=base.y-cap-4.<78.
	var offset:=Vector2(width*.5+(span*.98 if side_tag else 7.),0 if side_tag else -cap-4.)
	var left:=base+Vector2(-offset.x,offset.y)
	var right:=base+offset
	var half:=Vector2(width*.5,11)
	var prefer_left:=right.x+half.x>1277 or (not _free(Rect2(right-half,half*2)) and _free(Rect2(left-half,half*2)))
	var pos:=_label_slot(left if prefer_left else right,width)
	var sign_x:float=-1. if prefer_left else 1.
	var tip:=pos+Vector2(width-4 if prefer_left else -1,-5)
	var attach:=base+Vector2(4*sign_x,-cap*.62) if not side_tag else base+Vector2(span*.48*sign_x,0)
	if tip.distance_squared_to(attach)<pow(maxf(55.,span),2):
		draw_line(attach,tip,KEYLINE,2.2,true)
		var paint:=preload("res://src/union_mark.gd")
		var colour:Color=paint.tint(t.type) if t.type in paint.DEPTS else Survey.PAPER
		draw_line(attach,tip,colour,1.,true)
	draw_string_outline(FONT,pos,caption,HORIZONTAL_ALIGNMENT_LEFT,width,TYPE_SIZE,3,KEYLINE)
	var warmth:float=_firing.get(t.id,0.)
	draw_string(FONT,pos,caption,HORIZONTAL_ALIGNMENT_LEFT,width,TYPE_SIZE,Survey.PAPER.lerp(GOLD,warmth))

# Torn wisps at the scale of a wheel. The two planes share the effect pool.
func _puff(at:Vector2,size:float,color:Color):
	# A feathered alpha stamp, never a filter over the rendered scene.
	var r:=maxf(1.,size*1.37)
	draw_texture_rect(_steam_density(),Rect2(at-Vector2.ONE*r,Vector2.ONE*2.*r),false,color)

var _road_dust := SAND
var _road_chip := EARTH
const _MARGIN := Rect2(-128,-128,1536,976)

func _surface(palette: Dictionary) -> void:
	_road_dust = palette.get("foam",palette.get("chalk",palette.get("halite",SAND)))
	_road_chip = palette.get("slate",palette.get("iron",EARTH))

# The ridge itself is in the depth-tested road scene. The vents, fracture
# lip and two rising survey strokes remain readable at Fit and at Play.
const DrillTrail=preload("res://src/drill_trail.gd")
func _dig(e:Dictionary,time:float):
	var m=app.game.map
	var lift:=Map.lift(e.get("height",0.))
	var tooled:=Map.actor(e)
	var scale:=Map.model_scale()
	if not e.burrowed:
		var tracks=app.rigs.drill_trail
		if tracks and tracks.runs.has(e.id):
			var run:Dictionary=tracks.runs[e.id]
			_throw_dirt(Map.screen(Game.Drill.at(m,e,run.tip))-lift,time-run.at,e.angle,true)
		return
	var exit:=DrillTrail.forecast(e)
	var vent:=Map.screen(Game.Drill.at(m,e,exit))-lift
	var age:float=Game.Drill.SECONDS-e.dig_time
	var entry:=Map.screen(Game.Drill.at(m,e,e.dig_start))-lift
	_throw_dirt(entry+Vector2.from_angle(e.angle)*Map.pixels()*.67,age,e.angle,false)
	var ochre:=EARTH.lerp(_road_dust,.3)
	var last:=tooled
	for i in range(ceili(e.distance*6.),ceili(exit*6.)+1):
		var grain:=sin(i*34.73)
		var at:=clampf((i+.22*grain)/6.,e.distance,exit)
		var next:=Map.screen(Game.Drill.at(m,e,at))-lift
		var side:=last.direction_to(next).orthogonal()
		var kink:=next+side*(grain*2.45*scale)
		var strength:=clampf(1.-(at-e.distance)*.23,.3,1.)
		draw_line(last+Vector2.UP*scale,kink+Vector2.UP*scale,Color(SAND,.55*strength),1.1*scale,true)
		draw_line(last,kink,Color(KEYLINE,.94*strength),maxf(1.,1.8*scale*strength),true)
		if i%3==0:
			var fork:=kink+side*scale*(5.+3.*strength)*signf(grain)
			draw_line(kink,fork,Color(INK,.9*strength),scale,true)
			draw_line(fork,fork+(kink-last)*.65,Color(INK,.7*strength),.76*scale,true)
		last=kink
	for i in 9:
		var life:=fposmod(time*1.87+i*.341,1.)
		var at:=vent if i<4 else tooled
		var pos:=at+Vector2(cos(i*7.81)*(5.+life*6.),-life*13.)*scale
		_puff(pos,scale*(4.+life*5.),Color(ochre.lerp(SAND,life),.81*(1.-life)))
	var r:=maxf(8.,scale*11.)
	for side:float in [-1.,1.]:
		var offset:=Vector2(side*r,0.)
		draw_line(vent+offset*.58,vent+offset*1.35,KEYLINE,3.2,true)
		draw_line(vent+offset*.58,vent+offset*1.35,GOLD,1.55,true)
	var pulse:=fposmod(age*2.1,1.)
	for i in 2:
		var ink:=PackedVector2Array()
		var point:=vent-Vector2(0,r*(.68+i*.53+.27*pulse))
		ink.append(point+Vector2(-.52,.36)*r)
		ink.append(point)
		ink.append(point+Vector2(.52,.36)*r)
		draw_polyline(ink,KEYLINE,4.4,true)
		draw_polyline(ink,LIGHT if i==0 else GOLD,2.2,true)

# Asphalt flakes follow a ballistic arc. The drill throws material back
# from its entry and forward at breakout, then the dust settles in place.
func _throw_dirt(p:Vector2,seconds:float,angle:float,out:bool):
	if seconds>.79 or seconds<0.:return
	var scale:=Map.model_scale()
	var weight:=1. if out else .8
	var t:=seconds/.79
	var axis:=Vector2.from_angle(angle)*(1. if out else -1.)
	for i in 9:
		var drift:=axis.rotated(i*2.43)*Map.plane()*(4.+(9.+i)*sqrt(t))
		var steam:=p+(drift+Vector2(5.*t,-22.*t*weight))*scale
		_puff(steam,(6.+t*12.)*scale,Color(EARTH.lerp(SAND,i*.096),.84*(1.-t)*smoothstep(.0,.14,t)))
	for i in (10+3*tier):
		var fall:=seconds-(i%4)*.037
		var life:=fall/(.32+.046*(i%6))
		if not life>0. or life>=1.:continue
		var scatter:=axis.rotated((i*2.399)+.59)
		var foot:=p+(scatter+axis*.32)*Map.plane()*(10.+i*1.45)*life*scale
		var altitude:=weight*4.*life*(1.-life)*(12.+i*1.46)
		var chip:=foot+Vector2.UP*altitude*scale
		var edge:=scatter.rotated(life*8.4)*scale*(1.7+i%3*.71)
		var side:=edge.orthogonal()*.52
		var alpha:=1.-smoothstep(.76,1.,life)
		draw_line(foot-edge*.61,foot+edge*.61,Color(INK,.49*alpha),1.7*scale,true)
		draw_colored_polygon(PackedVector2Array([chip-edge,chip-side,chip+edge*.66,chip+side*.73]),Color(INK,alpha))
		draw_line(chip-edge,chip-side,Color(SAND,alpha),scale,true)

func _dust(e: Dictionary, time: float) -> void:
	if Game.airborne(e) or absf(e.x) > -Game.VISIBLE_FROM: return
	var p := Map.actor(e)
	if not _MARGIN.has_point(p): return
	_brakes(e,time)
	if _flood and _flood.soaked(e) and not e.has("dig_end"):return
	var swimming: bool = e.get("afloat",false)
	var dirt: bool = e.burrowed
	if e.has("dig_end"):_dig(e,time)
	if dirt and e.get("inspected",false):
		# A listening crew flags the actual underground position. Do not
		# suggest the cab can be hit until it surfaces.
		var post:=p-Vector2(0,17)
		draw_line(p,post,INK,3.)
		draw_line(p,post,GOLD,1.)
		draw_colored_polygon(PackedVector2Array([post,post+Vector2(10,3),post+Vector2(0,6)]),GOLD)
	if dirt and e.has("dig_end"):return
	if tier == 0 and not dirt and not e.jammed and not swimming: return
	var travel := Vector2.from_angle(e.angle)
	var across := travel.orthogonal()*Map.plane()
	travel *= Map.plane()
	var load := _pressure(p)
	var scale := Map.model_scale()
	var rear:Vector2 = p-travel*(e.length*14*scale)
	if swimming:
		# A short wake follows the hull, including when it leaves the bank.
		for side in [-1.,1.]:
			var wave := fmod(time*2.+e.id*.37,1.)
			var tip:Vector2 = rear+across*(side*10.*scale)
			var tail:Vector2 = tip+(across*side*10.-travel*(9.+9.*wave))*scale
			_streak(tip,tail,2.,Color(FOAM,.8-.5*wave))
		return
	# Keep a portion of the shared grit allowance for impacts and recovery.
	if not dirt and _particles >= DEBRIS[tier]*.57: return
	var n := (2+tier*2) if dirt else _count((3 if e.jammed else 2)-roundi(load))
	for i in n:
		var t := fmod(time*(3. if dirt else 2.) + i/float(n) + e.id*.37, 1.)
		var side := across * sin(i*4.6 + e.id)
		if dirt:
			var loc:Vector2 = p - travel * (e.length*3.*scale+18*t) + side*(8+6*t)
			loc.y -= 9*sin(t*PI)
			_puff(loc,3+4*t,Color(_road_chip,.86*(1-t)))
			draw_line(loc-Vector2(0,4),loc+travel*3.1-Vector2(0,2),Color(_road_dust,1-t),2.4,true)
		elif i==0 and (e.jammed or e.length>=2):
			var smoke:Vector2 = rear + Vector2(7*t,-12.*scale-23.*t)-travel*7.*t
			_puff(smoke,2+4*t,Color(INK,.58*(1-t)*(1.-.47*load)))
		else:
			var loc:Vector2 = rear-travel*(18*t)+side*(8*scale+6*t)
			_puff(loc-Vector2(0,8*t),3+t*3,Color(_road_dust,.42*(1-t)*(1.-.62*load)))

# Light positions follow the bumper even when a vehicle cuts onto the shoulder.
static func _lights(e: Dictionary) -> PackedVector2Array:
	if not e.jammed or e.type == "kite" or e.burrowed:
		return []
	var tail := Vector2.from_angle(e.angle)
	var center:Vector2 = Map.actor(e)-tail*(.248 if e.type=="bike" else e.length*.43)*Map.pixels()
	center-=Map.lift((.34 if e.type!="boss" else .53)*Map.vehicle_height())
	if e.type == "bike":
		return [center.round()]
	var wing := tail.orthogonal() * Map.plane() * (11 if e.type == "boss" else 8)*Map.model_scale()
	return [(center+wing).round(), (center-wing).round()]

func _brakes(e: Dictionary, time: float) -> void:
	if e.jammed:
		var across:=Vector2.from_angle(e.angle).orthogonal()*Map.plane()
		var reach:=across*clampf(2.1*Map.model_scale(),1.2,3.3)
		for lamp in _lights(e):
			draw_line(lamp-reach,lamp+reach,INK,2.7,true)
			draw_line(lamp-reach,lamp+reach,BRAKE,1.6,true)
			draw_line(lamp-reach*.75,lamp,Color(LIGHT,.53+.2*sin(time*9)),.9,true)
	if e.exposed>0 and e.type=="crawler":
		# Core drill reveals the burrower's exact position through the soil.
		var p := Map.actor(e)
		for s in [-1.,1.]:
			var q:=p+Vector2(0,s*11)*Map.model_scale()
			draw_line(q-Vector2(5,0),q+Vector2(5,0),Color(GOLD,minf(1,e.exposed*3)),1.4,true)

func _bumper(p:Vector2,t:float,angle:float):
	var dir:=Vector2.from_angle(angle)
	var edge:=dir.orthogonal()*Map.plane()
	var joint:=p-Map.lift(.27)
	if t<.23:
		draw_line(joint-edge*9.,joint+edge*9.,Color(LIGHT,1.-t/.23),2.3,true)
	_sparks(joint,dir,t,BRASS,5,26.)
	for i in _count(4):
		var side:=1 if i%2 else -1
		var toe:=p+edge*side*(7.+t*(24+i*4))-dir*Map.plane()*t*14.
		_puff(toe-Vector2(0.,13.*t),3.+9.*t,Color(_road_dust,.75*(1.-t)))

func _skid(p: Vector2, t: float, rush: bool) -> void:
	var load := _pressure(p)
	for i in _count(10 if rush else 4-roundi(2.*load)):
		var dir := Vector2.from_angle(i*2.4)
		var loc := p + dir*Map.plane()*(18+t*(36 if rush else 11))-Vector2(0,t*15)
		_puff(loc, 4+t*7, Color(_road_dust if i%2 else _road_chip,(1-t)*.64*(1.-.45*load)))

# Follow metres of spline, not a tangent through the centre of a hairpin.
static func _route_marks(segment: int, progress: float, road:Array=[]) -> Array[Vector2]:
	var result: Array[Vector2] = []
	if road.is_empty():road=Map.new().road
	var travel := 0.0
	var mark := 1.45 + progress*.9
	for i in range(segment,road.size()-1):
		var a:Vector2 = road[i]
		var b:Vector2 = road[i+1]
		var length := a.distance_to(b)
		if mark <= travel+length:
			var center := a.move_toward(b,mark-travel)
			result.append(Map.screen(center))
			result.append(a.direction_to(b))
			mark += 1.07
			if result.size() == 6:
				break
		travel += length
	return result

func _outrun(e: Dictionary, time: float) -> void:
	var preparing:bool = e.warning > 0
	var marks := _route_marks(e.segment,fmod(time*(2 if preparing else 5),1.),app.game.map.route(e.get("grade",0)))
	var paint := GOLD if preparing else BRAKE
	for i in range(0,marks.size(),2):
		var p := marks[i]
		var dir := marks[i+1]
		var face := dir*Map.plane()*7
		var half := dir.orthogonal()*Map.plane()*15
		var stripe := PackedVector2Array([p-face-half,p+face,p-face+half])
		draw_polyline(stripe,Color(INK,.78),7,true)
		draw_polyline(stripe,paint,4,true)
		draw_polyline(stripe,LIGHT,1,true)
	if not preparing:
		var p := Map.actor(e)
		var aim := Vector2.from_angle(e.angle)
		for i in 8:
			var t := fmod(time*3.2+i/8.,1.)
			var side := aim.orthogonal() * (16 if i%2 else -16)
			var tarmac := p + Map.plane()*(side-aim*(28+t*45))
			_puff(tarmac - Vector2(0,t*9), 4+t*6, Color(_road_dust,.62*(1.-t)))
			_streak(tarmac,tarmac-aim*Map.plane()*14,1.8,Color(EMBER,1.-t))

# Route identification belongs at the entry. Keep only health, plates
# and immediate actions attached to the travelling machine.
func _entry_name(map:Map,e:Dictionary)->void:
	var d:=GatePaint.approach(map,e.grade)
	if not is_finite(d):return
	var p:=GatePaint.project(map,e.grade,d)
	var facing:=p.direction_to(GatePaint.project(map,e.grade,d+.4))
	var side:=facing.orthogonal()
	if side.y>0.:side=-side
	for sign_ in [1.,-1.]:
		var anchor:Vector2=(p+side*sign_*(Map.pixels().y*.74)).round()
		var box:=Rect2(anchor-Vector2(53,11),Vector2(106,22))
		if box.position.y<84 or box.end.y>608 or not _free(box):continue
		occupied.append(box)
		var nameplate:=BossSignals.caption(e,"")
		var pos:=box.position+Vector2(8,16)
		draw_string_outline(FONT,pos,nameplate,HORIZONTAL_ALIGNMENT_CENTER,90,14,3,INK)
		draw_string(FONT,pos,nameplate,HORIZONTAL_ALIGNMENT_CENTER,90,14,GOLD)
		GatePaint._mark(self,anchor+facing*45.,facing,8.,GOLD)
		return

func _boss_badge(e: Dictionary, bar: Rect2) -> void:
	if e.get("trial","")=="train":
		# The ochre tanks show the actual cargo. The debit follows the
		# reserve still at risk. The white line below is the cab's gauge.
		var pos:=_label_slot(bar.get_center()-Vector2(0,24),106)
		var debit:int=app.game.take_at_gate(e.damage) if app.game.limited() else e.damage
		var text:="DRAW   −%d"%debit if debit else "DEPOT SEALED"
		draw_string_outline(FONT,pos,text,HORIZONTAL_ALIGNMENT_CENTER,106,14,3,INK)
		draw_string(FONT,pos,text,HORIZONTAL_ALIGNMENT_CENTER,106,14,LIGHT)
		for i in 2:
			var pip:=bar.position+Vector2(i*27,-9)
			var fill:=1. if i<e.tanks-1 else clampf(float(e.tank_hp)/e.tank_max,0.,1.) if i<e.tanks else 0.
			draw_rect(Rect2(pip-Vector2.ONE,Vector2(26,7)),INK)
			if fill>0.:
				draw_rect(Rect2(pip,Vector2(roundf(24*fill),5)),GOLD)
			else:
				draw_line(pip,pip+Vector2(24,4),LIGHT,1.,true)
		return
	for i in mini(e.armor,4):
		var p := bar.position + Vector2(13*i,-7)
		draw_rect(Rect2(p-Vector2.ONE,Vector2(12,5)), INK)
		draw_rect(Rect2(p,Vector2(10,3)), GOLD)
	var cue := BossSignals.warning(app.game,e)
	if not e.rush and e.armor<=4 and cue!="miss":return
	var caption := BossSignals.caption(e,"miss" if cue=="miss" else "")
	var accent := LIGHT if e.rush > 0 else GOLD
	if cue: accent = LIGHT.lerp(FOAM if cue=="tug" else GOLD,.5+.5*sin(app.clock*18))
	var pos := _label_slot(bar.get_center()-Vector2(0,21),106)
	var hot:bool = (e.warning > 0 and cue != "miss") or e.rush > 0
	if hot:
		draw_rect(Rect2(pos+Vector2(14,1),Vector2(78,2)),EMBER)
	draw_string_outline(FONT,pos-Vector2(0,1),caption,HORIZONTAL_ALIGNMENT_CENTER,106,14,3,INK)
	draw_string(FONT,pos-Vector2(0,1),caption,HORIZONTAL_ALIGNMENT_CENTER,106,14,accent)

func _breakup(p:Vector2,t:float,armor:bool,seed:float):
	var height:=.67 if armor else .23
	var center:=p-Map.lift(height)
	if t<.23:_ember(center,17.*(1.-t),GOLD,1.-t/.23)
	_sparks(center,Vector2.UP,minf(1.,t*1.56),GOLD,6,33)
	for i in _count(3 if armor else 7):
		_fragment(p,t,seed,i,height,armor)

# One rotating, chipped edge and one contact per piece. No independent
# emitter nodes, no motion in screen coordinates, no frame accumulation.
func _fragment(ground:Vector2,t:float,seed:float,i:int,height:float,plate:bool):
	var arc:=Chips.flight(height,i,plate)
	var pose:=Chips.pose(seed,i,t,height,plate,arc)
	var contact:=ground+Vector2(pose.x,pose.z)*Map.pixels()
	var at:=contact-Map.lift(pose.y)
	var opacity:=1.-smoothstep(.692,1.,t)
	var extent:=clampf(Map.pixels().x*(.068+.013*(i%3)),2.72,7.)*(1.38 if plate else 1.)
	var axis:=Vector2.from_angle(pose.w)*extent
	var corner:=axis.orthogonal()*(.27+.31*absf(cos(pose.w*1.27)))
	var shade:=axis*Map.plane()
	draw_line(contact-shade,contact+shade,Color(INK,.56*opacity/(1.+pose.y*4.)),extent*.62,true)
	_quad[0]=at-axis-corner
	_quad[1]=at+axis-corner*(.23+.19*(i%3))
	_quad[2]=at+axis*(.12+.26*(i%3))+corner
	_quad[3]=at-axis*.71+corner*(.38+.24*(i%3))
	_edge.paint(self,_quad,Color(METAL[i%4],opacity))
	draw_line(_quad[2],_quad[3],Color(INK,opacity),1.43,true)
	draw_line(_quad[0],_quad[1],Color(Color("a78258"),(.19+.18*absf(sin(pose.w)))*opacity),.75,true)
	var age:=(t*Chips.LIFE-arc.x)/.086
	if age>=0. and age<1. and _count(1):
		_puff(contact,1.88+age*3.5,Color(_road_dust,.4*(1.-age)))

func _smoke(w: Dictionary, time: float) -> void:
	var p := Map.actor(w)
	var fade := 1.-.58*_pressure(p)
	var amount := _count(6)
	for i in amount:
		var t := fmod(time*.72 + i/float(amount) + w.id*.246, 1.0)
		var loc := p + Vector2(9+18*t+sin(11*t)*5, -6-60*t)
		_puff(loc, 6+7*t, Color(INK, .88*(1-t)*fade))
		_puff(loc-Vector2(3,4), 4+6*t, Color(ASH, .82*(1-t)*fade))
		if i%2 == 0:
			var ember := loc + Vector2(6,-3)
			draw_line(ember,ember+Vector2(1,-2.4),Color(GOLD,1-t),1.7,true)

# Delay is accrued travel time lost, not the duration of any single debuff.
# At the limit a vehicle can still queue, but further slows have no effect.
static func _heat(e: Dictionary) -> float:
	if e.type == "kite" or is_zero_approx(e.delay): return 0.
	return clampf(e.delay/Game.DELAY_LIMIT,0.,1.)

static func _slow_visible(e: Dictionary, wet := false) -> bool:
	return e.type != "kite" and (e.slow > 0 or wet) and e.rush <= 0 and _heat(e)<1.

static func _delay_caption(e: Dictionary) -> String:
	if _heat(e)>=1.: return "SLOW IMMUNE"
	return "DELAY  %.1f / %d s"%[floorf(e.delay*10)/10,Game.DELAY_LIMIT]

static func _health_fill(high_contrast: bool, slowed: bool) -> Color:
	if high_contrast: return Color("6ae5ff") if slowed else Color.WHITE
	return Survey.SEAL if slowed else Survey.PAPER

func _free(region: Rect2) -> bool:
	for r in occupied:
		if region.intersects(r): return false
	for r in _faces:
		if region.intersects(r): return false
	return true

# Routine markers may move a few pixels but may never stack so far that
# they appear attached to another cab. Hover always restores the full bar.
func _local_slot(region: Rect2) -> Rect2:
	for dy in NEAR_Y:
		for dx in NEAR_X:
			var slot := Rect2(region.position+Vector2(dx,dy),region.size)
			if Rect2(3,98,1274,515).encloses(slot) and _free(slot): return slot
	return Rect2()

# Clearance combines cab height and the foreshortened body separately.
# The gauge itself stays in native screen pixels at all elevations.
const TRIAL_ROOF:={"runner":.61,"breaker":.49,"picker":.78,"auger":.69,"bowser":1.47,"chief":.71,"train":1.48}
const ROOF:={"bike":.58,"buggy":.53,"scrapper":.68,"hauler":.74,"flatbed":.72,
	"tipper":.82,"crawler":.69,"tender":.72}
# Project the two wingtips, keel endpoints and mast of the current rig,
# including its bank, instead of stamping the ticks through the sail.
const SAIL:=[Vector3(.67,.84,0.),Vector3(-.27,1.18,0.),Vector3(.05,1.15,0.),
	Vector3(-.27,.81,1.65),Vector3(-.27,.81,-1.65),
	Vector3(-.54,.86,1.43),Vector3(-.54,.86,-1.43),
	Vector3(-.60,.75,1.65),Vector3(-.60,.75,-1.65),
	Vector3(-.70,.66,.53),Vector3(-.70,.66,-.53)]
static func _gauge_lift(e:Dictionary,rig:Node3D=null)->float:
	if e.get("burrowed",false) and not e.get("cut_shield",false):return 13.*Map.model_scale()
	if e.type=="kite":
		var height:=Map.glider_height(e.get("flight",1.))
		var pose:=Basis(Vector3.UP,-e.angle)
		if rig:
			height=rig.position.y-e.height-e.get("deck_rise",0.)
			pose=rig.basis
		var unit:=Vector3(0.,Map.lift(1.).y,-Map.pixels().y)
		var top:=0.
		for point:Vector3 in SAIL:
			top=maxf(top,unit.dot(pose*point))
		return height*unit.y+top+6.
	if e.has("trial"):
		var half:=Vector2.from_angle(e.angle).abs()
		var roof:float=TRIAL_ROOF[e.trial]
		return 5.+Map.lift(roof).y+Map.pixels().y*(.36*half.x+.32*e.length*half.y)
	if e.type=="boss":return BossSignals.clearance(e)
	var roof:float=.93 if e.get("chute",0.)>0. else ROOF.get(e.type,.62)
	var facing:=Vector2.from_angle(e.angle).abs()
	var depth:=maxf(.21*facing.x,.34*e.length*facing.y)
	return 4.+Map.lift(roof*Map.vehicle_height()).y+depth*Map.pixels().y

# Each state owns one stencil position, however many crews caused it.
# The shield takes an inset bar for breakaway plates. The boss plate
# counter already reserves that information above its own gauge.
const HIDDEN:=1
const ARMOUR:=2
const MARK:=4
const FOCUS:=8
const BURN:=16
const BRAKE_STATE:=32
const SIGNS:=[HIDDEN,ARMOUR,MARK,FOCUS,BURN,BRAKE_STATE]
const TONES:=[LIGHT,GOLD,ICE,LIGHT,EMBER,ICE]
var _locks:={}
var _signs:={}

static func conditions(game:Game,e:Dictionary,focused:bool)->int:
	var state:=0
	if game.concealed(e):state|=HIDDEN
	if e.type!="boss" and (e.armor>0 or Game.guarded(e) or Game.protected_core(e)):state|=ARMOUR
	if e.get("spot",0.)>0. or (e.has("relay") and e.relay_until>e.age):state|=MARK
	if focused:state|=FOCUS
	if e.get("burn",0.)>0.:state|=BURN
	if _slow_visible(e,game._wet(e)):state|=BRAKE_STATE
	return state

# Strokes are drawn in native HUD space. The dark stroke stays below
# the light one, and shape carries the meaning in high-contrast mode.
const STROKES:=[
	[Vector2(-4,0),Vector2(0,-2),Vector2(4,0),Vector2(0,2),Vector2(-4,0)],
	[Vector2(-3,-3),Vector2(3,-3),Vector2(3,1),Vector2(0,4),Vector2(-3,1),Vector2(-3,-3)],
	[Vector2(-3,0),Vector2(0,-3),Vector2(3,0),Vector2(0,3),Vector2(-3,0)],
	[Vector2(-3,0),Vector2(-1,0),Vector2(0,-3),Vector2(1,0),Vector2(3,0)],
	[Vector2(-2,3),Vector2(-3,-1),Vector2(-1,0),Vector2(0,-4),Vector2(3,1),Vector2(1,3),Vector2(-2,3)],
	[Vector2(-3,-3),Vector2(0,-1),Vector2(3,-3)]]
func _stencils(flags:int,point:Vector2,solid:bool,contrast:bool):
	for i in SIGNS.size():
		var code:int=SIGNS[i]
		if not (flags & code):continue
		var strokes:Array=STROKES[i]
		for under in [true,false]:
			var paint:Color=KEYLINE if under else (Color.WHITE if contrast else TONES[i])
			var weight:=3.1 if under else 1.28
			for j in range(1,strokes.size()):
				draw_line(point+strokes[j-1],point+strokes[j],paint,weight,true)
			match code:
				HIDDEN:draw_line(point+Vector2(-3,3),point+Vector2(3,-3),paint,weight,true)
				ARMOUR:
					if solid:draw_line(point+Vector2(-2,-.5),point+Vector2(2,-.5),paint,weight,true)
				MARK:draw_circle(point,.75,paint)
				FOCUS:draw_line(point+Vector2.DOWN,point+Vector2(0,4),paint,weight,true)
				BRAKE_STATE:
					draw_line(point+Vector2(-3,1),point+Vector2(0,3),paint,weight,true)
					draw_line(point+Vector2(0,3),point+Vector2(3,1),paint,weight,true)
		point.x+=10.

func _health(e: Dictionary, high_contrast: bool, urgent: bool) -> void:
	var p := _point(e)
	# A visible Glider can be well above the convoy beneath the dock.
	# Cull, inspect and space its gauge at the same height as its pilot.
	var anchor:=p
	if e.type=="kite":anchor.y-=Map.glider_lift(e.get("flight",1.))
	if not _visible_anchor(anchor):return
	var boss: bool = e.type == "boss"
	var load := _pressure(anchor) if not urgent else 0.
	var compact := load > .35
	var heat := _heat(e)
	var slowed := _slow_visible(e,app.game._wet(e))
	var flags:int=_signs.get(e.id,0)
	var lead:bool=e.get("foreman",false)
	if compact and not flags and not boss and heat < .6 and e.hp == e.max_hp and not slowed and not e.marked:
		return
	var length := 52 if boss else (18 if compact and not lead else 25)
	var height := (5 if boss else (2 if compact else 3))+(2 if high_contrast else 0)
	var gauge_visible := heat > 0 and (not compact or heat >= .6)
	var lift:=_gauge_lift(e,app.rigs.instances.get(e.id) if e.type=="kite" else null)
	var bar := Rect2((p-Vector2(length*.5,lift)).round(), Vector2(length,height))
	var left := (10 if lead else 2)+(8 if e.marked else 0)
	var above := 9 if boss else (5 if flags or lead else 2)
	var below := 6 if gauge_visible else (5 if flags or lead else 2)
	var right:=2
	if flags:
		for bit in SIGNS:
			if flags & bit:right+=10
	elif e.get("spot",0.)>0.:right=6
	var seat := bar.grow_individual(left,above,right,below)
	seat.position.x=clampf(seat.position.x,3.,1277.-seat.size.x)
	if seat.position.y<98.:
		var below_body:=anchor.y+.35*Map.pixels().y+5.
		if e.type=="kite":below_body+=Map.lift(.51*Map.vehicle_height()).y
		seat.position.y=maxf(98.,roundf(below_body))
	if compact:
		seat = _local_slot(seat)
		if not seat.has_area(): return
	else:
		for i in range(occupied.size()+1):
			var moved := false
			for badge in occupied:
				if seat.intersects(badge):
					seat.position.y = badge.position.y-seat.size.y-1
					moved = true
					break
			if not moved: break
	bar.position = seat.position + Vector2(left,above)
	occupied.append(seat)
	bars[e.id] = seat
	if boss: _boss_badge(e,bar)
	elif e.get("flag",0.)>0. or e.get("compression",0.)>0.:
		var flag:bool=e.get("flag",0.)>0.
		var fill:float=e.flag*.5 if flag else e.compression
		draw_rect(Rect2(bar.position-Vector2(1,6),Vector2(length+2,4)),INK)
		draw_rect(Rect2(bar.position-Vector2(0,5),Vector2(roundf(length*fill),2)),GOLD if flag else LIGHT)
	# Keep the larger, stable hover seat. Only paint the centre of it.
	var focused:bool=e.id==_focus.get("id",-1)
	var visible_hp:=lead or Survey.health_visible(e,_inspect,_focus.get("id",-1))
	var span:=48 if boss else 25 if lead else (17 if e.id==_inspect or high_contrast else 14)
	var pos0:=(bar.get_center()-Vector2(span*.5,0)).round()
	if lead:
		# Two small worn chevrons mark the reinforced cab even at full health.
		for rise in [4,8]:
			var point:=pos0-Vector2(5,rise-6)
			for side in [-1,1]:
				var edge:=point+Vector2(side*3,2)
				draw_line(point,edge,KEYLINE,3.,true)
				draw_line(point,edge,Color.WHITE if high_contrast else Color("e4bd75"),1.35,true)
	if visible_hp:
		var fill:=_health_fill(high_contrast,slowed)
		var count:=10 if boss else 5
		var step:=float(span)/count
		var width:=maxf(1.,step-.94)
		var thickness:=2. if high_contrast or boss else 1.25
		for i in count:
			var q:=pos0+Vector2(step*i,0)
			var amount:=clampf(count*float(e.hp)/e.max_hp-i,0.,1.)
			draw_rect(Rect2(q-Vector2(.38,.61),Vector2(width+.76,thickness+1.22)),KEYLINE)
			if amount>0.:
				draw_rect(Rect2(q,Vector2(maxf(.8,amount*width),thickness)),fill)
		if high_contrast and slowed and not flags:
			draw_line(pos0-Vector2(0,2),pos0+Vector2(span,-2),Color.WHITE,1,true)
	if focused:
		var tip:=bar.get_center()-Vector2(0,2)
		for side in [-1,1]:
			var arm:=tip+Vector2(side*3.5,-3.5)
			draw_line(tip,arm,KEYLINE,3.,true)
			draw_line(tip,arm,Color.WHITE if high_contrast else Survey.SEAL,1.4,true)
	if e.marked:
		_nut(pos0-Vector2(13 if lead else 5,0),3.1,GOLD)
	if flags:
		var origin:=pos0+Vector2(span+6,0)
		if not visible_hp and not gauge_visible:origin.x-=floorf((right+span)*.5)
		_stencils(flags,origin,e.armor>0,high_contrast)
	elif e.get("spot",0.)>0.:
		# A single engraved slash marks a sighting. No extra text over cabs.
		var cut:=pos0+Vector2(span+2,2)
		draw_line(cut,cut+Vector2(2,-4),KEYLINE,3.,true)
		draw_line(cut,cut+Vector2(2,-4),Color.WHITE if high_contrast else ICE,1.5,true)
	if gauge_visible:
		var gauge:=pos0+Vector2(0,4. if visible_hp else 0.)
		draw_rect(Rect2(gauge-Vector2(.5,.5),Vector2(span+1,2.3)),KEYLINE)
		draw_rect(Rect2(gauge,Vector2(maxf(1.,span*heat),1.3)),GOLD)
		if e.id == _inspect:
			var pos := _label_slot(bar.get_center()-Vector2(0,46 if boss else 18),106)
			draw_rect(Rect2(pos-Vector2(0,16),Vector2(106,19)),INK)
			draw_string(FONT,pos-Vector2(0,2),_delay_caption(e),HORIZONTAL_ALIGNMENT_CENTER,106,15,GOLD)

func _nut(at: Vector2, radius: float, paint: Color) -> void:
	for i in 6:
		_hex[i] = at+Vector2.from_angle(i*TAU/6)*radius
	_nut_edge.paint(self,_hex,paint)
	draw_rect(Rect2(at-Vector2.ONE*floorf(radius*.4), Vector2.ONE*floorf(radius*.4)*2), Color(INK,paint.a))

# During hookup the driver can still take the scrap. A taut chain means
# the Picker owns it and the player must cut the line or destroy the cab.
static func _hook_progress(w: Dictionary, picker: Dictionary) -> float:
	if picker.is_empty():
		return 0.0
	return 1.0 if w.hooked else clampf(picker.hook_time / picker.get("hook_seconds",Game.HOOK_SECONDS),0,1)

func _vehicle_socket(driver:Dictionary,key:String)->Vector2:
	var rigs=app.get("rigs") if app else null
	if rigs and rigs.has_method("vehicle_socket"):
		return rigs.vehicle_socket(driver.id,driver.get("trial",key))
	return Vector2.INF

func _picker_eye(picker:Dictionary)->Vector2:
	var eye:=_vehicle_socket(picker,"scrapper")
	return eye if eye.is_finite() else Map.actor(picker)-Map.lift(.5*Map.vehicle_height())

func _snap(p: Vector2, t: float) -> void:
	for side in [-1,1]:
		var tip := p+Vector2(side*24*t,-12-16*sin(t*PI))
		var end := p+Vector2(side*35,-10+8*t)
		draw_line(tip,end,Color(INK,1-t),5,true)
		draw_line(tip,end,Color(GOLD,1-t),2,true)
		_sparks(tip,Vector2(side,-1),t,GOLD,4,18)

# Put the price on the free side of a wreck as it nears the build
# dock. Never bring an off-camera load back on screen with a price.
static func _price_at(p:Vector2)->Vector2:
	if p.x<0. or p.x>=1280. or p.y<48.-Frame.extra or p.y>=650.+Frame.extra:
		return p+Vector2(0,10)
	return Vector2(clampf(p.x,19.,1261.),minf(p.y-26.,592.) if p.y>598. else maxf(85.,p.y+10.))

func _wreck(w: Dictionary, driver: Dictionary, time: float, contrast: bool, pointed: bool) -> void:
	var p := Map.actor(w).round()
	var repair := Exchange.rebuilding(driver)
	var hover:=not repair and pointed
	var tint := (Color.WHITE if contrast else EMBER) if w.hooked else GOLD
	var c:=_price_at(p)
	if repair:Exchange.padlock(self,c-Vector2(10,1))
	else:
		var nut:=c-Vector2(10,0)
		_nut(nut,4.6,ICE if w.get("protected",false) else tint)
		if w.get("protected",false):
			draw_line(nut+Vector2(-5,-5),nut+Vector2(5,-5),LIGHT,1.4,true)
		elif w.get("scorched",false):
			draw_line(nut+Vector2(-4,4),nut+Vector2(4,-4),INK,3.,true)
			draw_line(nut+Vector2(-4,4),nut+Vector2(4,-4),EMBER,1.3,true)
	var text:=str(w.value)
	if hover and not repair and driver.is_empty():
		var limit:=Game.scorched_price(Game.WRECK_CAP) if w.get("scorched",false) else Game.WRECK_CAP
		var tip:="TAKE %d  /  MAX %d"%[w.value,limit]
		draw_string_outline(FONT,c-Vector2(59,12),tip,HORIZONTAL_ALIGNMENT_CENTER,118,15,3,KEYLINE)
		draw_string(FONT,c-Vector2(59,12),tip,HORIZONTAL_ALIGNMENT_CENTER,118,15,LIGHT)
	var weight:=17 if hover or contrast else 15
	draw_string_outline(FONT,c+Vector2(-4,5),text,HORIZONTAL_ALIGNMENT_CENTER,20,weight,3,KEYLINE)
	draw_string(FONT,c+Vector2(-4,5),text,HORIZONTAL_ALIGNMENT_CENTER,20,weight,LIGHT if hover else tint)
	for i in _steps.size():
		var width:=30./_steps.size()
		var tick:=Rect2(c+Vector2(-15+i*width,7),Vector2(width-1,1.6))
		draw_rect(tick.grow(.7),KEYLINE)
		draw_rect(tick,tint if w.value>=_steps[i] else ASH)
	if driver.is_empty() or not _visible_anchor(p):
		return
	var f := Exchange.progress(driver) if repair else _hook_progress(w,driver)
	var pos := _label_slot(p-Vector2(0,48),80)
	var x := pos.x
	var y := pos.y-17
	if pointed and (absf(x+40-p.x) > 35 or y < p.y-80):
		var hitch := p-Map.lift(.42)
		var stem := Vector2(x+40,y+20)
		if stem.distance_squared_to(hitch)<96.*96.:
			var paint:=preload("res://src/union_mark.gd").tint("winch")
			draw_dashed_line(stem,hitch,INK,3.,4.,true,true)
			draw_dashed_line(stem,hitch,paint,1.,4.,true,true)
	var action:="TOWING" if w.hooked else ("REBUILD" if repair else "HOOKING")
	draw_string_outline(FONT,pos-Vector2(0,2),action,HORIZONTAL_ALIGNMENT_CENTER,80,14,3,KEYLINE)
	draw_string(FONT,pos-Vector2(0,2),action,HORIZONTAL_ALIGNMENT_CENTER,80,14,LIGHT if contrast else tint)
	if not w.hooked:
		var first:=Vector2(x+15,y+18)
		draw_rect(Rect2(first-Vector2.ONE,Vector2(52,4)),KEYLINE)
		draw_rect(Rect2(first,Vector2(50*f,2)),GOLD)

# The active pool and tyre tracks depth-test in the world. Only spray
# gets the native canvas treatment, and there is no persistent aim ring.
static func _wash_radius(spill: Dictionary = {}) -> float:
	return spill.get("radius",Game.SPILL_RADIUS)*Map.pixels().x

static func _wash_remaining(spill: Dictionary) -> float:
	return clampf(spill.time/spill.get("duration",Game.SPILL_SECONDS),0,1)

var _flood
func _wash(g:Game):
	var rig=app.get("rigs")
	if rig and rig.get("road_kit"):
		_flood=rig.road_kit.flood
		_flood.spray(self,g)

# Uniform, short hot streaks. Pressure and dust dissipate independently.
func _streak(a:Vector2,b:Vector2,half_width:float,color:Color):
	if a.distance_squared_to(b)>.25:draw_line(a,b,color,clampf(half_width,.68,2.),true)

func _ember(at:Vector2,radius:float,tint:Color,alpha:float):
	_puff(at,minf(3.1,.41*radius),Color(tint,.81*alpha))

func _flash(p:Vector2,dir:Vector2,t:float,width:float):
	var unit:=clampf(Map.pixels().x/38.,.63,1.38)*width
	if t<.28 and dir.length_squared()>.5:
		var force:=1.-t/.28
		var side:=dir.orthogonal()*unit
		var tip:=p+dir*(4.+5.*force)*unit
		_quad[0]=p-side*.41
		_quad[1]=tip-side*1.51
		_quad[2]=tip+side*1.83
		_quad[3]=p+side*.41
		_edge.paint(self,_quad,Color(GOLD,force*.81))
		draw_line(p,p.lerp(tip,.71),Color(LIGHT,force),unit,true)
	if t<.86 and _count(1):
		var drift:=Vector2(2.,-6.)*t
		_puff(p+dir*unit*(2.+4.*t)+drift,unit*(2.4+5.*t),Color(STEAM,.38*(1.-t/.86)))

func _contact(q:Vector2,t:float,width:float):
	if t>.92:return
	var n:=_count(2)
	for i in n:
		var v:=Vector2(-4.,-5.) if i else Vector2(5.,-2.)
		_puff(q+v*t*width,(2.4+4.3*t)*width,Color(_road_dust if i else ASH,.68*(1.-t)))

func _sparks(p: Vector2, direction: Vector2, t: float, tint: Color, count: int, reach: float) -> void:
	var phase:=direction.angle()*1.72
	for i in _count(count):
		var a := direction.rotated(sin(i*3.763+phase)*1.54)
		var r := reach*(.38+.16*cos(i*7.25+phase))
		var tip := p + a*r*(1-(1-t)*(1-t)) + Vector2(0,reach*.57*t*(t-.76))
		_streak(tip-a*(1.+3.*(1.-t)),tip,1.-.43*t,Color(tint if i%2 else BRASS,1.-t))

# Selected towers keep the full trace. Shorten routine afterimages in a
# crossfire without losing the first impact or changing any simulated time.
func _crossfire(fx: Dictionary, end: Vector2) -> float:
	if app.selected >= 0 and fx.get("tower_id",-1) == app.selected: return 0.
	return _pressure(end)

# Immediate hits still land on their simulation tick. A short moving
# streak follows the release, with a separate impact on the cab.
static func _tail_fraction(distance:float,t:float)->float:
	if distance<1.:return 1.
	return 1.-minf(.61,24./distance)*(1.-smoothstep(.24,.68,t))

static func _trace_span(distance:float,t:float)->Vector2:
	var end:=lerpf(.28,1.,smoothstep(0.,.36,t))
	return Vector2(maxf(0.,end-1.+_tail_fraction(distance,t)),end)

func _tracer(p:Vector2,q:Vector2,t:float,visible:float,width:float):
	var dir:=p.direction_to(q)
	var fade:=visible*(1.-smoothstep(.29,.69,t))
	if fade>0.:
		var span:=_trace_span(p.distance_to(q),t)
		var tail:=p.lerp(q,span.x)
		var lead:=p.lerp(q,span.y)
		draw_line(tail,lead,Color(Color("a95820"),fade*.92),1.35+1.21*width,true)
		draw_line(tail,lead,Color(Color("fff1ba"),fade),.79+.84*width,true)
	_flash(p,dir,t,width)
	_contact(q,t,width)
	_sparks(q,dir,t,Color("ffdd83"),ceili(5*width),29*width)
	if t<.41:
		draw_circle(q,1.9*width,Color(LIGHT,1.-t/.41),true,-1.,true)

# A brass casing leaves the receiver, tumbles above its own small shadow,
# bounces once and goes dark. No free-running timers or emitter nodes.
func _brass(base: Vector2, heading: Vector2, height: float, t: float) -> void:
	if not _count(1): return
	var flight := minf(t,.74)+maxf(0.,t-.74)*.35
	var side := heading.orthogonal()
	var shadow := base+((9.+31.*flight)*side-9.*flight*heading)*Map.plane()
	var at := shadow-Vector2(0,_metal_height(t,height,10.))
	var axis := Vector2.from_angle(heading.angle()+flight*15.)*1.32
	var fade := minf(1.,(1.-t)*6.)
	draw_line(shadow-Vector2(3,0),shadow+Vector2(3,0),Color(INK,.48*fade),2.,true)
	draw_line(at-axis,at+axis,Color(INK,fade),1.81,true)
	draw_line(at-axis,at+axis,Color(BRASS,fade),.96,true)


# Night watch opens the shutter without showering the cab in sparks.
func _spot(p: Vector2, q: Vector2, t: float, a: float, width: float) -> void:
	var side:=p.direction_to(q).orthogonal()
	var fan:=10.*width*(1.-.16*t)
	_quad[0]=p-side*2.
	_quad[1]=p+side*2.
	_quad[2]=q+side*fan
	_quad[3]=q-side*fan
	_edge.paint(self,_quad,Color(LIGHT,.145*a))
	_ember(p,6*a,LIGHT,a)
	draw_arc(q,fan*.87,p.angle_to_point(q)-.86,p.angle_to_point(q)+.86,10,Color(LIGHT,.78*a),1.3,true)

static func _attachment(t:Dictionary)->Vector2:
	var offset:=_muzzle(t.type,t.level,t.branch,t.angle)
	return _point(t)+Vector2(offset.x,offset.z)*Map.pixels()-Map.lift(offset.y)

# Winch stays attached to the live cab position until the simulation lets go,
# even if the original impact has left the pool under load.
static func fairlead(t:Dictionary,e:Dictionary)->Vector2:
	var center:=Map.anchor(e)
	var local:=(Vector2(t.x,t.z)-center).rotated(-e.angle)
	var half_length:float=minf(.85,e.length*.38)
	var half_width:float=minf(.39,e.length*.22)
	var along:=maxf(absf(local.x)/maxf(.01,half_length),absf(local.y)/maxf(.01,half_width))
	return center+(local/maxf(along,1.)).rotated(e.angle)

static func damage_phase(e:Dictionary)->int:
	var hp:float=float(e.hp)/maxf(1.,e.max_hp)
	return 3 if hp<=.18 else 2 if hp<=.43 else 1 if hp<=.72 else 0

func _damage(e:Dictionary,time:float):
	if e.get("burrowed",false):return
	var phase:=damage_phase(e)
	if phase<2:return
	var p:=_point(e)
	p.y-=Map.glider_lift(e.get("flight",1.)) if e.type=="kite" else _cab_lift()
	if not _MARGIN.has_point(p):return
	var stamp:float=time+e.id*.367
	var size:=clampf(Map.pixels().x*.044,.78,1.55)
	for i in _count(3):
		var a:=fposmod(stamp*1.66+i*.333,1.)
		var offset:=Vector2((6.+sin(stamp*7.+i)*2.)*a,-16.*a)*size
		_puff(p+offset,(3.+5.*a)*size,Color(.136,.124,.117,.81*(1.-a)))
	var pop:=fposmod(stamp*1.33,1.)
	if pop<.29:_sparks(p,Vector2.UP,pop/.29,Color("ffa350"),3,15.*size)
	if phase==3:
		var tip:=p+Vector2(sin(stamp*19.)*2.,-7.-sin(stamp*26.)*2.)*size
		_streak(p,tip,2.3*size,Color("ec561b"))
		_streak(p,p.lerp(tip,.61),1.25*size,Color("ffdf82"))

func _embers(e:Dictionary,time:float):
	var p:=_point(e)-Vector2(0,_cab_lift())
	var age:=fposmod(time*3.+e.id*.38,1.)
	var a:=minf(1.,e.burn*4.)
	_streak(p+Vector2(-3,1),p+Vector2(1+2*sin(time*13),-7.-4*age),3.,Color(COPPER,a))
	_streak(p,p+Vector2(3,-5.-4*age),1.7,Color(GOLD,a))
	if _count(1):_puff(p+Vector2(6*age,-5.-11*age),2.+3*age,Color(ASH,a*(1.-age)))

# Project a handful of tongues inside the very same shortened sector as the
# simulation. Never paint past a protected wreck or through a rock outcrop.
# Burning pitch breaks up as it travels. Follow the actual sweep and
# shorten each tongue at the first obstruction, including the protected
# wreck on the narrow setting. Only detached smoke can rise beyond it.
func _burner(fx:Dictionary,p:Vector2,heading:Vector2,t:float,a:float,width:float):
	var branch:int=fx.get("branch",-1)
	var spread:float=fx.get("spread",.62 if branch==0 else (.235 if branch==1 else .41))
	var reach:float=fx.get("radius",0.)
	if reach<=0.:return
	var site:=Vector2(fx.x,fx.z)
	var origin:=Map.screen(site)-Map.lift(fx.get("target_height",0.))
	var scale:=clampf(Map.pixels().x/38.,.66,1.93)*width
	var rays:=3+2*tier
	var swing:float=fx.get("swing",0.)
	var sweep:=heading.rotated(swing)
	var next_tongue:=smoothstep(.37,.95,t)
	for i in rays:
		var f:=i*2./(rays-1)-1.
		var phase:float=fx.x*2.51+fx.z*.63+4.67*i
		var pulse:=sin(phase+9.*t)
		var dir:=sweep.rotated((f+.115*pulse*(1.-absf(f)))*spread)
		var span:float=app.game.map.sight_limit(site,dir,reach)
		if span<=0.:continue
		var tip:=origin+dir*Map.pixels()*span
		var end:=(.89+.095*pulse-.048*absf(f))
		var q:=p.lerp(tip,end)+Vector2.UP*_cab_lift()
		var side:=p.direction_to(q).orthogonal()
		var bend:=side*(2.2*scale*cos(phase-8.*t))
		var mid:=p.lerp(q,.54+.11*pulse)+bend
		var radius:=scale*(.97-.34*absf(f))
		var start:=p.lerp(mid,next_tongue)
		# A short pale jet fans into separated burning droplets. Taper
		# the ends rather than drawing a line to the edge of the area.
		_quad[0]=start-side*.69*radius
		_quad[1]=mid-side*3.1*radius
		_quad[2]=mid+side*2.15*radius
		_quad[3]=start+side*.69*radius
		if next_tongue<.98:_edge.paint(self,_quad,Color("ffb552",a*.51))
		_puff(mid,5.4*radius,Color(EMBER,.69*a))
		for j in 3:
			var u:=fmod(t*1.39+j/3.+i*.37,1.)
			var drift:=sin(phase-u*7.)*radius*2.5
			var at:=mid.lerp(q,u)+side*drift-Vector2(0.,u*u*3.*scale)
			_puff(at,radius*(3.8+u*3.),Color("e86130",a*(.87-.23*u)))
			_streak(at,at.lerp(mid,.125),radius*1.65,Color("ffca6f",a*(1.-.64*u)))
		if i%2==1 and _count(1):
			_puff(q+Vector2(6,-9)*t*scale,scale*(3.+4.*t),Color(ASH,.77*a))
	# The lead contact remains visible even at Low, between sampled tongues.
	if site.distance_to(Vector2(fx.tx,fx.tz))<=reach+.0001:
		var cab:=Map.screen(Vector2(fx.tx,fx.tz))-Map.lift(fx.get("target_height",0.))
		cab.y-=_impact_lift(fx)
		_puff(cab,scale*(4.+4.*t),Color(EMBER,.76*a))
	if t<.5:_puff(p,2.7*scale,Color(LIGHT,.87*a))

func _water_jet(p:Vector2,q:Vector2,t:float,a:float,width:float,extra:String):
	var side:=p.direction_to(q).orthogonal()
	if extra=="spray":
		# Droplets fan out from the main impact. Do not redraw a
		# full-pressure nozzle or a second beam between the cabs.
		var forward:=p.direction_to(q)
		for i in _count(10):
			var u:=clampf(.05+1.4*t-.029*i,0.,1.)
			var ripple:=sin(u*PI)
			var point:=p.lerp(q,u)+side*sin(i*4.3)*(4.+u*6.)-Vector2(0,ripple*(7.+2.*(i%4)))
			_streak(point-forward*(3.+ripple*4.),point,1.6*width,Color(FOAM,ripple*.82*a))
		if t>.43:_sparks(q,forward,(t-.43)/.57,STEAM,5,14*width)
		return
	# A coherent core at the lip, breaking into aerated water as the
	# pressure falls. Keep both endpoints exact for either branch nozzle.
	var jet:=width*(1.28 if extra=="surge" else 1.)*clampf(Map.pixels().x/38.,.7,1.86)
	var tail:=smoothstep(.46,.97,t)
	for i in _jet.size():
		var u:=lerpf(tail,1.,i/float(_jet.size()-1))
		_jet[i]=_jet_point(p,q,t,u)
	if tail<1.:
		draw_polyline(_jet,Color(WATER,.46*a),4.1*jet,true)
		draw_polyline(_jet,Color(STEAM,.72*a),1.58*jet,true)
		for i in range(1,_jet.size()):
			var u:=i/float(_jet.size()-1)
			var ripple:=sin(26.*t-2.2*i)
			var mid:=_jet[i]+side*(u*jet*ripple*1.6)
			var wide:=jet*(1.+u*3.9)
			_puff(mid,wide,Color(STEAM,(.42+.26*ripple)*a))
			if ripple>-.42:
				_streak(_jet[i-1],mid,1.25*jet,Color(LIGHT,.78*a))
	var forward:=p.direction_to(q)
	_puff(q,jet*(4.+6.*t),Color(STEAM,.82*a))
	for i in _count(10):
		var u:=fposmod(t*1.48+i*.38,1.)
		var dir:=forward.rotated(i*2.4)
		var at:=q+dir*jet*u*(9.+i%4*2.)-Vector2(0,jet*u*(20.-16.*u))
		_streak(at-dir*jet*2.,at,jet,Color(STEAM,(1.-u)*a))
		if i%3==0:_puff(at,jet*(2.+3.*u),Color(STEAM,(1.-u)*.64*a))

static func _jet_point(p:Vector2,q:Vector2,t:float,u:float)->Vector2:
	var arch:=4.*u*(1.-u)
	var bow:=minf(p.distance_to(q)*.058,Map.lift(.27).y)
	var flutter:=sin(21.*u-24.*t)*u*minf(bow*.17,1.6)
	return p.lerp(q,u)+arch*(Vector2.UP*bow+p.direction_to(q).orthogonal()*flutter)

# A true delayed lob. The ground burst is an independent event, so a sold
# crew or cancelled wave cannot leave a false impact in the next phase.
static func _flight(p:Vector2,q:Vector2,t:float)->Vector2:
	var rise:=minf(Map.lift(2.28).y,25.+p.distance_to(q)*.36)
	return p.lerp(q,t)-Vector2(0,4.*t*(1.-t)*rise)

# Sample the preceding flight positions, including at pause.
static func _wake(p:Vector2,q:Vector2,t:float,i:int)->Vector2:
	return _flight(p,q,maxf(0.,t-.048*i))

func _lob(p:Vector2,q:Vector2,t:float,a:float):
	# Four short arcs on the road converge on the actual pending impact.
	var r:=clampf(Map.pixels().x*.28,7.,14.)+4.*(1.-t)
	draw_set_transform(q,0.,Map.plane())
	for n in 4:
		var angle:=n*PI*.5
		draw_arc(Vector2.ZERO,r,angle-.38,angle+.38,6,Color(INK,.75),3.,true)
		draw_arc(Vector2.ZERO,r,angle-.38,angle+.38,6,Color(GOLD,.82),1.45,true)
	draw_set_transform(Vector2.ZERO)
	var head:=_flight(p,q,t)
	var prev:=head
	for i in range(1,8):
		var tail:=_wake(p,q,t,i)
		if tail!=prev:
			draw_line(prev,tail,Color(INK,(.56-.078*i)*a),4.2-.29*i,true)
			draw_line(prev,tail,Color(STEAM,(.93-.119*i)*a),2.76-.24*i,true)
		prev=tail
	draw_circle(head,3.38,INK,true,-1.,true)
	draw_circle(head-Vector2(.37,.49),2.12,GOLD,true,-1.,true)
	draw_circle(head-Vector2(.74,.92),.91,LIGHT,true,-1.,true)
	if t<.48:
		var dir:=p.direction_to(_flight(p,q,.074))
		_flash(p,dir,t*1.8,1.15)
		for i in _count(3):
			_puff(p+dir*(4.+t*11.)+Vector2(3.-i*3.,-12.)*t,3.+10*t,Color(ASH if i==2 else STEAM,.64*(1.-t/.48)))

func _burst(p:Vector2,q:Vector2,t:float,a:float,width:float,kind:String,jump:bool):
	var dir:=p.direction_to(q)
	if not jump:
		_flash(p,dir,t,width)
		if t<.44:_streak(q-dir*minf(13.,p.distance_to(q)*.32),q,width,Color(LIGHT,.72*a*(1.-t/.44)))
	_contact(q,t,width)
	if kind=="rack":_ember(q,5.,EMBER,maxf(0.,1.-t*3.))
	else:_puff(q+Vector2(3.,-7.)*t,2.+5.*t,Color(INK,.66*a))
	_sparks(q,Vector2.UP,t,BRASS,5,23.*width)

# One radial density stamp for the condenser. Its edge falls to zero
# before the corner of the quad. Only the steam has this falloff.
static var _vapour:GradientTexture2D
static func _steam_density()->Texture2D:
	if not _vapour:
		var curve:=Gradient.new()
		curve.offsets=PackedFloat32Array([0.,.21,.62,1.])
		curve.colors=PackedColorArray([Color("eff4eaff"),Color("e3efe8cc"),Color("c6d9de4c"),Color("a0bbc700")])
		_vapour=GradientTexture2D.new()
		_vapour.gradient=curve
		_vapour.width=96
		_vapour.height=96
		_vapour.fill=GradientTexture2D.FILL_RADIAL
		_vapour.fill_from=Vector2(.5,.5)
		_vapour.fill_to=Vector2(1.,.5)
	return _vapour

# Plant work has no ballistic trace. Show the material disturbed at
# contact, including steam on a covered cab and grit at road level.
func _work(fx:Dictionary,t:float):
	if t>=.57 or not fx.has("tx"):return
	var at:=Map.screen(Vector2(fx.tx,fx.tz))-Map.lift(fx.get("target_height",0.))
	var u:=t/.57
	var kind:String=fx.type
	if kind in ["block","grit"]:
		for i in _count(7):
			var rise:=sin(PI*u)*(.6+i*.38)
			var chip:=at+Vector2((i-3)*u*6.,i%3*1.7-rise)
			_streak(chip,chip+Vector2(2.1,1.3),1.4,Color(COPPER if i%2 else STEEL,1.-u))
		return
	at.y-=_impact_lift(fx)
	if kind=="condenser":
		var mouth:Vector3=fx.get("outlet",Vector3(fx.x-.056,1.297,fx.z+.793))
		var from:=Map.screen(Vector2(mouth.x,mouth.z))-Map.lift(mouth.y)
		var curls:=_count(16)
		var density:=_steam_density()
		for i in curls:
			# Keep the full reach on Low even with fewer billows.
			var offset:=float(i)/maxi(curls-1,1)
			var progress:=u*1.87-.79*offset
			if progress<0. or progress>1.:continue
			var bend:=sin(PI*progress)
			var curl:=Vector2(2.4*sin(2.8*i),-5.-i*.43)*bend
			var tip:=from.lerp(at,progress)+curl
			var r:=(4.8+7.1*progress)*(1.+.18*sin(i*4.))
			var a:=smoothstep(0.,.12,u)*(1.-smoothstep(.54,.985,u))
			var radius:=Vector2(r*1.08,r*(.94+.2*sin(i*2.)))
			draw_texture_rect(density,Rect2(tip-radius,radius*2.),false,Color(1.,1.,1.,.65*a))
		return
	if kind=="bell":
		if u<.53:_ember(at,4.*(1.-u/.53),Color("b9d9ea"),1.-u/.53)
		return
	if kind in ["scale","capstan","decant"]:
		_sparks(at,Vector2.UP,u,BRASS,4,19.)
		return
	for i in _count(5):
		var drift:=Vector2(2.*(i-2),-8.-i*3.)*u
		if kind=="gang":_streak(at+drift,at+drift+Vector2(2,-4),1.36,Color(STEAM,.71*(1.-u)))
		elif kind=="sorter":_streak(at+drift,at+drift+Vector2(3.,-4.).rotated(i+u*4.),1.9,Color(SAND,1.-u))
		else:_puff(at+drift,1.6+u*3.,Color(STEAM,.77*(1.-u)))

# A projectile keeps the actual firing joint's release pose. Do not
# sweep the back of the shell trail to the post's rest pose on frame two.
# Hold offsets in model space so a zoom never drags them off the carriage.
# Continuous beams and jets still follow the moving head.
static func _emission(fx:Dictionary,rig,fallback:Vector3)->Vector3:
	var scale:=1. if fx.type=="nest" else Map.tower_scale()
	if fx.has("launch_offset"):return fx.launch_offset*scale
	if not rig or not rig.has_method("working_tip"):return fallback
	var local:Vector3=rig.working_tip(fx)
	if not local.is_finite():return fallback
	if fx.type not in ["watch","pitch","standpipe"]:fx.launch_offset=local/scale
	return local

func _shot(fx: Dictionary, p: Vector2, t: float) -> void:
	var q := Map.screen(Vector2(fx.tx,fx.tz))-Map.lift(fx.get("target_height",0.))
	# Match the model's horizontal bearing. Deck height changes the endpoint,
	# never the heading of a tower tracking the upper or lower carriageway.
	var heading := Vector2(fx.tx-fx.x,fx.tz-fx.z).normalized()
	var base := p
	var height := 0.
	var jumping: bool = fx.get("jump",false)
	if jumping:
		p.y -= Map.glider_lift(fx.get("origin_flight",1.)) if fx.get("origin_flying",false) else _cab_lift()
	else:
		var offset := _muzzle(fx.type,fx.level,fx.get("branch",-1),heading.angle())
		if fx.type=="nest":
			var seat:=preload("res://src/regional/line/extra_watch.gd").seat(fx.get("seat",0),fx.get("hands",3))
			var aim:=(Vector2(fx.tx-fx.x-seat.x,fx.tz-fx.z-seat.z)).normalized()
			var span:=preload("res://src/regional/line/extra_watch.gd").silhouette(fx.get("branch",-1)==1)
			var age:float=fx.get("age",0.)
			var kick:=smoothstep(.64,.991,clampf(1.-age*(2.21 if span>.45 else 2.83),0.,1.))
			offset=seat+Vector3(span-.036*kick,.435+.11*span*kick,.167).rotated(Vector3.UP,-aim.angle())
		if fx.type in ["watch","pitch","standpipe","repeater","sight","flak","mortar","rack","nest"] and app:
			offset=_emission(fx,app.get("rigs"),offset)
		height = Map.lift(offset.y).y
		p += Vector2(offset.x,offset.z)*Map.pixels() - Vector2(0,height)
	q.y -= _impact_lift(fx)
	var load := _crossfire(fx,q)
	var width := 1.-.55*load
	var extra: String = fx.get("extra","")
	if extra=="repeat":
		if t < .25: return
		t = (t-.25)/.75
	if fx.type=="repeater" and not jumping:
		_brass(base,heading,height,t)
	elif fx.type=="nest" and not jumping:
		_brass(p+Vector2(0,height)-heading*6.,heading,height,t)
	if fx.type != "mortar":
		t *= 1.+load*(.85 if jumping else .44)
		if t >= 1.: return
	var a := (1-t*t)*(1.-.30*load)
	match fx.type:
		"watch": _spot(p,q,t,a,width)
		"winch":
			_sparks(q,p.direction_to(q),t,GOLD,ceili(3*width),21*width)
		"mortar": _lob(p,q+Vector2(0,_cab_lift()),t,a)
		"repeater","nest": _tracer(p,q,t,a,width)
		"blade": _sparks(q,p.direction_to(q),t,GOLD,ceili(8*width),38*width)
		"sight":
			if not jumping: _brass(base,heading,height,t)
			var dir:=p.direction_to(q)
			if t<.47:
				var intensity:=a*(1.-t/.47)
				_streak(q-dir*minf(15.,p.distance_to(q)*.45),q,.96,Color(LIGHT,intensity))
			if not jumping:_flash(p,dir,t,width)
			_contact(q,t,width)
			_sparks(q,dir,t,BRASS,4,18)
		"pitch": _burner(fx,p,heading,t,a,width)
		"standpipe": _water_jet(p,q,t,a,width,extra)
		"rack","flak": _burst(p,q,t,a,width,fx.type,jumping)
		"comb":
			var tyre:=q+Vector2(0,_cab_lift())
			_sparks(tyre,Vector2.UP,t,BRASS,4,13)
			if _count(1):_puff(tyre+Vector2(-3,-6)*t,3.+5*t,Color(_road_dust,a*.66))

# The hot core, the pressure front in the dust and the rising exhaust
# live on different clocks. None of them changes the simulation radius.
func _shell_cloud(origin:Vector2,seconds:float,load:float,seed:float):
	var px:=Map.pixels().x
	var q:=origin-Vector2(0,_cab_lift()*.76)
	var unit:=clampf(px/35.,.55,1.85)
	var plume:=clampf(seconds/Chips.SMOKE,0.,1.)
	var alpha:=(1.-smoothstep(.28,1.,plume))*(1.-load*.29)
	# The first wisp is always visible. Additional wisps share the pool.
	for i in 1+_count(5):
		var life:=maxf(0.,plume-.045*i)
		if i and life<=0:continue
		var wobble:=sin(7.1*life+i*2.6)
		var puff:=q+Vector2(22.*life+4.*wobble+float(i%2)*3.,-5.-(32.+i*3.)*sqrt(life)+wobble*1.8)*unit
		var diameter:=(6.+11.*sqrt(life)+float(i%3))*unit
		_puff(puff,diameter,Color(Color("27221e") if i%2==0 else Color("443b32"),alpha*.89))
		if i%2==0:_puff(puff-Vector2(2,3)*unit,diameter*.61,Color(Color("6b5e4e"),alpha*.33))
	if seconds>.81:return
	var t:=seconds/.81
	var extent:=(1.-pow(1.-t,5.))*18.*unit
	var dust:=(1.-smoothstep(.13,1.,t))*(1.-.39*load)
	for i in 3+_count(5):
		var v:=Vector2.from_angle(seed+i*2.4)
		var at:=origin+v*Map.plane()*extent-Vector2(0,unit*(3.+t*(5+i%3)))
		_puff(at,(4.+10.*sqrt(t))*unit,Color(Color("895635") if i%2 else Color("af8051"),.92*dust))
	if seconds<.26:
		var age:=seconds/.26
		var heat:=1.-smoothstep(.21,1.,age)
		var radius:=clampf(px*.214,3.6,24.)*(.93+.26*sin(PI*age))
		for i in 5:
			var point:=q+Vector2.from_angle(seed+2.4*i)*radius*.5-Vector2(0.,age*radius)
			_puff(point,radius*.83,Color(Color("ec591b"),heat))
		_puff(q-Vector2(0,age*radius),radius*.9,Color(Color("ffbc46"),heat))
		_puff(q-Vector2(0,age*radius),radius*.57,Color(Color("fff1b4"),heat))
		_sparks(q,Vector2.UP,age,GOLD,6,26.*unit)

func _shock(origin:Vector2,t:float,radius:float,load:float):
	var q:=origin-Vector2(0,_cab_lift()*.65)
	var unit:=clampf(Map.pixels().x/38.,.61,1.47)*(1.-load*.25)
	var spread:=minf(radius*Map.pixels().x,14.*unit)*(1.-pow(1.-t,3.))
	var fade:=(1.-t)*(1.-.36*load)
	# Airborne grit settles around the contact. Gameplay splash radius is
	# not a permanent outline and does not dictate the size of the flame.
	for i in _count(7):
		var v:=Vector2.from_angle(i*2.4+.2)
		var dust:=origin+v*Map.plane()*spread
		_puff(dust,(2.8+4.*t)*unit,Color(_road_dust,.81*fade))
		var grit:=dust-Vector2(0.,(8.+i%4*2.7)*unit*4.*t*(1.-t))
		draw_line(grit,grit+v*(1.5+i%3),Color(_road_chip if i%2 else INK,fade),1.38,true)
	for i in _count(4):
		var rise:=clampf(t*1.35-float(i)*.084,0.,1.)
		var at:=q+Vector2(sin(i*4.2)*4.+3.*rise,-(10.+i*3.4)*rise)*unit
		_puff(at,unit*(4.+5.*rise),Color(Color("312e29") if i%2 else Color("584e43"),.92*fade))
	if t<.43:
		var heat:=1.-t/.43
		for i in 3:
			var at:=q+Vector2(i*3.-3.,-t*(12.+i*2.))*unit
			_puff(at,unit*(4.+heat*3.),Color(Color("dc692c"),heat))
			_puff(at,unit*(1.+heat*3.),Color(Color("ffdc87"),heat))
	_sparks(q,Vector2.UP,t,GOLD,5,26.*unit)

func _blast(ground:Vector2,t:float,height:float,seed:float):
	var p:=ground-Vector2(0,height)
	var load := _pressure(p)
	var smoke := (1.-.60*load)*(1.-t)
	var spread := 1-(1-t)*(1-t)*(1-t)
	var age := minf(1,t*3.66)
	var clouds := _count(5)
	for i in clouds:
		var normal:=Vector2.from_angle(seed+i*2.401)
		var loc:=p+normal*spread*8.-Vector2(0,18.*t)
		var size:=2.92+4.21*sin(t*PI)
		_puff(loc,size,Color(INK,.85*smoke))
		_puff(loc-Vector2(2,4),size*.74,Color(ASH,smoke))
		if age < 1:
			_puff(loc,size+2,Color(EMBER,1-age))
			_puff(loc-Vector2(1,3),size*.74,Color(GOLD,1-age))
	if age < 1:
		_ember(p,24*(1-age),LIGHT,1-age)
		_sparks(p,Vector2.UP,age,EMBER,9,34)
	# Use the same altitude as the initial strike, even in mid-takeoff.
	var pieces := _count(7-roundi(4.*load))
	var initial:=height/Map.lift(1.).y
	for i in pieces:
		_fragment(ground,t,seed,i,initial,false)

# Cut pieces fall under gravity, lose most of their speed on impact, then
# settle on the tarmac. Their shadows stay on the road while they rotate.
static func _metal_height(t: float, initial: float, rise: float) -> float:
	if t < .74:
		var f := t/.74
		return (1-f)*(initial + 4.*rise*f)
	var bounce := (t-.74)/.26
	return 4.*rise*bounce*(1.-bounce)*.116

func _metal(ground: Vector2, velocity: Vector2, t: float, i: int, height: float, rise: float) -> void:
	var travel := minf(t,.74) + maxf(0,t-.74)*.35
	var shadow := ground+velocity*travel*Map.plane()
	var h := _metal_height(t,height,rise)
	var alpha := minf(1.,(1.-t)*6.)
	var center := shadow - Vector2(0,h)
	var axis := velocity.normalized().rotated((11+i%4*4)*travel)
	var side := axis.orthogonal()*(1.8+i%3*.6)
	axis *= 3+i%3
	_quad[0] = center-axis-side
	_quad[1] = center+axis-side
	_quad[2] = center+axis+side
	_quad[3] = center-axis+side
	var opacity := alpha*clampf(.65-h*.009,.13,.65)
	draw_line(shadow-Vector2(5,0),shadow+Vector2(5,0),Color(INK,opacity),3,true)
	_edge.paint(self,_quad,Color(METAL[i%4],alpha))
	draw_line(_quad[0],_quad[1],Color(LIGHT,alpha),1,true)
	draw_line(_quad[2],_quad[3],Color(INK,alpha),2,true)

func _construction(p: Vector2, kind: String, t: float) -> void:
	# The sole settles first. A brief pair of welds travels up the frame.
	# On recovery, let the loose fittings fall and bounce on the ground.
	var reverse:=kind=="sell"
	var refit:=kind=="upgrade"
	for i in 5:
		var f:=clampf((t-.024*i)*1.67,0.,1.)
		if f<=0. or f>=1.:continue
		var dir:=Vector2.from_angle(i*2.4+.26*sin(i*1.73))
		var run:=dir*(16.+3.*(i%3))
		if reverse:
			_metal(p,run*1.36,f,i,14.+7.*(i%3),7.)
		elif not refit:
			var centered:=p+run*Map.plane()*(.61+f*(2.-f))
			_puff(centered,2.+5.*f,Color(SAND,.44*(1.-f)*(1.-f)))
	if reverse:return
	for i in 2:
		var dt:=t-(.06 if refit else .124)-i*.147
		if dt<0. or dt>.197:continue
		var f:=dt/.197
		var at:=p+Vector2(-.41+.82*i,0)*Map.pixels()-Map.lift((.68 if refit else .3)+i*.53)
		_ember(at,5.*(1.-f),LIGHT,(1.-f)*(1.-f))
		_sparks(at,Vector2(-1.+2.*i,.58),f,GOLD,4,13.)

const RETURN_END:=.31
func _pickup(fx:Dictionary,p:Vector2,t:float)->void:
	# Manual collection, sweep crews and the yard crane never borrow an
	# idle winch. A sale during the receipt keeps its original attachment.
	var id:=int(fx.get("reel",-1))
	if id>=0:
		var crew:Dictionary=_last_reels.get(id,EMPTY)
		if not crew:
			var post:Dictionary=app.game.tower_at(id)
			if post.get("type","")=="winch":
				crew={"type":"winch","level":post.level,"branch":post.branch,"angle":post.angle,"x":post.x,"z":post.z}
		if crew:
			_paid_reels[id]=crew
			if RETURN_END<t and t<.46:
				_sparks(_attachment(crew),Vector2.DOWN,(t-RETURN_END)/.15,BRASS,3,9)
			return
	_sparks(p,Vector2.UP,t,BRASS,4,14)

# Reserve space for older messages, health bars and the clickable wreck.
# Labels keep separate lanes when crossing and collection happen on one tick.
func _label_slot(pos: Vector2, width: int) -> Vector2:
	var start := (pos-Vector2(width*.5,11)).round()
	start.x = clampf(start.x,3,1277-width)
	start.y = clampf(start.y,98,581)
	var box := Rect2(start,Vector2(width,22))
	if _pressure(pos) > .35:
		var local := _local_slot(box)
		if local.has_area():
			occupied.append(local)
			return local.position+Vector2(0,17)
	# Prefer the space directly above a payment, then try neighboring
	# columns. Never push a label off screen or under a control.
	for column in range(occupied.size()*2+3):
		var sign_x := 1 if column%2 else -1
		box.position.x = start.x + sign_x*ceilf(column*.5)*(width+4)
		if box.position.x < 3 or box.end.x > 1277:
			continue
		box.position.y = start.y
		for i in range(occupied.size()+1):
			var free := true
			for used in occupied:
				if box.intersects(used):
					box.position.y = used.position.y-23
					free = false
					break
			if box.position.y < 98:
				break
			if free:
				occupied.append(box)
				return box.position + Vector2(0,17)
	return start + Vector2(0,17)

func _text(pos: Vector2, label: String, tint: Color, alpha: float, width: int) -> void:
	draw_string_outline(FONT,pos,label,HORIZONTAL_ALIGNMENT_CENTER,width,18,4,Color(INK,alpha))
	draw_string(FONT,pos,label,HORIZONTAL_ALIGNMENT_CENTER,width,18,Color(tint,alpha))

# Only coalesce kills from the same frame and neighbourhood. Each volley
# then counts down as a single exact payment, including its separate marks.
func _payments(effects: Array, reuse := false) -> Array[Dictionary]:
	var result: Array[Dictionary]
	if reuse:
		result = _rewards
		result.clear()
	var group := 0
	for fx in effects:
		if fx.kind not in ["kill","strip","salvage","drop","theft","crush","spill","charge","blockade","leak","build","upgrade","sell"]: continue
		if _samples == 0 or fx.kind != "kill" or not _paid(fx):
			result.append(fx)
			continue
		var joined := false
		for other in result:
			if other.kind != "kill" or other.age != fx.age or not _paid(other): continue
			if other.get("flying",false) != fx.get("flying",false): continue
			if _point(other).distance_squared_to(_point(fx)) > 90*90: continue
			other.value += fx.value
			other.tag_bonus = other.get("tag_bonus",0) + fx.get("tag_bonus",0)
			joined = true
			break
		if not joined:
			# The underlying shot and its payout are immutable. Only a private
			# aggregate may be changed as more hits join the same receipt.
			if not reuse:
				result.append(fx.duplicate())
				continue
			if group == _receipts.size(): _receipts.append({})
			var receipt := _receipts[group]
			receipt.merge(fx,true)
			receipt.tag_bonus = fx.get("tag_bonus",0)
			receipt.flying = fx.get("flying",false)
			result.append(receipt)
			group += 1
	return result

func _reward(fx: Dictionary) -> void:
	if not fx.get("value",0) and fx.kind not in ["drop","crush"]:
		return
	var t := clampf(fx.age / fx.duration,0,1)
	var alpha := minf(1,4*(1-t))
	var p := Map.actor(fx)
	if not _visible_anchor(p):return
	p -= Vector2(0,23+28*t)
	# The simulation includes mark income in value. Show one receipt for the
	# actual change to the scrap counter, even on a one-scrap kill.
	var value := int(fx.get("value",0))
	var label := ("%d SCRAP" if value >= 0 else "−%d SCRAP") % absi(value)
	var tint := GOLD
	var width := 84
	match fx.kind:
		"kill":
			if fx.get("flying",false):
				p.y -= _impact_lift(fx)
		"strip":
			p += Vector2(32,12)
			label = "WRECK +%d" % fx.get("gain",Game.WRECK_STEP)
			width = 76
			tint = LIGHT
		"salvage":
			# Lift quickly to clear the hitch, then hold the exact payout
			# still long enough to read it at either simulation speed.
			p.y+=28.*t-18.*(1.-pow(1.-minf(1.,t/.36),3.))
		"theft","crush","drop":
			# Collecting while a hook is in flight cuts it and pays out
			# immediately. The payment alone is the important feedback.
			if fx.kind == "drop" and not app.game.wrecks.any(func(w): return w.x == fx.x and w.z == fx.z):
				return
			label = "%d SCRAP STOLEN"%fx.value if fx.kind=="theft" else LOST[fx.kind]
			width = 124 if fx.kind=="theft" else 74
			tint = LIGHT if fx.kind=="drop" else EMBER
		"spill","charge","blockade":
			label = "−%d SCRAP"%fx.value
			width = 92
			tint = GOLD
		"leak":
			# One receipt at the gauge even when multiple cabs arrive.
			return
		"build", "upgrade", "sell":
			p.y -= 29
			width = 96
			tint = GOLD if fx.value > 0 else LIGHT
		_: return
	var pos: Vector2
	if fx.kind in ["kill","strip"] and _pressure(p) > .35:
		var slot := _local_slot(Rect2((p-Vector2(width*.5,11)).round(),Vector2(width,22)))
		if not slot.has_area(): return
		occupied.append(slot)
		pos = slot.position+Vector2(0,17)
		alpha *= .82
	else:
		pos = _label_slot(p, width)
	_text(pos,label,tint,alpha,width)
