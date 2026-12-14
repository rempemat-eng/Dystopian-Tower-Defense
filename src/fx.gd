extends Node2D
## All particles are a function of simulation age. Pausing and changing speed
## affect debris, smoke and damage cues together, without per-particle nodes.
const Survey = preload("res://src/survey.gd")
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const Exchange = preload("res://src/exchange_fx.gd")
const BossSignals = preload("res://src/boss_signals.gd")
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
const PERSPECTIVE := Vector2(1,.75)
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
var _wet_marks := PackedVector3Array()
var _last_spill: Dictionary = {}
var _quad := PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
var _paint := PackedColorArray([Color.WHITE])
var _uv := PackedVector2Array()
var _hex := PackedVector2Array()
var _line := PackedVector2Array()
var _arc := PackedVector2Array()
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

# Local forward reach, deck and head height in metres. Project with
# the same camera pitch as the road, preserving each upgrade's separate rise.
const SEATS:=preload("res://src/depots.gd").HEIGHT
const MOUNTS := {
	"repeater":Vector3(.817,SEATS.repeater,.398), "arc":Vector3(.315,SEATS.arc,.594),
	"mortar":Vector3(.165,SEATS.mortar,.794), "winch":Vector3(.797,SEATS.winch,.97),
	"flare":Vector3(.316,SEATS.flare,.645)
}

static func _muzzle(type: String, level: int) -> Vector2:
	var mount: Vector3 = MOUNTS[type]
	var head := 1+.085*(level-1)
	var base := 1+.17*(level-1)
	return Vector2(mount.x*head,(mount.y*base+mount.z*head)*sqrt(1.-.75*.75))*32.*Map.tower_scale()

# One reusable draw surface lets the loose nuts travel over the HUD. No
# extra objects per kill and no income logic in the animation.
var flights := Node2D.new()

func _ready() -> void:
	_hex.resize(6)
	_line.resize(3)
	add_child(flights)
	flights.z_index = 1
	flights.draw.connect(_fly_scrap)

func _process(_dt: float) -> void:
	# Erase the last flight on the first empty frame, then leave this canvas
	# untouched between volleys.
	if _rewards or app.effects: flights.queue_redraw()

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
			flights.draw_arc(destination,11+7*f,0,TAU,24,Color(GOLD,1-f),2,true)
			continue
		var start := Map.actor(fx)-Vector2(0,47 if fx.get("flying",false) else 14)*Map.model_scale()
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
		flights.draw_circle(tip,r+1.4,INK)
		flights.draw_colored_polygon(_hex,GOLD)
		flights.draw_line(_hex[0],_hex[1],LIGHT,2,true)
		flights.draw_circle(tip,roundf(r*.44),INK)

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
		var p := _point(e) - Vector2(0,47 if e.type=="kite" else 11)*Map.model_scale()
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

func _draw() -> void:
	var game: Game = app.game
	var time: float = app.clock
	occupied.clear()
	_particles = 0
	_surface(game.map.palette)
	_survey(game)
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
		if e.type == "boss": continue
		if _urgent(e):
			_first.append(e)
		elif e.hp < e.max_hp or _heat(e)>0 or e.marked:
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
			"pulse":
				# The axle event records a pad rather than a tower ID.
				var pad := p.round()
				_firing[pad] = maxf(1.-smoothstep(.25,.67,t),_firing.get(pad,0.))
				Exchange.pulse(self,fx,p,t)
			"returned": Exchange.restart(self,p,t)
			"crane": Exchange.hoist(self,p,t)
			"kill": _blast(p - Vector2(0,47 if fx.get("flying",false) else 8)*Map.model_scale(), t, fx.get("flying",false))
			"build", "upgrade", "sell": _construction(p, fx.kind, t)
			"salvage": _pickup(p, t)
			"spill": _splash(p,t,_wash_radius(game.spill))
			"drop": _snap(p,t)
			"crush","plate": _breakup(p, t, fx.kind == "plate")
			"shunt","rush","jam": _skid(p,t,fx.kind == "rush")

	# Lay the sight line, live cables and ram direction above weapon trails.
	# Reserve decisions before any routine stat bars or income captions.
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
	for w in game.wrecks: _wreck(w,_drivers.get(w.owner,EMPTY),time,contrast)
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

static func _aim_reason(t: Dictionary, target: Dictionary) -> String:
	if not target.is_empty():
		if t.type=="flare" and t.branch==1 and target.type=="kite":return "GLIDER FIRST"
		match Game._specialty(t,target):
			2: return "CUT CABLE"
			1:
				match t.type:
					"repeater": return "GLIDER FIRST"
					"winch": return "MARK HEAVY"
					"flare": return "HEAT LOCK"
	return t.priority.to_upper()

static func _priority_axis(priority: String) -> Vector2:
	match priority:
		"last": return Vector2.LEFT
		"strongest": return Vector2.UP
		"weakest": return Vector2.DOWN
	return Vector2.RIGHT

static func _visible_anchor(p:Vector2) -> bool:
	return Map.magnification<=1.001 or Rect2(0,48,1280,602).has_point(p)

func _priority(t: Dictionary, selected: bool, hovered: bool) -> void:
	if not _visible_anchor(_point(t)):return
	if t.type == "axle":
		if selected or hovered: Exchange.count(self,t)
		return
	if not selected and not hovered:return
	var base:=_point(t).round()
	var caption:=Survey.stamp(_aim_reason(t,_focus if selected else EMPTY))
	const TYPE_SIZE:=12
	var width:=ceili(FONT.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,TYPE_SIZE).x)+6
	var span:=Map.pixels().x*Map.tower_scale()
	var cap:float=span*((1.07 if t.type=="winch" else 1.28)+.17*t.level)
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
	_paint[0]=Color(color,color.a*.62)
	_quad[0]=at+Vector2(-.81,-.26)*r
	_quad[1]=at+Vector2(.32,-1.02)*r
	_quad[2]=at+Vector2(1.22,.27)*r
	_quad[3]=at+Vector2(-.27,.84)*r
	draw_primitive(_quad,_paint,_uv)
	draw_circle(at+Vector2(-.42,.1)*r,r*.61,Color(color,color.a*.49))

var _road_dust := SAND
var _road_chip := EARTH
const _MARGIN := Rect2(-128,-128,1536,976)

func _surface(palette: Dictionary) -> void:
	_road_dust = palette.get("foam",palette.get("chalk",palette.get("halite",SAND)))
	_road_chip = palette.get("slate",palette.get("iron",EARTH))

func _dust(e: Dictionary, time: float) -> void:
	if e.type == "kite" or absf(e.x) > -Game.VISIBLE_FROM: return
	var p := Map.actor(e)
	if not _MARGIN.has_point(p): return
	_brakes(e,time)
	var swimming: bool = e.get("afloat",false)
	var dirt: bool = e.burrowed
	if tier == 0 and not dirt and not e.jammed and not swimming: return
	var travel := Vector2.from_angle(e.angle)
	var across := travel.orthogonal()*PERSPECTIVE
	travel *= PERSPECTIVE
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
			draw_rect(Rect2(loc.round()-Vector2(1,5),Vector2(4,3)),Color(_road_dust,1-t))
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
	var center := Map.screen(Vector2(e.x,e.z) - tail*(.248 if e.type=="bike" else e.length*.43))-Map.lift(e.get("height",0.))
	center.y -= (9 if e.type != "boss" else 14)*Map.model_scale()
	if e.type == "bike":
		return [center.round()]
	var wing := tail.orthogonal() * PERSPECTIVE * (11 if e.type == "boss" else 8)*Map.model_scale()
	return [(center+wing).round(), (center-wing).round()]

func _brakes(e: Dictionary, time: float) -> void:
	if e.jammed:
		var across:=Vector2.from_angle(e.angle).orthogonal()*PERSPECTIVE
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
		var loc := p + dir*PERSPECTIVE*(18+t*(36 if rush else 11))-Vector2(0,t*15)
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
		var face := dir*PERSPECTIVE*7
		var half := dir.orthogonal()*PERSPECTIVE*15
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
			var tarmac := p + PERSPECTIVE*(side-aim*(28+t*45))
			_puff(tarmac - Vector2(0,t*9), 4+t*6, Color(_road_dust,.62*(1.-t)))
			_streak(tarmac,tarmac-aim*PERSPECTIVE*14,1.8,Color(EMBER,1.-t))

func _boss_badge(e: Dictionary, bar: Rect2) -> void:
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

func _breakup(p: Vector2, t: float, armor: bool) -> void:
	var center := p-Vector2(0,26 if armor else 10)
	if t < .47:
		_glint(center,23*(1-t),GOLD,1-2*t)
	_sparks(center,Vector2.UP,t,GOLD,7,42)
	for i in _count(3 if armor else 8):
		var dir := Vector2.from_angle(i*2.41+p.x)
		var at := center+PERSPECTIVE*dir*(34+7*(i%3))*t
		at.y += (25 if armor else 10)*t*t - 4*t*(1-t)*(28+7*(i%4))
		var edge := dir.rotated(10*t)*(5 if armor else 7)
		draw_line(at-edge,at+edge,Color(INK,1-t*t),7,true)
		draw_line(at-edge*.9,at+edge*.9,Color(GOLD if armor else EARTH,1-t*t),4,true)
		draw_line(at-edge*.8,at,Color(LIGHT,1-t*t),2,true)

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
			var ember := (loc + Vector2(6,-3)).round()
			draw_rect(Rect2(ember,Vector2(2,3)), Color(GOLD,1-t))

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
	var engine:Vector2 = Map.actor(e) + Vector2.from_angle(e.angle)*PERSPECTIVE*e.length*7*Map.model_scale()
	engine.y -= (11 if e.type!="boss" else 17)*Map.model_scale()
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
			if Rect2(3,57,1274,556).encloses(slot) and _free(slot): return slot
	return Rect2()

func _health(e: Dictionary, high_contrast: bool, urgent: bool) -> void:
	var p := _point(e)
	if not _visible_anchor(p):return
	var boss: bool = e.type == "boss"
	var load := _pressure(p) if not urgent else 0.
	var compact := load > .35
	var heat := _heat(e)
	var slowed := _slow_visible(e,app.game._wet(e))
	if compact and heat < .6 and e.hp == e.max_hp and not slowed and not e.marked:
		return
	var length := 52 if boss else (18 if compact else 25)
	var height := (5 if boss else (2 if compact else 3))+(2 if high_contrast else 0)
	var gauge_visible := heat > 0 and (not compact or heat >= .6)
	var lift: float = 61 if e.type == "kite" else (13 if e.burrowed else e.length*11.+8.)
	if boss: lift = BossSignals.clearance(e,e.length*15+9)
	if e.get("chute",0.0)>0: lift=49.0
	lift*=Map.model_scale()
	if e.type!="kite" and not e.burrowed: lift*=Map.vehicle_height()
	var bar := Rect2((p-Vector2(length*.5,lift)).round(), Vector2(length,height))
	var left := 11 if e.marked else 2
	var above := 9 if boss else 2
	var below := 6 if gauge_visible else 2
	var seat := bar.grow_individual(left,above,2,below)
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
		_hex[i] = (at+Vector2.from_angle(i*TAU/6)*radius).round()
	draw_colored_polygon(_hex, paint)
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

func _cable(w: Dictionary, picker: Dictionary, time: float) -> void:
	var cab := Map.actor(picker) - Vector2(0,13)*Map.model_scale()
	var hitch := Map.actor(w) - Vector2(0,11)*Map.model_scale()
	var f := _hook_progress(w,picker)
	var path := _cable_path(cab,hitch,f)
	if cab.distance_squared_to(path[-1]) < 2:
		return
	draw_polyline(path,INK,3.5,true)
	draw_polyline(path,EMBER if w.hooked else GOLD,1.5,true)
	for i in range(1,12,3):
		draw_line(path[i],path[i+1],LIGHT,2,true)
	draw_circle(cab,5,INK)
	draw_circle(cab,3,EMBER)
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

func _wreck(w: Dictionary, driver: Dictionary, time: float, contrast: bool) -> void:
	var p := Map.actor(w).round()
	var repair := Exchange.rebuilding(driver)
	var hover: bool = not repair and to_local(app.cursor).distance_squared_to(p) < 22*22
	var tint := (Color.WHITE if contrast else EMBER) if w.hooked else GOLD
	if w.get("reeling",-1)>=0:
		var t:Dictionary=app.game.tower_at(w.reeling)
		if t:
			var drum:=Map.screen(Vector2(t.x,t.z))-Vector2(0,20)*Map.model_scale()*Map.tower_scale()
			var f:float=clampf(w.wound/app.game.reel_seconds(),0,1)
			draw_line(drum,p,INK,4,true)
			draw_dashed_line(drum,p,GOLD,2,6)
			draw_circle(p.lerp(drum,f),4,LIGHT)
			draw_arc(p,23,-PI/2,TAU*f-PI/2,32,GOLD,3,true)
	# A brass notch and number below the chassis leave its hitch clear.
	var c:=p+Vector2(0,10)
	if repair:Exchange.padlock(self,c-Vector2(10,1))
	else:_nut(c-Vector2(10,0),4.6,tint)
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
		var hitch := p-Vector2(0,11)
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
	draw_set_transform(p,0,PERSPECTIVE)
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
		var a := Map.screen(Vector2(origin.x,origin.y))+PERSPECTIVE*dir.orthogonal()*axis.z*Map.model_scale()*(26-5*swell)
		var b := a + dir*PERSPECTIVE*(6+13*swell)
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
	draw_set_transform(p,0,PERSPECTIVE)
	for i in 9:
		var angle:=i*.698+.18*sin(i*5.8)
		draw_arc(Vector2.ZERO,r*(.94+.057*sin(i*3.7)),angle,angle+.31+.16*cos(i*23.),6,Color(FOAM,alpha*.66),2.2,true)
	draw_set_transform(Vector2.ZERO)
	var drops := _count(34)
	for i in drops:
		var dir := Vector2.from_angle(i*TAU/drops)
		var a := p + PERSPECTIVE*dir*r*(.84+.145*sin(i*12.27))
		a.y -= (8+i%6*8)*4*t*(1-t)
		_puff(a,4,Color(WATER,alpha))
		draw_rect(Rect2((a-Vector2(2,4)).round(),Vector2(4,5)),Color(SALT if i%2 else FOAM,alpha))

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
	_paint[0] = color
	draw_primitive(_quad,_paint,_uv)

func _glint(at: Vector2, radius: float, tint: Color, alpha: float) -> void:
	var p := at.round()
	_streak(p-Vector2(radius,0),p+Vector2(radius,0),radius*.28,Color(tint,alpha))
	_streak(p-Vector2(0,radius),p+Vector2(0,radius),radius*.24,Color(tint,alpha))
	draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)), Color(LIGHT,alpha))

func _sparks(p: Vector2, direction: Vector2, t: float, tint: Color, count: int, reach: float) -> void:
	var phase := p.x*.12+p.y*.45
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
	var shadow := base+((9.+31.*flight)*side-9.*flight*heading)*PERSPECTIVE
	var at := shadow-Vector2(0,_metal_height(t,height,10.))
	var axis := Vector2.from_angle(base.y+flight*15.)*3.2
	var fade := minf(1.,(1.-t)*6.)
	draw_line(shadow-Vector2(3,0),shadow+Vector2(3,0),Color(INK,.48*fade),2.,true)
	draw_line(at-axis,at+axis,Color(INK,fade),4.,true)
	draw_line(at-axis,at+axis,Color(BRASS,fade),2.,true)
	draw_line(at-axis,at,Color(LIGHT,fade),1.,true)

# A glint off the reflector and a tight spot on the sheet metal. Only
# suspended dust catches the shaft between them. Keep cabs visible through it.
func _reflection(p: Vector2, q: Vector2, t: float, visible: float, width: float, split: bool) -> void:
	var open := (1.-smoothstep(0.,.65,t))*visible
	if open>0.:
		var side := p.direction_to(q).orthogonal()*(3. if split else 6.)*width
		_quad[0] = p-side
		_quad[1] = p+side
		_quad[2] = q+side*.18
		_quad[3] = q-side*.18
		_paint[0] = Color(LIGHT,.28*open)
		draw_primitive(_quad,_paint,_uv)
		if not split: _glint(p,10*open,LIGHT,open)
	if t<.56:
		draw_circle(q,5.-4.*t,Color(COPPER,visible))
		_glint(q,8*visible,GOLD,visible)
	elif _count(1):
		_puff(q+Vector2(5,-14)*t,2.+4.*t,Color(ASH,.87*visible))
	_sparks(q,Vector2.UP,t,GOLD,1 if split else ceili(3*width),17*width)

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

func _shot(fx: Dictionary, p: Vector2, t: float) -> void:
	var q := Map.screen(Vector2(fx.tx,fx.tz))-Map.lift(fx.get("target_height",0.))
	# Match the model's horizontal bearing. Deck height changes the endpoint,
	# never the heading of a tower tracking the upper or lower carriageway.
	var heading := Vector2(fx.tx-fx.x,fx.tz-fx.z).normalized()
	var base := p
	var height := 0.
	var jumping: bool = fx.get("jump",false)
	if jumping:
		p.y -= (47 if fx.get("origin_flying",false) else 8.*Map.vehicle_height())*Map.model_scale()
	else:
		var offset := _muzzle(fx.type,fx.level)*Map.model_scale()
		height = offset.y
		p += heading*PERSPECTIVE*offset.x - Vector2(0,height)
	q.y -= (47 if fx.flying else 8.*Map.vehicle_height())*Map.model_scale()
	var load := _crossfire(fx,q)
	var width := 1.-.55*load
	var extra: String = fx.get("extra","")
	if extra=="repeat":
		if t < .25: return
		t = (t-.25)/.75
	if fx.type=="repeater" and not jumping:
		_brass(base,heading,height,t)
	if fx.type != "mortar":
		t *= 1.+load*(.85 if jumping else .44)
		if t >= 1.: return
	var a := (1-t*t)*(1.-.30*load)
	# A secondary effect should be visibly different from another direct hit.
	match extra:
		"fork":
			_reflection(p,q,t,a,width,true)
			return
		"downwash":
			var d := p.direction_to(q)
			for i in 3:
				var head := p.lerp(q,clampf(t*2.2-i*.13,0.,1.))
				_streak(head-d*8,head+d*3,2.,Color(BRASS if i%2 else LIGHT,a))
			if t>.4: _sparks(q,Vector2.DOWN,(t-.4)/.6,GOLD,4,14)
			return
		"ice":
			# A cold line vents at the wheels of each affected cab.
			draw_line(q-Vector2(6,0),q+Vector2(6,0),Color(ICE,a),2,true)
			for i in _count(3):
				var at := q+Vector2(i*5-5+5.*t,-t*(8.+5.*i))
				_puff(at,3.+4.*t,Color(STEAM,a*.7))
			return
		"tray":
			_nut(q-Vector2(0,10+17*t),6,Color(GOLD,a))
			return
	match fx.type:
		"arc":
			var side := p.direction_to(q).orthogonal()
			var steps := clampi(roundi(p.distance_to(q)/13),4,7+tier*2)
			_arc.resize(steps+1)
			_arc[0] = p.round()
			for i in range(1,steps):
				var bend := sin(36.7*i+floorf(t*5)+q.y*.1)*6*width
				_arc[i] = (p.lerp(q,float(i)/steps)+side*bend).round()
			_arc[steps] = q.round()
			# A bare contact strikes twice before the orange sparks fall.
			var arc := a*(.635+.365*cos(4.*PI*t))
			draw_polyline(_arc,Color(SKY,.48*arc),maxf(1.6,2.1*width),true)
			draw_polyline(_arc,Color(STEAM,arc),1,true)
			_glint(q,8*arc,LIGHT,arc)
			_sparks(q,Vector2.UP,t,BRASS,ceili(4*width),20*width)
		"flare": _reflection(p,q,t,a,width,false)
		"winch": _line_pull(p,q,t,a,width)
		"mortar": _shock(p,q,t,fx.get("radius",2.4),load)
		"repeater": _tracer(p,q,t,a,width)

func _shock(p: Vector2, q: Vector2, t: float, radius: float, load: float) -> void:
	# Leave a broken smoke trail drifting away from the shot. The impact
	# is immediate and the ground ring still measures the actual radius.
	if t < .58:
		var fade := 1.-t/.58
		var vapour := _count(6)
		for i in vapour:
			var s := (i+.5)/vapour
			var at := p.lerp(q,s)-Vector2(-5.*t,4.*s*(1.-s)*48.+8.*t)
			_puff(at,2.+5.*t,Color(STEAM if i%2 else ASH,.68*fade))
	var origin := q + Vector2(0,8.*Map.vehicle_height())*Map.model_scale()
	var spread := radius*Map.pixels().x * (1-(1-t)*(1-t))
	var alpha := (1-t)*(1.-.55*load)
	# A broken pressure front. Let the farthest chips carry the radius.
	for i in 7:
		var angle:=i*.894+sin(19.*i)*.212
		var a:=Vector2.from_angle(angle)
		var b:=Vector2.from_angle(angle+.28+.12*cos(5.*i))
		_streak(origin+a*PERSPECTIVE*spread,origin+b*PERSPECTIVE*spread*(.92+.08*sin(i)),1.85,Color(_road_dust,.63*alpha))
	var pieces := _count(11-roundi(6*load))
	for i in pieces:
		var dir := Vector2.from_angle(i*TAU/pieces)
		var loc := origin + dir*PERSPECTIVE*spread*(.8+.1*sin(i*8.2))
		_puff(loc,3+6*t,Color(_road_chip if i%2 else _road_dust,.79*alpha))
		if i%2 and (load<.5 or i%4==1):
			_metal(origin,dir*(55+i*3),t,i,1.,15+i%4*4)
	if t < .68:
		var f := t/.68
		if f < .33:
			_glint(p,17*(1-3*f),GOLD,1.-3*f)
		for i in _count(4):
			var dir := Vector2.from_angle(i*TAU/4.)
			var smoke := p+dir*PERSPECTIVE*(3+12*f)-Vector2(0,f*14)
			_puff(smoke,3+4*f,Color(STEAM if i%2 else ASH,.76*(1-f)))
	if t < .62:
		_puff(q,(1-t)*17,Color(EMBER if t<.21 else ASH,alpha))
		if t<.21:_glint(q,27*alpha,LIGHT,alpha)
	_sparks(q,Vector2.UP,t,GOLD,7,40)

func _blast(p: Vector2, t: float, airborne: bool) -> void:
	var load := _pressure(p)
	var smoke := (1.-.60*load)*(1.-t)
	var spread := 1-(1-t)*(1-t)*(1-t)
	var age := minf(1,t*2.2)
	var clouds := _count(5)
	for i in clouds:
		var normal := Vector2.from_angle(i*TAU/clouds)
		var loc := p + normal*spread*19 - Vector2(0,t*26)
		var size := 5 + 6*sin(t*PI)
		_puff(loc,size,Color(INK,.85*smoke))
		_puff(loc-Vector2(2,4),size*.74,Color(ASH,smoke))
		if age < 1:
			_puff(loc,size+2,Color(EMBER,1-age))
			_puff(loc-Vector2(1,3),size*.74,Color(GOLD,1-age))
	if age < 1:
		_glint(p,24*(1-age),LIGHT,1-age)
		_sparks(p,Vector2.UP,age,EMBER,9,34)
	# Airborne fragments need to fall all the way to the road.
	var height := (47. if airborne else 8.)*Map.model_scale()
	var pieces := _count(7-roundi(4.*load))
	for i in pieces:
		var dir := Vector2.from_angle(i*TAU/pieces + p.x*.671)
		var velocity := dir*(50+16*cos(i*4.27))
		_metal(p+Vector2(0,height),velocity,t,i,height,23+i%4*7)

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
	var shadow := ground+velocity*travel*PERSPECTIVE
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
	_paint[0] = Color(METAL[i%4],alpha)
	var opacity := alpha*clampf(.65-h*.009,.13,.65)
	draw_line(shadow-Vector2(5,0),shadow+Vector2(5,0),Color(INK,opacity),3,true)
	draw_primitive(_quad,_paint,_uv)
	draw_line(_quad[0],_quad[1],Color(LIGHT,alpha),1,true)
	draw_line(_quad[2],_quad[3],Color(INK,alpha),2,true)

func _construction(p: Vector2, kind: String, t: float) -> void:
	var reverse := kind == "sell"
	var paint := GOLD if reverse else LIGHT
	var height := 1-t if reverse else t
	var alpha := 1-t*t
	for i in 8:
		var dir := Vector2.from_angle(i*2.40+.26*sin(p.x+i)) * PERSPECTIVE
		var o := p + dir*(20+16*t)
		_puff(o, 3+4*t, Color(SAND,.69*alpha))
		var loc := (p + dir*24 - Vector2(0,height*(45+i%3*7))).round()
		draw_rect(Rect2(loc, Vector2(2,7)), Color(paint,alpha))
		if kind == "upgrade" and i%2:
			_glint(loc,7,paint,alpha)

func _pickup(p: Vector2, t: float) -> void:
	_sparks(p,Vector2.UP,t,BRASS,4,14)

# Reserve space for older messages, health bars and the clickable wreck.
# Labels keep separate lanes when crossing and collection happen on one tick.
func _label_slot(pos: Vector2, width: int) -> Vector2:
	var start := (pos-Vector2(width*.5,11)).round()
	start.x = clampf(start.x,3,1277-width)
	start.y = clampf(start.y,66,581)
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
			if box.position.y < 66:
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
				p.y -= 45*Map.model_scale()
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
			p.x -= 14
			width = 48
		"theft","crush","drop":
			# Collecting while a hook is in flight cuts it and pays out
			# immediately. The payment alone is the important feedback.
			if fx.kind == "drop" and not app.game.wrecks.any(func(w): return w.x == fx.x and w.z == fx.z):
				return
			label = LOST[fx.kind]
			width = 74
			tint = LIGHT if fx.kind=="drop" else EMBER
		"spill":
			label = "-%d WATER"%fx.value if fx.value else "FREE"
			width = 80
			tint = FOAM
		"leak":
			label = "-%d" % fx.value
			tint = Color("ff8363")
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
