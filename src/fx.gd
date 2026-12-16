extends Node2D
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
var _lead:=PackedVector2Array()
var _wet_marks := PackedVector3Array()
var _last_spill: Dictionary = {}
var _quad := PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
const Edge=preload("res://src/particle_edge.gd")
const Chips=preload("res://src/road_debris.gd")
var _edge:=Edge.new(4)
var _nut_edge:=Edge.new(6)
var _hex := PackedVector2Array()
var _line := PackedVector2Array()
var _jet := PackedVector2Array()

const EMPTY := {}
const METAL := [Color("873c2d"),Color("b46a39"),ASH,Color("c19b67")]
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
	_hex.resize(6)
	_lead.resize(13)
	_line.resize(3)
	_jet.resize(3)
	add_child(flights)
	flights.z_index = 1
	flights.draw.connect(_fly_scrap)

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
	for tower in game.towers:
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
	if e.type == "boss" or e.hook >= 0 or e.tow >= 0 or Exchange.rebuilding(e): return true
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
	if game.map.equipment.has("pockets"):preload("res://src/tide_signs.gd").paint(self,app)
	if not game.spill.is_empty():
		_wash(game.spill, time)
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
		if e.get("burn",0.)>0.: _embers(e,time)
		if e.type == "boss": continue
		if _urgent(e):
			_first.append(e)
		elif e.hp < e.max_hp or _heat(e)>0 or e.marked or e.get("spot",0.)>0.:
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
			"impact": _shock(p,t,fx.radius,_pressure(p))
			"returned": Exchange.restart(self,p,t)
			"crane": Exchange.hoist(self,p,t)
			"kill": _blast(p,t,_impact_lift(fx),Chips.seed_for(fx.x,fx.z))
			"build", "upgrade", "sell": _construction(p, fx.kind, t)
			"salvage": _pickup(fx,p,t)
			"spill": _splash(p,t,_wash_radius(game.spill))
			"wash":
				# Keep the protected cargo readable through a small fan of spray.
				var spray:=p-Map.lift(.23)
				_sparks(spray, Vector2.UP,t,FOAM,9,22.)
				_streak(spray-Vector2(8,0),spray+Vector2(8,0),2.,Color(STEAM,1.-t))
			"drop": _snap(p,t)
			"crush","plate": _breakup(p,t,fx.kind=="plate",Chips.seed_for(fx.x,fx.z))
			"shunt","rush","jam": _skid(p,t,fx.kind == "rush")

	# Lay the sight line, live cables and ram direction above weapon trails.
	# Reserve decisions before any routine stat bars or income captions.
	_live_tethers(game)
	for e in game.enemies:
		if _heat(e) >= 1.: _vent(e)
	for w in game.wrecks:
		if _drivers.has(w.owner):
			var driver: Dictionary = _drivers[w.owner]
			if Exchange.rebuilding(driver): Exchange.weld(self,w,driver)
			else: _cable(w,driver,time)
		occupied.append(Rect2(_point(w).round()-Vector2(21,13),Vector2(42,30)))
	for e in game.enemies:
		if e.type != "boss": continue
		if e.warning > 0 or e.rush > 0: BossSignals.paint(self,e,time)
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
	return Map.magnification<=1.001 or Rect2(0,48,1280,602).has_point(p)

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
		draw_line(attach,tip,Survey.PAPER,1.,true)
	draw_string_outline(FONT,pos,caption,HORIZONTAL_ALIGNMENT_LEFT,width,TYPE_SIZE,3,KEYLINE)
	var warmth:float=_firing.get(t.id,0.)
	draw_string(FONT,pos,caption,HORIZONTAL_ALIGNMENT_LEFT,width,TYPE_SIZE,Survey.PAPER.lerp(GOLD,warmth))

# Torn wisps at the scale of a wheel. The two planes share the effect pool.
func _puff(at: Vector2, size: float, color: Color) -> void:
	var r:=maxf(1.,size*.86)
	_quad[0]=at+Vector2(-.81,-.26)*r
	_quad[1]=at+Vector2(.32,-1.02)*r
	_quad[2]=at+Vector2(1.22,.27)*r
	_quad[3]=at+Vector2(-.27,.84)*r
	_edge.paint(self,_quad,Color(color,color.a*.62))
	draw_circle(at+Vector2(-.42,.1)*r,r*.61,Color(color,color.a*.49),true,-1.,true)

var _road_dust := SAND
var _road_chip := EARTH
const _MARGIN := Rect2(-128,-128,1536,976)

func _surface(palette: Dictionary) -> void:
	_road_dust = palette.get("foam",palette.get("chalk",palette.get("halite",SAND)))
	_road_chip = palette.get("slate",palette.get("iron",EARTH))

func _dust(e: Dictionary, time: float) -> void:
	if Game.airborne(e) or absf(e.x) > -Game.VISIBLE_FROM: return
	var p := Map.actor(e)
	if not _MARGIN.has_point(p): return
	_brakes(e,time)
	var swimming: bool = e.get("afloat",false)
	var dirt: bool = e.burrowed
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

func _boss_badge(e: Dictionary, bar: Rect2) -> void:
	if e.get("trial","")=="train":
		# The two ochre tanks are the two claims on water. The exposed
		# load falls first. The white line below remains the cab's gauge.
		var pos:=_label_slot(bar.get_center()-Vector2(0,24),106)
		var text:="DRAW   −%d"%e.damage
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
	# The HUD carries the countdown. Keep the cab identified and flashing.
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
	if t<.23:_glint(center,17.*(1.-t),GOLD,1.-t/.23)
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
	_quad[1]=at+axis-corner*.72
	_quad[2]=at+axis*.61+corner
	_quad[3]=at-axis*.89+corner*.74
	_edge.paint(self,_quad,Color(METAL[i%4],opacity))
	draw_line(_quad[2],_quad[3],Color(INK,opacity),1.43,true)
	draw_line(_quad[0],_quad[1],Color(LIGHT,(.41+.48*absf(sin(pose.w)))*opacity),.94,true)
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

func _vent(e: Dictionary) -> void:
	var engine:Vector2 = Map.actor(e) + Vector2.from_angle(e.angle)*Map.plane()*e.length*7*Map.model_scale()
	engine-=Map.lift((.41 if e.type!="boss" else .65)*Map.vehicle_height())
	draw_rect(Rect2(engine-Vector2(9,3),Vector2(18,7)),INK)
	draw_rect(Rect2(engine-Vector2(8,2),Vector2(16,5)),Color(EMBER,.86+.14*sin(app.clock*8)))
	# Three wavy coils are recognizable by shape even without the orange.
	for i in 3:
		var base := engine+Vector2(5*i-5,2)
		var sway := 1.8*sin(app.clock*7+i*.9)
		var line := PackedVector2Array([base,base+Vector2(-sway,-4),base+Vector2(sway,-8),base+Vector2(0,-12)])
		draw_polyline(line,INK,4,true)
		draw_polyline(line,LIGHT,2,true)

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
	if e.get("burrowed",false):return 13.*Map.model_scale()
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
	if compact and not boss and heat < .6 and e.hp == e.max_hp and not slowed and not e.marked:
		return
	var length := 52 if boss else (18 if compact else 25)
	var height := (5 if boss else (2 if compact else 3))+(2 if high_contrast else 0)
	var gauge_visible := heat > 0 and (not compact or heat >= .6)
	var lift:=_gauge_lift(e,app.rigs.instances.get(e.id) if e.type=="kite" else null)
	var bar := Rect2((p-Vector2(length*.5,lift)).round(), Vector2(length,height))
	var left := 11 if e.marked else 2
	var above := 9 if boss else 2
	var below := 6 if gauge_visible else 2
	var seat := bar.grow_individual(left,above,6 if e.get("spot",0.)>0. else 2,below)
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
	var visible_hp:=Survey.health_visible(e,_inspect,_focus.get("id",-1))
	var span:=48 if boss else (17 if e.id==_inspect or high_contrast else 14)
	var pos0:=(bar.get_center()-Vector2(span*.5,0)).round()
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
		if high_contrast and slowed:
			draw_line(pos0-Vector2(0,2),pos0+Vector2(span,-2),Color.WHITE,1,true)
	if focused:
		var tip:=bar.get_center()-Vector2(0,2)
		for side in [-1,1]:
			var arm:=tip+Vector2(side*3.5,-3.5)
			draw_line(tip,arm,KEYLINE,3.,true)
			draw_line(tip,arm,Color.WHITE if high_contrast else Survey.SEAL,1.4,true)
	if e.marked:
		_nut(pos0-Vector2(5,0),3.1,GOLD)
	if e.get("spot",0.)>0.:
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

static func _cable_path(a: Vector2, b: Vector2, progress: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var extension := smoothstep(0.,.36,progress)
	var slack := lerpf(12.,1.,smoothstep(.36,1.,progress))
	for i in 13:
		var f := i/12.
		points.append(a.lerp(b,extension*f)+Vector2(0,4*slack*f*(1-f)*extension))
	return points

# A rehearsal, legacy board or trial can be drawing without campaign stock.
func _vehicle_socket(driver:Dictionary,key:String)->Vector2:
	var rigs=app.get("rigs") if app else null
	if rigs and rigs.has_method("vehicle_socket"):
		return rigs.vehicle_socket(driver.id,driver.get("trial",key))
	return Vector2.INF

func _picker_eye(picker:Dictionary)->Vector2:
	var eye:=_vehicle_socket(picker,"scrapper")
	return eye if eye.is_finite() else Map.actor(picker)-Map.lift(.5*Map.vehicle_height())

func _cable(w: Dictionary, picker: Dictionary, time: float) -> void:
	var cab := _picker_eye(picker)
	var hitch := Map.actor(w)-Map.lift(.42)
	var f := _hook_progress(w,picker)
	var path := _cable_path(cab,hitch,f)
	if cab.distance_squared_to(path[-1]) < 2:
		return
	draw_polyline(path,INK,3.5,true)
	draw_polyline(path,EMBER if w.hooked else GOLD,1.5,true)
	for i in range(1,12,3):
		draw_line(path[i],path[i+1],LIGHT,2,true)
	draw_circle(cab,5,INK,true,-1.,true)
	draw_circle(cab,3,EMBER,true,-1.,true)
	var tip := path[-1]
	draw_arc(tip,5,0,PI*1.53,10,INK,6,true)
	draw_arc(tip,5,0,PI*1.53,10,LIGHT,3,true)
	if f < 1:
		var pulse := fmod(time*2.8,1.)
		draw_circle(tip,6+9*pulse,Color(GOLD,1-pulse),false,2,true)

func _snap(p: Vector2, t: float) -> void:
	for side in [-1,1]:
		var tip := p+Vector2(side*24*t,-12-16*sin(t*PI))
		var end := p+Vector2(side*35,-10+8*t)
		draw_line(tip,end,Color(INK,1-t),5,true)
		draw_line(tip,end,Color(GOLD,1-t),2,true)
		_sparks(tip,Vector2(side,-1),t,GOLD,4,18)

# The wire leaves the real fairlead. First throw, tension, then the painted
# sleeve runs back with the line. The wreck is usable until the final tick.
static func _lead_point(drum:Vector2,hitch:Vector2,f:float,station:float)->Vector2:
	var reach:=smoothstep(0.,.14,f)
	var bow:=minf(Map.lift(.32).y,drum.distance_to(hitch)*.16)
	var sag:=bow*reach*(1.-smoothstep(.14,.71,f))
	return drum.lerp(hitch,reach*station)+Vector2(0,4.*sag*station*(1.-station))

func _haul(drum:Vector2,hitch:Vector2,f:float):
	if drum.distance_squared_to(hitch)<4. or f<.006:return
	for j in _lead.size():_lead[j]=_lead_point(drum,hitch,f,j/12.)
	draw_polyline(_lead,INK,3.1,true)
	draw_polyline(_lead,STEEL,1.15,true)
	var axis:=_lead[11].direction_to(_lead[12])
	# A shackle pin on the load. Its yellow ferrule travels toward the drum.
	var pin:=_lead[-1]
	draw_line(pin-axis.orthogonal()*3.,pin+axis.orthogonal()*3.,INK,4.,true)
	draw_line(pin-axis.orthogonal()*2.5,pin+axis.orthogonal()*2.5,GOLD,1.8,true)
	if f<.14:return
	var pos:=_lead_point(drum,hitch,f,clampf((1.-f)/.86,0.,1.))
	var along:=drum.direction_to(hitch)
	draw_line(pos-along*5.,pos+along*5.,INK,5.,true)
	draw_line(pos-along*4.,pos+along*4.,GOLD,3.1,true)
	draw_line(pos-along*3.,pos-along,LIGHT,3.1,true)

func _live_tethers(game:Game):
	for tower in game.towers:
		if tower.get("latch",-1)>=0:
			for cab in game.enemies:
				if tower.latch==cab.id:
					_tether(tower,cab)
					break

func _reel_line(w:Dictionary):
	if w.get("reeling",-1)>=0:
		var t:Dictionary=app.game.tower_at(w.reeling)
		if t:
			var drum:=_attachment(t)
			var f:float=clampf(w.wound/app.game.reel_seconds(),0,1)
			_haul(drum,_point(w)-Map.lift(.31),f)

func _wreck(w: Dictionary, driver: Dictionary, time: float, contrast: bool, pointed: bool) -> void:
	var p := Map.actor(w).round()
	var repair := Exchange.rebuilding(driver)
	var hover:=not repair and pointed
	var tint := (Color.WHITE if contrast else EMBER) if w.hooked else GOLD
	_reel_line(w)
	# A brass notch and number below the chassis leave its hitch clear.
	var c:=p+Vector2(0,10)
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
	if absf(x+40-p.x) > 35 or y < p.y-80:
		var hitch := p-Map.lift(.42)
		var stem := Vector2(x+40,y+20)
		draw_line(stem,hitch,INK,3,true)
		draw_line(stem,hitch,tint,1,true)
	var action:="TOWING" if w.hooked else ("REBUILD" if repair else "HOOKING")
	draw_string_outline(FONT,pos-Vector2(0,2),action,HORIZONTAL_ALIGNMENT_CENTER,80,14,3,KEYLINE)
	draw_string(FONT,pos-Vector2(0,2),action,HORIZONTAL_ALIGNMENT_CENTER,80,14,LIGHT if contrast else tint)
	if not w.hooked:
		var first:=Vector2(x+15,y+18)
		draw_rect(Rect2(first-Vector2.ONE,Vector2(52,4)),KEYLINE)
		draw_rect(Rect2(first,Vector2(50*f,2)),GOLD)

# A thin edge at the exact reach of the water, with streaks and white
# caps confined to the road. A heavy full-screen tint would hide traffic.
static func _wash_radius(spill: Dictionary = {}) -> float:
	return spill.get("radius",Game.SPILL_RADIUS)*Map.pixels().x

static func _wash_remaining(spill: Dictionary) -> float:
	return clampf(spill.time/spill.get("duration",Game.SPILL_SECONDS),0,1)

func _wash(spill: Dictionary, time: float) -> void:
	var center := Vector2(spill.x,spill.z)
	var p := Map.screen(center)
	var radius := _wash_radius(spill)
	var remaining := _wash_remaining(spill)
	var reach := radius/Map.pixels().x
	var alpha := minf(1.,remaining*10.)
	draw_set_transform(p,0,Map.plane())
	for i in 40:
		var angle:=-PI*.5+i*TAU/40.
		var tint:=FOAM if i<remaining*40 else WATER
		draw_arc(Vector2.ZERO,radius,angle,angle+.082,3,Color(tint,.94*alpha),1.28,true)
	draw_set_transform(Vector2.ZERO)
	# Only the foam travels. Cache the relevant world points and their tangents
	# once at placement, even when the pool covers both quarry approaches.
	if not is_same(spill,_last_spill):
		_last_spill = spill
		_wet_marks.clear()
		_wet_lane(app.game.map.road,center,reach)
		if app.game.map.merge>=0: _wet_lane(app.game.map.lower,center,reach,true)
	var stride := 3-tier
	for j in range(0,_wet_marks.size(),stride*2):
		var origin := _wet_marks[j]
		var axis := _wet_marks[j+1]
		var i := int(origin.z)
		var dir := Vector2(axis.x,axis.y)
		var swell := fmod(time*1.7+i*.296,1.)
		var scale := (1-swell)*alpha
		var a := Map.screen(Vector2(origin.x,origin.y))+Map.plane()*dir.orthogonal()*axis.z*Map.model_scale()*(26-5*swell)
		var b := a + dir*Map.plane()*(6+13*swell)
		if tier > 0: _streak(a,b,4,Color(WATER,scale))
		draw_line(a,b,Color(FOAM if i%3 else SALT,scale),2,true)

func _wet_lane(road:Array,center:Vector2,reach:float,secondary:=false):
	for i in range(0,road.size()-1,2):
		if secondary and app.game.map.lower_distances[i]>=app.game.map.merge:break
		if app.game.rules.elevation(app.game.map,app.game.map.lengths(int(secondary))[i]) > .35: continue
		var point:Vector2 = road[i]
		if center.distance_squared_to(point) >= reach*reach: continue
		var dir := point.direction_to(road[i+1])
		_wet_marks.append(Vector3(point.x,point.y,i))
		_wet_marks.append(Vector3(dir.x,dir.y,sin(i*4.31)))

func _splash(p: Vector2, t: float, radius: float) -> void:
	var r := radius*(1-pow(1-t,3))
	var alpha := 1-t
	draw_set_transform(p,0,Map.plane())
	for i in 9:
		var angle:=i*.698+.18*sin(i*5.8)
		draw_arc(Vector2.ZERO,r*(.94+.057*sin(i*3.7)),angle,angle+.31+.16*cos(i*23.),6,Color(FOAM,alpha*.66),2.2,true)
	draw_set_transform(Vector2.ZERO)
	var drops := _count(34)
	for i in drops:
		var dir := Vector2.from_angle(i*TAU/drops)
		var a := p + Map.plane()*dir*r*(.84+.145*sin(i*12.27))
		a.y -= (8+i%6*8)*4*t*(1-t)
		_puff(a,4,Color(WATER,alpha))
		draw_line(a,a+dir*2.25-Vector2(0,3.2),Color(SALT if i%2 else FOAM,alpha),2.8,true)

# Pointed streaks and four-point glints give the shots a bright central pixel.
func _streak(a: Vector2, b: Vector2, half_width: float, color: Color) -> void:
	if a.distance_squared_to(b) < 1:
		return
	var side := a.direction_to(b).orthogonal() * half_width
	var peak := a.lerp(b,.68)
	_quad[0] = a
	_quad[1] = peak+side
	_quad[2] = b
	_quad[3] = peak-side
	_edge.paint(self,_quad,color)

func _glint(at: Vector2, radius: float, tint: Color, alpha: float) -> void:
	var p := at
	_streak(p-Vector2(radius,0),p+Vector2(radius,0),radius*.28,Color(tint,alpha))
	_streak(p-Vector2(0,radius),p+Vector2(0,radius),radius*.24,Color(tint,alpha))
	draw_circle(p,1.87,Color(LIGHT,alpha),true,-1.,true)

func _sparks(p: Vector2, direction: Vector2, t: float, tint: Color, count: int, reach: float) -> void:
	var phase:=direction.angle()*1.72
	for i in _count(count):
		var a := direction.rotated(sin(i*3.763+phase)*1.54)
		var r := reach*(.76+.24*cos(i*7.25+phase))
		var tip := p + a*r*(1-(1-t)*(1-t)) + Vector2(0,reach*t*(t-.76))
		_streak(tip-a*(3+7*(1-t)),tip,1.65-.8*t,Color(tint if i%2 else LIGHT,1-t))

# Selected towers keep the full trace. Shorten routine afterimages in a
# crossfire without losing the first impact or changing any simulated time.
func _crossfire(fx: Dictionary, end: Vector2) -> float:
	if app.selected >= 0 and fx.get("tower_id",-1) == app.selected: return 0.
	return _pressure(end)

# The hit lands on the simulation tick. Only the hot tail of the trace and
# secondary grit persist. A short white core records the initial direction.
static func _tail_fraction(distance: float, t: float) -> float:
	if distance<1.: return 1.
	return 1.-minf(.61,(30.-12.*t)/distance)*(1.-smoothstep(0.,.68,t))

func _tracer(p: Vector2, q: Vector2, t: float, visible: float, width: float) -> void:
	var dir := p.direction_to(q)
	var fade := visible*maxf(0.,1.-t/.68)
	if fade>0.:
		var tail := p.lerp(q,_tail_fraction(p.distance_to(q),t))
		draw_line(tail,q,Color(COPPER,fade),3*width,true)
		draw_line(tail,q,Color(LIGHT,fade),1.,true)
	if t<.48:
		var force := visible*(1.-t/.48)
		_streak(p-dir*3,p+dir*16.,5.*width,Color(GOLD,force))
		_streak(p,p+dir*10.,2.*width,Color(LIGHT,force))
	elif _count(1):
		_puff(p+dir*6.+Vector2(4,-8)*t,3+3*t,Color(STEAM,.51*visible))
	_sparks(q,dir,t,GOLD,ceili(4*width),24*width)
	if t<.36: _glint(q,7*(1.-t/.36),LIGHT,visible)

# A brass casing leaves the receiver, tumbles above its own small shadow,
# bounces once and goes dark. No free-running timers or emitter nodes.
func _brass(base: Vector2, heading: Vector2, height: float, t: float) -> void:
	if not _count(1): return
	var flight := minf(t,.74)+maxf(0.,t-.74)*.35
	var side := heading.orthogonal()
	var shadow := base+((9.+31.*flight)*side-9.*flight*heading)*Map.plane()
	var at := shadow-Vector2(0,_metal_height(t,height,10.))
	var axis := Vector2.from_angle(heading.angle()+flight*15.)*3.2
	var fade := minf(1.,(1.-t)*6.)
	draw_line(shadow-Vector2(3,0),shadow+Vector2(3,0),Color(INK,.48*fade),2.,true)
	draw_line(at-axis,at+axis,Color(INK,fade),4.,true)
	draw_line(at-axis,at+axis,Color(BRASS,fade),2.,true)
	draw_line(at-axis,at,Color(LIGHT,fade),1.,true)

# Night watch opens the shutter without showering the cab in sparks.
func _spot(p: Vector2, q: Vector2, t: float, a: float, width: float) -> void:
	var side:=p.direction_to(q).orthogonal()
	var fan:=10.*width*(1.-.16*t)
	_quad[0]=p-side*2.
	_quad[1]=p+side*2.
	_quad[2]=q+side*fan
	_quad[3]=q-side*fan
	_edge.paint(self,_quad,Color(LIGHT,.145*a))
	_glint(p,6*a,LIGHT,a)
	draw_arc(q,fan*.87,p.angle_to_point(q)-.86,p.angle_to_point(q)+.86,10,Color(LIGHT,.78*a),1.3,true)

static func _attachment(t:Dictionary)->Vector2:
	var offset:=_muzzle(t.type,t.level,t.branch,t.angle)
	return _point(t)+Vector2(offset.x,offset.z)*Map.pixels()-Map.lift(offset.y)

# Winch stays attached to the live cab position until the simulation lets go,
# even if the original impact has left the pool under load.
static func fairlead(t:Dictionary,e:Dictionary)->Vector2:
	var center:=Vector2(e.x,e.z)
	var local:=(Vector2(t.x,t.z)-center).rotated(-e.angle)
	var half_length:float=minf(.85,e.length*.38)
	var half_width:float=minf(.39,e.length*.22)
	var along:=maxf(absf(local.x)/maxf(.01,half_length),absf(local.y)/maxf(.01,half_width))
	return center+(local/maxf(along,1.)).rotated(e.angle)

func _tether(t:Dictionary,e:Dictionary):
	var drum:=_attachment(t)
	var hitch:=Map.screen(fairlead(t,e))-Map.lift(e.get("height",0.))-Vector2(0,_cab_lift())
	var a:=clampf(t.line_time*10.,.4,.9)
	draw_line(drum,hitch,Color(INK,a),2.8,true)
	draw_line(drum,hitch,Color(STEEL,a),1.,true)
	_nut(hitch,2.8,GOLD)

func _embers(e:Dictionary,time:float):
	var p:=_point(e)-Vector2(0,_cab_lift())
	var age:=fposmod(time*3.+e.id*.38,1.)
	var a:=minf(1.,e.burn*4.)
	_streak(p+Vector2(-3,1),p+Vector2(1+2*sin(time*13),-7.-4*age),3.,Color(COPPER,a))
	_streak(p,p+Vector2(3,-5.-4*age),1.7,Color(GOLD,a))
	if _count(1):_puff(p+Vector2(6*age,-5.-11*age),2.+3*age,Color(ASH,a*(1.-age)))

# Project a handful of tongues inside the very same shortened sector as the
# simulation. Never paint past a protected wreck or through a rock outcrop.
func _burner(fx:Dictionary,p:Vector2,heading:Vector2,t:float,a:float,width:float):
	var branch:int=fx.get("branch",-1)
	var spread:=.62 if branch==0 else (.235 if branch==1 else .41)
	var reach:float=fx.get("radius",0.)
	if reach<=0.:return
	var site:=Vector2(fx.x,fx.z)
	var rays:=3+2*tier
	var lift:=Map.lift(fx.get("target_height",0.))
	var origin:=Map.screen(site)-lift
	for i in rays:
		var f:=i*2./(rays-1)-1.
		var dir:=heading.rotated(f*spread+fx.get("swing",0.))
		var span:float=app.game.map.sight_limit(site,dir,reach)
		var phase:=sin(5.7*i+fx.x*.73+11.*t)
		var strength:=.89+.08*phase-.07*absf(f)
		var q:=origin+dir*Map.pixels()*span*strength-Vector2(0,4.+t*10.)
		var hot:=p.lerp(q,.26+.29*t+.09*phase)
		var w:=(2.2+2.4*(1.-absf(f)))*width
		_streak(p.lerp(hot,t),q,w,Color(EMBER,.76*a))
		_streak(p,hot,w*.59,Color(GOLD,.9*a))
		if i%2==1 and _count(1):
			_puff(q+Vector2(5,-7)*t,3.+3.*t,Color(ASH,.79*a))
	_glint(p,5.*width,LIGHT,.66*a)

func _water_jet(p:Vector2,q:Vector2,t:float,a:float,width:float,extra:String):
	var side:=p.direction_to(q).orthogonal()
	var jet:=width*(1.5 if extra=="surge" else 1.)
	var from:=p.lerp(q,smoothstep(.51,1.,t))
	var bend:=from.lerp(q,.48)+side*sin(t*18.)-Vector2(0,jet*2.)
	_jet[0]=from
	_jet[1]=bend
	_jet[2]=q
	draw_polyline(_jet,Color(WATER,.85*a),4.5*jet,true)
	draw_polyline(_jet,Color(STEAM,.95*a),maxf(1.,1.95*jet),true)
	_sparks(q,p.direction_to(q),t,FOAM,8,26*jet)
	for i in _count(3):
		var phase:=fposmod(t*2.4+i*.33,1.)
		var at:=q+side*phase*(9. if i%2 else -9.)-Vector2(0,4.+16.*phase)
		_puff(at,2.+3*phase,Color(STEAM,(1.-phase)*.7*a))

# A true delayed lob. The ground burst is an independent event, so a sold
# crew or cancelled wave cannot leave a false impact in the next phase.
static func _flight(p:Vector2,q:Vector2,t:float)->Vector2:
	var rise:=minf(Map.lift(1.84).y,18.+p.distance_to(q)*.28)
	return p.lerp(q,t)-Vector2(0,4.*t*(1.-t)*rise)

# A short, broken wake traces the actual arc. Keep a moving wedge at
# its head so pausing mid-flight cannot make a ball on a post.
static func _wake(p:Vector2,q:Vector2,t:float,i:int)->Vector2:
	return _flight(p,q,maxf(0.,t-.048*i))

func _lob(p:Vector2,q:Vector2,t:float,a:float):
	var head:=_flight(p,q,t)
	var axis:=_wake(p,q,t,1).direction_to(head)
	var prev:=head
	for i in range(1,5):
		var tail:=_wake(p,q,t,i)
		if tail!=prev:
			draw_line(prev.lerp(tail,.17),tail,Color(STEAM,.62-.12*i),2.45-.37*i,true)
		prev=tail
	_streak(head-axis*4.1,head+axis*2.55,1.96,INK)
	_streak(head-axis*2.67,head+axis*1.8,.87,STEEL)
	if t<.19:
		var strength:=1.-t/.19
		_glint(p,14.*strength,GOLD,strength)
		var dir:=p.direction_to(_flight(p,q,.074))
		_streak(p,p+dir*(9.+12.*strength),3.*strength,Color(LIGHT,strength))
	if t<.72:
		# The mouth stays behind as the wad clears it. Only a broken
		# wisp drifts off the line of flight.
		var center:=p+Vector2(3.,-18.)*t
		for i in _count(7):
			var theta:=TAU*i/7.+t
			var rim:=center+Vector2(cos(theta),.61*sin(theta))*(3.+t*16.)
			_puff(rim,1.8+4.*t,Color(STEAM,(.61-.81*t)*(.9+.1*sin(i))))
	if t<.57:
		for i in _count(4):
			var loc:=p+Vector2.from_angle(1.53*i)*(2.+14.*t)-Vector2(0,19*t)
			_puff(loc,3.+6*t,Color(STEAM if i%2 else ASH,.72*(1.-t/.57)))
	for i in _count(4):
		var u:=t-.06*i-.05
		if u>0.:_puff(_flight(p,q,u),1.8+.77*i,Color(_road_dust,.62-i*.12))

func _burst(p:Vector2,q:Vector2,t:float,a:float,width:float,kind:String,jump:bool):
	var dir:=p.direction_to(q)
	if not jump and t<.64:
		var fade:=a*(1.-t/.64)
		_streak(p,p+dir*11.,4.*width,Color(BRASS,fade))
		var end:=p.lerp(q,1.-.46*t)
		_streak(end-dir*21.,end,1.6*width,Color(LIGHT,fade))
	if kind=="rack":
		for i in _count(6):
			var at:=p.lerp(q,(i+.6)/6.)+Vector2(-4,-12)*t
			_puff(at,2.+6.*t,Color(ASH if i%2 else STEAM,.56*a))
		if t<.25:_glint(q,16.*(1.-t/.25),GOLD,a)
	else:
		if t<.21:_glint(q,9.*(1.-t/.21),LIGHT,a)
		for i in _count(4):
			var at:=q+Vector2.from_angle(1.53*i)*(3.+13.*t)
			_puff(at,3.+5.*t,Color(INK if i%2 else ASH,.88*a))
	_sparks(q,Vector2.UP,t,BRASS,6,27.*width)

func _line_pull(p: Vector2, q: Vector2, t: float, visible: float, width: float) -> void:
	var slack := 7.*(1.-smoothstep(0.,.55,t))
	var hook := q.lerp(p,smoothstep(.61,1.,t))
	var eye := p.lerp(hook,.5)+Vector2.DOWN*slack
	_line[0] = p
	_line[1] = eye
	_line[2] = hook
	draw_polyline(_line,Color(INK,visible),maxf(2.5,4.*width),true)
	draw_polyline(_line,Color(STEEL,visible),1.,true)
	var normal := eye.direction_to(hook).orthogonal()
	draw_line(hook-normal*4,hook+normal*4,Color(INK,visible),5.,true)
	draw_line(hook-normal*3,hook+normal*3,Color(GOLD,visible),3.,true)
	_sparks(q,p.direction_to(q),t,GOLD,ceili(3*width),21*width)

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
		var from:=Map.screen(Vector2(fx.x,fx.z+.68))-Map.lift(1.295)
		for i in _count(9):
			var progress:=clampf(u*1.48-.057*i,0.,1.)
			var curl:=Vector2(1.7*sin(3.1*i),-6.-i*.56)*sin(PI*progress)
			_puff(from.lerp(at,progress)+curl,1.35+progress*4.,Color("c6e0ec",.53*(1.-u)))
		return
	if kind=="bell":
		if u<.53:_glint(at,4.*(1.-u/.53),Color("b9d9ea"),1.-u/.53)
		return
	if kind in ["scale","capstan","decant"]:
		_sparks(at,Vector2.UP,u,BRASS,4,19.)
		return
	for i in _count(5):
		var drift:=Vector2(2.*(i-2),-8.-i*3.)*u
		if kind=="gang":_streak(at+drift,at+drift+Vector2(2,-4),1.36,Color(STEAM,.71*(1.-u)))
		elif kind=="sorter":_streak(at+drift,at+drift+Vector2(3.,-4.).rotated(i+u*4.),1.9,Color(SAND,1.-u))
		else:_puff(at+drift,1.6+u*3.,Color(STEAM,.77*(1.-u)))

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
			var span:float=.465 if fx.get("branch",-1)==1 else .361
			var age:float=fx.get("age",0.)
			var kick:=smoothstep(.64,.991,clampf(1.-age*(2.21 if span>.45 else 2.83),0.,1.))
			offset=seat+Vector3(span-.036*kick,.435+.11*span*kick,.167).rotated(Vector3.UP,-aim.angle())
		if (fx.type in ["watch","pitch","standpipe"] or (t<.1 and fx.type in ["repeater","sight","flak","mortar","rack"])) and app:
			var rig=app.get("rigs")
			if rig and rig.has_method("working_tip"):
				var local:Vector3=rig.working_tip(fx)
				if local.is_finite():offset=local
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
			var rig:Dictionary=app.game.tower_at(fx.get("tower_id",-1))
			if rig.get("latch",-1)>=0:
				# The persistent tether follows the moving cab. Avoid double ink.
				_sparks(q,p.direction_to(q),t,GOLD,ceili(3*width),21*width)
			else: _line_pull(p,q,t,a,width)
		"mortar": _lob(p,q+Vector2(0,_cab_lift()),t,a)
		"repeater","nest": _tracer(p,q,t,a,width)
		"blade": _sparks(q,p.direction_to(q),t,GOLD,ceili(8*width),38*width)
		"sight":
			if not jumping: _brass(base,heading,height,t)
			var dir:=p.direction_to(q)
			if t<.47:
				var intensity:=a*(1.-t/.47)
				draw_line(p,q,Color(STEAM,.53*intensity),1.,true)
				_streak(q-dir*21.,q,1.3,Color(LIGHT,intensity))
				if not jumping:
					var flank:=dir.orthogonal()*width
					draw_colored_polygon(PackedVector2Array([p,p+dir*5.+flank*4.,p+dir*21.*width,p+dir*5.-flank*4.]),Color(GOLD,intensity))
					_glint(p+dir*4.,12*width,LIGHT,intensity)
			_sparks(q,dir,t,BRASS,4,18)
		"pitch": _burner(fx,p,heading,t,a,width)
		"standpipe": _water_jet(p,q,t,a,width,extra)
		"rack","flak": _burst(p,q,t,a,width,fx.type,jumping)
		"comb":
			var tyre:=q+Vector2(0,_cab_lift())
			_sparks(tyre,Vector2.UP,t,BRASS,4,13)
			if _count(1):_puff(tyre+Vector2(-3,-6)*t,3.+5*t,Color(_road_dust,a*.66))

func _shock(origin: Vector2, t: float, radius: float, load: float) -> void:
	var q:=origin-Vector2(0,_cab_lift())
	var spread := radius*Map.pixels().x * (1-(1-t)*(1-t))
	var alpha := (1-t)*(1.-.55*load)
	# A broken pressure front. Let the farthest chips carry the radius.
	for i in 7:
		var angle:=i*.894+sin(19.*i)*.212
		var a:=Vector2.from_angle(angle)
		var b:=Vector2.from_angle(angle+.28+.12*cos(5.*i))
		_streak(origin+a*Map.plane()*spread,origin+b*Map.plane()*spread*(.92+.08*sin(i)),1.85,Color(_road_dust,.63*alpha))
	var pieces := _count(11-roundi(6*load))
	for i in pieces:
		var dir := Vector2.from_angle(i*2.401)
		var loc := origin + dir*Map.plane()*spread*(.8+.1*sin(i*8.2))
		_puff(loc,3+6*t,Color(_road_chip if i%2 else _road_dust,.79*alpha))
		if i%2 and (load<.5 or i%4==1):
			_metal(origin,dir*(55+i*3),t,i,1.,15+i%4*4)
	if t < .62:
		_puff(q,(1-t)*17,Color(EMBER if t<.21 else ASH,alpha))
		if t<.21:_glint(q,27*alpha,LIGHT,alpha)
	_sparks(q,Vector2.UP,t,GOLD,7,40)

func _blast(ground:Vector2,t:float,height:float,seed:float):
	var p:=ground-Vector2(0,height)
	var load := _pressure(p)
	var smoke := (1.-.60*load)*(1.-t)
	var spread := 1-(1-t)*(1-t)*(1-t)
	var age := minf(1,t*3.66)
	var clouds := _count(5)
	for i in clouds:
		var normal:=Vector2.from_angle(seed+i*2.401)
		var loc:=p+normal*spread*16.-Vector2(0,28.*t)
		var size:=3.95+5.46*sin(t*PI)
		_puff(loc,size,Color(INK,.85*smoke))
		_puff(loc-Vector2(2,4),size*.74,Color(ASH,smoke))
		if age < 1:
			_puff(loc,size+2,Color(EMBER,1-age))
			_puff(loc-Vector2(1,3),size*.74,Color(GOLD,1-age))
	if age < 1:
		_glint(p,24*(1-age),LIGHT,1-age)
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
		_glint(at,5.*(1.-f),LIGHT,(1.-f)*(1.-f))
		_sparks(at,Vector2(-1.+2.*i,.58),f,GOLD,4,13.)

const RETURN_END:=.31
static func _retrieve(hitch:Vector2,drum:Vector2,t:float)->Vector2:
	return hitch.lerp(drum,smoothstep(0.,RETURN_END,t))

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
			if t<=RETURN_END:
				var drum:=_attachment(crew)
				var truss:=_retrieve(p-Map.lift(.31),drum,t)
				draw_line(drum,truss,INK,3.,true)
				draw_line(drum,truss,STEEL,1.25,true)
				var axis:=p.direction_to(drum).rotated(.21*sin(t*16.))
				if not axis.is_zero_approx():
					draw_line(truss-axis*6.,truss+axis*6.,INK,7.,true)
					draw_line(truss-axis*5.,truss+axis*5.,BRASS,4.5,true)
					draw_line(truss-axis.orthogonal()*3.,truss+axis.orthogonal()*3.,STEEL,2.,true)
			elif t<.46:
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
		if fx.kind not in ["kill","strip","salvage","drop","theft","crush","spill","leak","build","upgrade","sell"]: continue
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
	if not fx.get("value",0) and fx.kind not in ["drop","crush","spill"]:
		return
	var t := clampf(fx.age / fx.duration,0,1)
	var alpha := minf(1,4*(1-t))
	var p := Map.actor(fx)
	if not _visible_anchor(p):return
	p -= Vector2(0,23+28*t)
	var label := "%+d" % int(fx.get("value",0))
	var tint := GOLD
	var width := 34
	var marked := int(fx.get("tag_bonus",0))
	match fx.kind:
		"kill":
			if fx.get("flying",false):
				p.y -= _impact_lift(fx)
			if marked:
				label = "%+d" % (fx.value-marked) if fx.value>marked else ""
				if label:
					width += 29
		"strip":
			p += Vector2(32,12)
			label = "WRECK +%d" % fx.get("gain",Game.WRECK_STEP)
			width = 76
			tint = LIGHT
		"salvage":
			# Lift quickly to clear the hitch, then hold the exact payout
			# still long enough to read it at either simulation speed.
			p.y+=28.*t-18.*(1.-pow(1.-minf(1.,t/.36),3.))
			p.x-=14
			width=48
		"theft","crush","drop":
			# Collecting while a hook is in flight cuts it and pays out
			# immediately. The payment alone is the important feedback.
			if fx.kind == "drop" and not app.game.wrecks.any(func(w): return w.x == fx.x and w.z == fx.z):
				return
			label = "%d SCRAP STOLEN"%fx.value if fx.kind=="theft" else LOST[fx.kind]
			width = 124 if fx.kind=="theft" else 74
			tint = LIGHT if fx.kind=="drop" else EMBER
		"spill":
			label = "−%d "%fx.value+Reserve.short_name(app.game.reserve_id) if fx.value else "FREE"
			width = 80
			tint = FOAM
		"leak":
			# One receipt at the gauge even when multiple cabs arrive.
			return
		"build", "upgrade", "sell":
			p.y -= 29
			width = 46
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
	if marked:
		if label:
			_text(pos,label,GOLD,alpha,34)
			pos.x += 34
		_text(pos,"+%d" % marked,ICE,alpha,29)
	elif fx.kind == "salvage":
		draw_rect(Rect2(pos-Vector2(0,17),Vector2(width,22)),Color(INK,alpha*.86))
		_nut(pos+Vector2(9,-6),7,Color(GOLD,alpha))
		_text(pos+Vector2(16,0),label,LIGHT,alpha,31)
	else:
		_text(pos,label,tint,alpha,width)
