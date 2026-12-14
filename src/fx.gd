extends Node2D
## All particles are a function of simulation age. Pausing and changing speed
## affect debris, smoke and damage cues together, without per-particle nodes.
const Map = preload("res://src/map.gd")
const Game = preload("res://src/game.gd")
const FONT = preload("res://art/fonts/barlow-condensed.ttf")
const INK := Color("211824")
const ASH := Color("50404a")
const SAND := Color("efaf68")
const EARTH := Color("a85b3a")
const EMBER := Color("ff5c25")
const GOLD := Color("ffca4f")
const LIGHT := Color("fff6c1")
const ICE := Color("70fff2")
const SKY := Color("139ec7")
const PERSPECTIVE := Vector2(1,.75)
const MUZZLE := {
	"repeater": Vector2(34,28), "arc": Vector2(0,41), "mortar": Vector2(12,44),
	"flare": Vector2(11,44), "winch": Vector2(29,33)
}

@onready var app = get_parent()
var occupied: Array[Rect2] = []

const BRAKE := Color("ff3429")
const SALT := Color("e7ffd5")
const FOAM := Color("85f2ed")
const WATER := Color("31749b")

func _draw() -> void:
	var game = app.game
	var time: float = app.clock
	occupied.clear()
	if not game.spill.is_empty():
		_wash(game.spill, time)
	for tower in game.towers:
		_platform(tower)
	var pickers := {}
	for e in game.enemies:
		_dust(e, time)
		if e.type == "scrapper" and (e.hook != -1 or e.tow != -1):
			pickers[e.id] = e
		if e.type == "boss" and (e.warning > 0 or e.rush > 0):
			_outrun(e, time)
	for w in game.wrecks:
		_smoke(w, time)
		if pickers.has(w.owner):
			_cable(w, pickers[w.owner], time)
	for fx in app.effects:
		var p := Map.screen(Vector2(fx.x,fx.z))
		var t := clampf(fx.age / fx.duration, 0, 1)
		match fx.kind:
			"shot": _shot(fx, p, t)
			"kill": _blast(p - Vector2(0,47 if fx.get("flying",false) else 8), t, fx.get("flying",false))
			"build", "upgrade", "sell": _construction(p, fx.kind, t)
			"salvage": _pickup(p, t)
			"spill": _splash(p,t)
			"drop": _snap(p,t)
			"crush","plate": _breakup(p, t, fx.kind == "plate")
			"shunt","rush","jam": _skid(p,t,fx.kind == "rush")
	# Reserve the centre of every wreck before placing off-centre text.
	for w in game.wrecks:
		var p := Map.screen(Vector2(w.x,w.z)).round()
		occupied.append(Rect2(p-Vector2(21,13),Vector2(42,30)))
	for w in game.wrecks:
		_wreck(w, pickers.get(w.owner,{}), time)
	for e in game.enemies:
		if e.hp < e.max_hp or e.type == "boss":
			_health(e)
	for fx in app.effects:
		if fx.kind != "shot":
			_reward(fx)

func _platform(tower: Dictionary) -> void:
	var p := Map.screen(Vector2(tower.x,tower.z)).round()
	if tower.level > 1:
		var paint := EMBER if tower.branch == 0 else ICE
		for i in tower.level:
			var pin := p + Vector2(i*7 - floori(3.5*tower.level),14)
			draw_rect(Rect2(pin-Vector2.ONE, Vector2(8,7)), INK)
			draw_rect(Rect2(pin, Vector2(6,5)), paint)
			draw_rect(Rect2(pin, Vector2(6,1)), LIGHT)

# Stepped, flat-shaded pixel clusters. Keep their corners sharp at native size.
func _puff(at: Vector2, size: float, color: Color) -> void:
	var p := at.round()
	var r := maxf(2, roundf(size))
	var k := maxf(1, roundf(r*.5))
	draw_colored_polygon([
		p + Vector2(-k,-r),p + Vector2(k,-r),p + Vector2(k,-k),
		p + Vector2(r,-k),p + Vector2(r,k),p + Vector2(k,k),
		p + Vector2(k,r),p + Vector2(-k,r),p + Vector2(-k,k),
		p + Vector2(-r,k),p + Vector2(-r,-k),p + Vector2(-k,-k)
	],color)

func _dust(e: Dictionary, time: float) -> void:
	if e.type == "kite":
		return
	var p := Map.screen(Vector2(e.x,e.z))
	var travel := Vector2.from_angle(e.angle) * PERSPECTIVE
	var dirt: bool = e.burrowed
	var n := 6 if dirt else (5 if e.jammed else 3)
	for i in n:
		var t := fmod(time * (3 if dirt else 2) + i / float(n) + e.id*.37, 1.0)
		var side := travel.orthogonal() * sin(i*4.6 + e.id)
		var loc: Vector2 = p - travel * (e.length * (3 if dirt else 14) + 18*t) + side*(8+6*t)
		if dirt:
			loc.y -= 9*sin(t*PI)
			_puff(loc, 3+4*t, Color(EARTH, .86*(1-t)))
			draw_rect(Rect2(loc.round()-Vector2(1,5),Vector2(4,3)), Color(SAND,1-t))
		else:
			_puff(loc-Vector2(0,8*t), 3+t*4, Color(SAND,.48*(1-t)))
	_brakes(e,time)

# Light positions follow the bumper even when a vehicle cuts onto the shoulder.
static func _lights(e: Dictionary) -> PackedVector2Array:
	if not e.jammed or e.type == "kite" or e.burrowed:
		return []
	var tail := Vector2.from_angle(e.angle)
	var center := Map.screen(Vector2(e.x,e.z) - tail*e.length*.44)
	center.y -= 9 if e.type != "boss" else 14
	if e.type == "bike":
		return [center.round()]
	var wing := tail.orthogonal() * PERSPECTIVE * (11 if e.type == "boss" else 8)
	return [(center+wing).round(), (center-wing).round()]

func _brakes(e: Dictionary, time: float) -> void:
	for lamp in _lights(e):
		draw_circle(lamp,8,Color(BRAKE,.21))
		draw_rect(Rect2(lamp-Vector2(4,3),Vector2(8,6)),INK)
		draw_rect(Rect2(lamp-Vector2(3,2),Vector2(6,4)),BRAKE)
		draw_rect(Rect2(lamp-Vector2(2,1),Vector2(4,2)),Color(LIGHT,.7+.26*sin(time*12)))
	if e.exposed>0 and e.type=="crawler":
		# Core drill reveals the burrower's exact position through the soil.
		var p := Map.screen(Vector2(e.x,e.z))
		draw_set_transform(p,0,PERSPECTIVE)
		for i in 4:
			draw_arc(Vector2.ZERO,21,i*PI*.5+.14,i*PI*.5+.97,9,Color(GOLD,minf(1,e.exposed*3)),3)
		draw_set_transform(Vector2.ZERO)

func _skid(p: Vector2, t: float, rush: bool) -> void:
	for i in (10 if rush else 4):
		var dir := Vector2.from_angle(i*2.4)
		var loc := p + dir*PERSPECTIVE*(18+t*(36 if rush else 11))-Vector2(0,t*15)
		_puff(loc, 4+t*7, Color(SAND if i%2 else EARTH,(1-t)*.64))

# Follow metres of spline, not a tangent through the centre of a hairpin.
static func _route_marks(segment: int, progress: float) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var travel := 0.0
	var mark := 1.45 + progress*.9
	for i in range(segment,Map.road.size()-1):
		var a:Vector2 = Map.road[i]
		var b:Vector2 = Map.road[i+1]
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
	var marks := _route_marks(e.segment,fmod(time*(2 if preparing else 5),1.))
	var paint := GOLD if preparing else BRAKE
	for i in range(0,marks.size(),2):
		var p := marks[i]
		var dir := marks[i+1]
		var face := dir*PERSPECTIVE*7
		var half := dir.orthogonal()*PERSPECTIVE*15
		var stripe := PackedVector2Array([p-face-half,p+face,p-face+half])
		draw_polyline(stripe,Color(INK,.78),7)
		draw_polyline(stripe,paint,4)
		draw_polyline(stripe,LIGHT,1)
	if not preparing:
		var p := Map.screen(Vector2(e.x,e.z))
		var aim := Vector2.from_angle(e.angle)
		for i in 8:
			var t := fmod(time*3.2+i/8.,1.)
			var side := aim.orthogonal() * (16 if i%2 else -16)
			var tarmac := p + PERSPECTIVE*(side-aim*(28+t*45))
			_puff(tarmac - Vector2(0,t*9), 4+t*6, Color(SAND,.78*(1.-t)))
			_streak(tarmac,tarmac-aim*PERSPECTIVE*14,1.8,Color(EMBER,1.-t))

func _boss_badge(e: Dictionary, bar: Rect2) -> void:
	for i in e.armor:
		var p := bar.position + Vector2(13*i,-7)
		draw_rect(Rect2(p-Vector2.ONE,Vector2(14,7)), INK)
		draw_rect(Rect2(p,Vector2(12,5)), GOLD)
		draw_rect(Rect2(p,Vector2(12,2)), LIGHT)
	var caption := "TOLL COLLECTOR"
	var accent := GOLD
	if e.warning > 0:
		caption = "RAM IN  %.1f" % (ceilf(10*e.warning)/10.)
		accent = LIGHT.lerp(GOLD,.5+.5*sin(app.clock*18))
	elif e.rush > 0:
		caption = "RAMMING"
		accent = LIGHT
	var pos := _label_slot(bar.get_center()-Vector2(0,21),106)
	var hot:bool = e.warning > 0 or e.rush > 0
	draw_rect(Rect2(pos-Vector2(0,17),Vector2(106,21)), Color("912834") if hot else INK)
	draw_rect(Rect2(pos-Vector2(0,17),Vector2(3,21)),accent)
	draw_string(FONT,pos-Vector2(0,1),caption,HORIZONTAL_ALIGNMENT_CENTER,106,15,accent)

func _breakup(p: Vector2, t: float, armor: bool) -> void:
	var center := p-Vector2(0,26 if armor else 10)
	if t < .47:
		_glint(center,23*(1-t),GOLD,1-2*t)
	_sparks(center,Vector2.UP,t,GOLD,7,42)
	for i in (3 if armor else 8):
		var dir := Vector2.from_angle(i*2.41+p.x)
		var at := center+PERSPECTIVE*dir*(34+7*(i%3))*t
		at.y += (25 if armor else 10)*t*t - 4*t*(1-t)*(28+7*(i%4))
		var edge := dir.rotated(10*t)*(5 if armor else 7)
		draw_line(at-edge,at+edge,Color(INK,1-t*t),7)
		draw_line(at-edge*.9,at+edge*.9,Color(GOLD if armor else EARTH,1-t*t),4)
		draw_line(at-edge*.8,at,Color(LIGHT,1-t*t),2)

func _smoke(w: Dictionary, time: float) -> void:
	var p := Map.screen(Vector2(w.x,w.z))
	for i in 6:
		var t := fmod(time*.72 + i/6.0 + w.id*.246, 1.0)
		var loc := p + Vector2(9+18*t+sin(11*t)*5, -6-60*t)
		_puff(loc, 6+7*t, Color(INK, .88*(1-t)))
		_puff(loc-Vector2(3,4), 4+6*t, Color(ASH, .82*(1-t)))
		if i%2 == 0:
			var ember := (loc + Vector2(6,-3)).round()
			draw_rect(Rect2(ember,Vector2(2,3)), Color(GOLD,1-t))

func _health(e: Dictionary) -> void:
	var p := Map.screen(Vector2(e.x,e.z))
	var boss: bool = e.type == "boss"
	var length := 52 if boss else 25
	var height := 5 if boss else 3
	var lift: float = 67 if e.type == "kite" else (16 if e.burrowed else e.length*15+9)
	var bar := Rect2((p-Vector2(length*.5,lift)).round(), Vector2(length,height))
	var reserve := 9 if boss else 1
	for i in range(occupied.size()+1):
		var moved := false
		for badge in occupied:
			if bar.grow(reserve).intersects(badge):
				bar.position.y = badge.position.y-height-reserve-1
				moved = true
				break
		if not moved:
			break
	if boss:
		occupied.append(Rect2(bar.position-Vector2(2,8),bar.size+Vector2(4,10)))
		_boss_badge(e,bar)
	else:
		occupied.append(bar.grow(2))
	draw_rect(bar.grow(1), INK)
	draw_rect(bar, Color("533345"))
	var amount := maxi(1,roundi(length*float(e.hp)/e.max_hp))
	var fill := ICE if e.slow>0 else Color("ff5841")
	draw_rect(Rect2(bar.position,Vector2(amount,height)), fill)
	if boss:
		draw_rect(Rect2(bar.position,Vector2(amount,1)), Color(LIGHT,.75))
		for i in range(1,4):
			draw_rect(Rect2(bar.position+Vector2(i*13,0),Vector2(1,height)),INK)
	if e.marked:
		_nut(bar.position+Vector2(-6,1),4,GOLD)

func _nut(at: Vector2, radius: float, paint: Color) -> void:
	var points := PackedVector2Array()
	for i in 6:
		points.append((at+Vector2.from_angle(i*TAU/6)*radius).round())
	draw_colored_polygon(points, paint)
	draw_rect(Rect2(at-Vector2.ONE*floorf(radius*.4), Vector2.ONE*floorf(radius*.4)*2), Color(INK,paint.a))

# During hookup the driver can still take the scrap. A taut chain means
# the Picker owns it and the player must cut the line or destroy the cab.
static func _hook_progress(w: Dictionary, picker: Dictionary) -> float:
	if picker.is_empty():
		return 0.0
	return 1.0 if w.hooked else clampf(picker.hook_time / Game.HOOK_SECONDS,0,1)

static func _cable_path(a: Vector2, b: Vector2, progress: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var extension := smoothstep(0.,.36,progress)
	var slack := lerpf(12.,1.,smoothstep(.36,1.,progress))
	for i in 13:
		var f := i/12.
		points.append(a.lerp(b,extension*f)+Vector2(0,4*slack*f*(1-f)*extension))
	return points

func _cable(w: Dictionary, picker: Dictionary, time: float) -> void:
	var cab := Map.screen(Vector2(picker.x,picker.z)) - Vector2(0,13)
	var hitch := Map.screen(Vector2(w.x,w.z)) - Vector2(0,11)
	var f := _hook_progress(w,picker)
	var path := _cable_path(cab,hitch,f)
	if cab.distance_squared_to(path[-1]) < 2:
		return
	draw_polyline(path,INK,6)
	draw_polyline(path,EMBER if w.hooked else GOLD,3)
	for i in range(1,12,3):
		draw_line(path[i],path[i+1],LIGHT,2)
	draw_circle(cab,5,INK)
	draw_circle(cab,3,EMBER)
	var tip := path[-1]
	draw_arc(tip,5,0,PI*1.53,10,INK,6)
	draw_arc(tip,5,0,PI*1.53,10,LIGHT,3)
	if f < 1:
		var pulse := fmod(time*2.8,1.)
		draw_circle(tip,6+9*pulse,Color(GOLD,1-pulse),false,2)

func _snap(p: Vector2, t: float) -> void:
	for side in [-1,1]:
		var tip := p+Vector2(side*24*t,-12-16*sin(t*PI))
		var end := p+Vector2(side*35,-10+8*t)
		draw_line(tip,end,Color(INK,1-t),5)
		draw_line(tip,end,Color(GOLD,1-t),2)
		_sparks(tip,Vector2(side,-1),t,GOLD,4,18)

func _wreck(w: Dictionary, picker: Dictionary, time: float) -> void:
	var p := Map.screen(Vector2(w.x,w.z)).round()
	var hover: bool = app.cursor.distance_squared_to(p) < 22*22
	var tint := EMBER if w.hooked else GOLD
	# Small plate below the exposed wreck. Leave room to see its hitch.
	var c := p + Vector2(0,5)
	draw_rect(Rect2(c-Vector2(20,11),Vector2(40,23)),INK)
	draw_rect(Rect2(c-Vector2(19,10),Vector2(38,2)),LIGHT if hover else tint)
	_nut(c+Vector2(-10,1),6,tint)
	draw_string(FONT,c+Vector2(-3,7),str(w.value),HORIZONTAL_ALIGNMENT_CENTER,19,17,LIGHT)
	if hover:
		draw_arc(p,22,0,TAU,32,LIGHT,1)
	if picker.is_empty():
		return
	var f := _hook_progress(w,picker)
	var pos := _label_slot(p-Vector2(0,48),80)
	var x := pos.x
	var y := pos.y-17
	var blink := GOLD.lerp(LIGHT,.5+.5*sin(time*19))
	draw_rect(Rect2(x,y,80,22),INK)
	if w.hooked:
		draw_rect(Rect2(x+1,y+1,78,20),Color("943239"))
		draw_string(FONT,pos,"TOWING",HORIZONTAL_ALIGNMENT_CENTER,80,16,LIGHT)
	else:
		draw_rect(Rect2(x+1,y+1,78,16),Color("622f5f"))
		draw_string(FONT,pos-Vector2(0,2),"HOOKING",HORIZONTAL_ALIGNMENT_CENTER,80,15,LIGHT)
		draw_rect(Rect2(x+2,y+18,76,3),ASH)
		draw_rect(Rect2(x+2,y+18,roundf(76*f),3),blink)

# A thin edge at the exact reach of the water, with streaks and white
# caps confined to the road. A heavy full-screen tint would hide traffic.
static func _wash_radius() -> float:
	return Game.SPILL_RADIUS*Map.SCALE.x

func _wash(spill: Dictionary, time: float) -> void:
	var center := Vector2(spill.x,spill.z)
	var p := Map.screen(center)
	var radius := _wash_radius()
	var remaining := clampf(spill.time/Game.SPILL_SECONDS,0,1)
	var alpha := minf(1.,remaining*10.)
	draw_set_transform(p,0,PERSPECTIVE)
	draw_circle(Vector2.ZERO,radius,Color(WATER,.17*alpha))
	draw_arc(Vector2.ZERO,radius,0,TAU,64,Color(WATER,.66*alpha),2)
	draw_arc(Vector2.ZERO,radius,-PI/2,TAU*remaining-PI/2,64,Color(FOAM,alpha),2)
	draw_set_transform(Vector2.ZERO)
	for i in range(0,Map.road.size()-1,2):
		var point:Vector2 = Map.road[i]
		if center.distance_squared_to(point) >= Game.SPILL_RADIUS*Game.SPILL_RADIUS:
			continue
		var dir := point.direction_to(Map.road[i+1])
		var swell := fmod(time*1.7+i*.296,1.)
		var scale := (1-swell)*alpha
		var a := Map.screen(point)+PERSPECTIVE*dir.orthogonal()*sin(i*4.31)*(26-5*swell)
		var b := a + dir*PERSPECTIVE*(6+13*swell)
		_streak(a,b,4,Color(WATER,scale))
		draw_line(a,b,Color(FOAM if i%3 else SALT,scale),2)

func _splash(p: Vector2, t: float) -> void:
	var r := _wash_radius()*(1-pow(1-t,3))
	var alpha := 1-t
	draw_set_transform(p,0,PERSPECTIVE)
	draw_arc(Vector2.ZERO,r,0,TAU,64,Color(FOAM,alpha*.82),5)
	draw_arc(Vector2.ZERO,r*.83,0,TAU,64,Color(WATER,alpha),3)
	draw_set_transform(Vector2.ZERO)
	for i in 34:
		var dir := Vector2.from_angle(i*TAU/34)
		var a := p + PERSPECTIVE*dir*r*(.84+.145*sin(i*12.27))
		a.y -= (8+i%6*8)*4*t*(1-t)
		_puff(a,4,Color(WATER,alpha))
		draw_rect(Rect2((a-Vector2(2,4)).round(),Vector2(4,5)),Color(SALT if i%2 else FOAM,alpha))

# Pointed streaks and four-point glints give the shots a bright central pixel.
func _streak(a: Vector2, b: Vector2, half_width: float, color: Color) -> void:
	if a.distance_squared_to(b) < 1:
		return
	var side := a.direction_to(b).orthogonal() * half_width
	draw_colored_polygon([a,a.lerp(b,.68)+side,b,a.lerp(b,.68)-side],color)

func _glint(at: Vector2, radius: float, tint: Color, alpha: float) -> void:
	var p := at.round()
	_streak(p-Vector2(radius,0),p+Vector2(radius,0),radius*.28,Color(tint,alpha))
	_streak(p-Vector2(0,radius),p+Vector2(0,radius),radius*.24,Color(tint,alpha))
	draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)), Color(LIGHT,alpha))

func _sparks(p: Vector2, direction: Vector2, t: float, tint: Color, count: int, reach: float) -> void:
	var phase := p.x*.12+p.y*.45
	for i in count:
		var a := direction.rotated(sin(i*3.763+phase)*1.54)
		var r := reach*(.76+.24*cos(i*7.25+phase))
		var tip := p + a*r*(1-(1-t)*(1-t)) + Vector2(0,reach*t*(t-.76))
		_streak(tip-a*(3+7*(1-t)),tip,1.65-.8*t,Color(tint if i%2 else LIGHT,1-t))

func _shot(fx: Dictionary, p: Vector2, t: float) -> void:
	var q := Map.screen(Vector2(fx.tx,fx.tz))
	var aim := (q-p) / Map.SCALE
	var jumping: bool = fx.get("jump",false)
	if jumping:
		p.y -= 47 if fx.get("origin_flying",false) else 8
	else:
		var offset: Vector2 = MUZZLE[fx.type]
		p += aim.normalized()*PERSPECTIVE*offset.x - Vector2(0,offset.y)
	q.y -= 47 if fx.flying else 8
	var d := p.direction_to(q)
	var a := 1-t*t
	# A secondary effect should be visibly different from another direct hit.
	match fx.get("extra",""):
		"repeat":
			if t < .25: return
			p += d.orthogonal()*6
			t = (t-.25)/.75
		"fork":
			_streak(p,q,4,Color(GOLD,a))
			draw_line(p,q,Color(LIGHT,a),1)
			_glint(q,6,GOLD,a)
			return
		"downwash":
			for i in 3:
				var head := p.lerp(q,minf(1.,t*2.2-i*.13))
				_streak(head-d*8,head+d*3,2.,Color(GOLD if i%2 else LIGHT,a))
			if t>.4: _sparks(q,Vector2.DOWN,(t-.4)/.6,GOLD,4,14)
			return
		"ice":
			for i in 5:
				var point := p.lerp(q,i/5.+.1)
				_streak(point-Vector2(0,4),point+Vector2(0,5),3.,Color(ICE,a))
			return
		"tray":
			_nut(q-Vector2(0,10+17*t),6,Color(GOLD,a))
			return
	match fx.type:
		"arc":
			var path := PackedVector2Array([p.round()])
			var side := d.orthogonal()
			var steps := clampi(roundi(p.distance_to(q)/13),4,14)
			for i in range(1,steps):
				var bend := sin(36.7*i+floorf(t*5)+q.y*.1)*8
				path.append((p.lerp(q,float(i)/steps)+side*bend).round())
			path.append(q.round())
			draw_polyline(path,Color(SKY,.66*a),5)
			draw_polyline(path,Color(ICE,a),3)
			draw_polyline(path,Color(Color.WHITE,a),1)
			_glint(q, 9*a, ICE, a)
			_sparks(q,d,t,ICE,5,20)
		"flare":
			_streak(p,q,6,Color(EMBER,.9*a))
			draw_line(p,q,Color(GOLD,.87*a),4)
			draw_line(p,q,Color(LIGHT,a),2)
			_glint(q,12-6*t,GOLD,a)
			_sparks(q,d,t,EMBER,4,17)
		"winch":
			draw_line(p,q,Color(INK,a),4)
			draw_line(p,q,Color(SAND,a),1)
			var links := maxi(2,int(p.distance_to(q)/11))
			for i in links:
				var x := q.lerp(p,(i+t)/links)
				draw_line(x-d*2,x+d*2,Color(GOLD,a),3)
			_glint(q,9*a,EMBER,a)
			_sparks(q,d,t,GOLD,4,21)
		"mortar":
			_shock(p,q,t,fx.get("radius",2.4))
		"repeater":
			_streak(p,q,3,Color(EMBER,.75*a))
			draw_line(p.lerp(q,t),q,Color(LIGHT,a),2)
			_glint(p,9*a,GOLD,a)
			_sparks(q,d,t,GOLD,6,24)
			_glint(q,10*a,EMBER,a)

func _shock(p: Vector2, q: Vector2, t: float, radius: float) -> void:
	# The hit has already happened. Erase the arcing afterimage from impact
	# back towards the tower, with no projectile waiting to arrive.
	if t < .58:
		var tail := PackedVector2Array()
		var fade := 1-t/.58
		for i in 16:
			var s := fade*i/15.0
			tail.append(p.lerp(q,s) - Vector2(0,4*s*(1-s)*48))
		draw_polyline(tail,Color(EMBER,fade*.73),4)
		draw_polyline(tail,Color(LIGHT,fade),2)
	var origin := q + Vector2(0,8)
	var spread := radius*Map.SCALE.x * (1-(1-t)*(1-t))
	var alpha := 1-t
	draw_set_transform(origin,0,PERSPECTIVE)
	draw_arc(Vector2.ZERO,spread+5,0,TAU,48,Color(GOLD,alpha),2)
	draw_arc(Vector2.ZERO,spread+1,0,TAU,48,Color(EMBER,.64*alpha),5)
	draw_set_transform(Vector2.ZERO)
	for i in 14:
		var dir := Vector2.from_angle(i*TAU/14)
		var loc := origin + dir*PERSPECTIVE*spread*(.8+.1*sin(i*8.2))
		_puff(loc, 3+6*t, Color(EARTH if i%2 else SAND, .79*alpha))
		loc.y -= sin(PI*t)*(9+i%5*3)
		draw_rect(Rect2(loc.round(),Vector2(3,3)), Color(INK,alpha))
	if t < .62:
		_puff(q, (1-t)*19, Color(EMBER,alpha))
		_glint(q,28*alpha,GOLD,alpha)
	_sparks(q,Vector2.UP,t,GOLD,8,40)

func _blast(p: Vector2, t: float, airborne: bool) -> void:
	var spread := 1-(1-t)*(1-t)*(1-t)
	var age := minf(1,t*2.2)
	for i in 5:
		var normal := Vector2.from_angle(i*TAU/5)
		var loc := p + normal*spread*19 - Vector2(0,t*26)
		var size := 5 + 6*sin(t*PI)
		_puff(loc,size,Color(INK,.85*(1-t)))
		_puff(loc-Vector2(2,4),size*.74,Color(ASH,1-t))
		if age < 1:
			_puff(loc,size+2,Color(EMBER,1-age))
			_puff(loc-Vector2(1,3),size*.74,Color(GOLD,1-age))
	if age < 1:
		_glint(p,24*(1-age),LIGHT,1-age)
		_sparks(p,Vector2.UP,age,EMBER,9,34)
	# Chunks continue to fall after the flash has burned off.
	for i in 7:
		var dir := Vector2.from_angle(i*TAU/7 + p.x*.671)
		var travel := spread*(24+11*cos(i*4.27))
		var loc := p + dir*PERSPECTIVE*travel
		loc.y += (43 if airborne else 7)*t*t - (24+i%4*7)*4*t*(1-t)
		var axis := dir.rotated(t*12)
		var tint := EARTH if i%2 else INK
		draw_line(loc-axis*3,loc+axis*3,Color(tint,1-t*t),4)
		draw_line(loc-axis*3,loc,Color(SAND,1-t*t),2)

func _construction(p: Vector2, kind: String, t: float) -> void:
	var reverse := kind == "sell"
	var paint := GOLD if reverse else ICE
	var height := 1-t if reverse else t
	var alpha := 1-t*t
	draw_set_transform(p,0,PERSPECTIVE)
	draw_arc(Vector2.ZERO, 23+12*height, 0,TAU,32,Color(paint,alpha),2)
	draw_set_transform(Vector2.ZERO)
	for i in 8:
		var dir := Vector2.from_angle(i*PI*.25) * PERSPECTIVE
		var o := p + dir*(20+16*t)
		_puff(o, 3+4*t, Color(SAND,.69*alpha))
		var loc := (p + dir*24 - Vector2(0,height*(45+i%3*7))).round()
		draw_rect(Rect2(loc, Vector2(2,7)), Color(paint,alpha))
		if kind == "upgrade" and i%2:
			_glint(loc,7,paint,alpha)

func _pickup(p: Vector2, t: float) -> void:
	for i in 6:
		var d := Vector2.from_angle(i*TAU/6)
		var loc := p + d*31*sin(PI*t) - Vector2(0,35*t)
		_glint(loc,6,GOLD,1-t)

# Reserve space for older messages, health bars and the clickable wreck.
# Labels keep separate lanes when crossing and collection happen on one tick.
func _label_slot(pos: Vector2, width: int) -> Vector2:
	var box := Rect2((pos-Vector2(width*.5,11)).round(),Vector2(width,22))
	box.position.x = clampf(box.position.x,3,1277-width)
	box.position.y = clampf(box.position.y,66,581)
	for i in occupied.size()+1:
		var free := true
		for used in occupied:
			if not box.intersects(used):
				continue
			free = false
			if used.position.y > 90:
				box.position.y = used.position.y-23
			else:
				box.position.x += (1 if pos.x < 640 else -1)*(width+3)
			break
		if free:
			break
	occupied.append(box)
	return box.position + Vector2(0,17)

func _text(pos: Vector2, label: String, tint: Color, alpha: float, width: int) -> void:
	draw_string_outline(FONT,pos,label,HORIZONTAL_ALIGNMENT_CENTER,width,18,4,Color(INK,alpha))
	draw_string(FONT,pos,label,HORIZONTAL_ALIGNMENT_CENTER,width,18,Color(tint,alpha))

func _reward(fx: Dictionary) -> void:
	if not fx.get("value",0) and fx.kind not in ["drop","crush"]:
		return
	var t := clampf(fx.age / fx.duration,0,1)
	var alpha := minf(1,4*(1-t))
	var p := Map.screen(Vector2(fx.x,fx.z)) - Vector2(0,23+28*t)
	var label := "%+d" % int(fx.get("value",0))
	var tint := GOLD
	var width := 34
	var marked := int(fx.get("tag_bonus",0))
	match fx.kind:
		"kill":
			if fx.get("flying",false):
				p.y -= 45
			if marked:
				label = "%+d" % (fx.value-marked) if fx.value>marked else ""
				if label:
					width += 29
		"strip":
			p += Vector2(32,12)
			label = "+%d" % Game.WRECK_STEP
			tint = ICE
		"salvage":
			p.x -= 14
			width = 48
		"theft","crush","drop":
			# Collecting while a hook is in flight cuts it and pays out
			# immediately. The payment alone is the important feedback.
			if fx.kind == "drop" and not app.game.wrecks.any(func(w): return w.x == fx.x and w.z == fx.z):
				return
			label = {"theft":"STOLEN","crush":"CRUSHED","drop":"RELEASED"}[fx.kind]
			width = 74
			tint = LIGHT if fx.kind=="drop" else EMBER
		"spill":
			label = "-1 WATER"
			width = 80
			tint = FOAM
		"leak":
			label = "-%d" % fx.value
			tint = Color("ff7450")
		"build", "upgrade", "sell":
			p.y -= 29
			width = 46
			tint = GOLD if fx.value > 0 else LIGHT
		_: return
	var pos := _label_slot(p, width)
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
