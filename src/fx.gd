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

func _draw() -> void:
	var game = app.game
	var time: float = app.clock
	occupied.clear()
	for tower in game.towers:
		_platform(tower, time, game.overdrive > 0)
	for e in game.enemies:
		_dust(e, time)
	for w in game.wrecks:
		_smoke(w, time)
	for fx in app.effects:
		var p := Map.screen(Vector2(fx.x,fx.z))
		var t := clampf(fx.age / fx.duration, 0, 1)
		match fx.kind:
			"shot": _shot(fx, p, t)
			"kill": _blast(p - Vector2(0,47 if fx.get("flying",false) else 8), t, fx.get("flying",false))
			"build", "upgrade", "sell": _construction(p, fx.kind, t)
			"salvage": _pickup(p, t)
	# Keep information above the short-lived flashes.
	for w in game.wrecks:
		_wreck(w, time)
	for e in game.enemies:
		if e.hp < e.max_hp or e.type == "boss":
			_health(e)
	for fx in app.effects:
		if fx.kind != "shot":
			_reward(fx)

func _platform(tower: Dictionary, time: float, boost: bool) -> void:
	var p := Map.screen(Vector2(tower.x,tower.z)).round()
	if tower.level > 1:
		var paint := EMBER if tower.branch == 0 else ICE
		for i in tower.level:
			var pin := p + Vector2(i*7 - floori(3.5*tower.level),14)
			draw_rect(Rect2(pin-Vector2.ONE, Vector2(8,7)), INK)
			draw_rect(Rect2(pin, Vector2(6,5)), paint)
			draw_rect(Rect2(pin, Vector2(6,1)), LIGHT)
	if boost:
		for i in 5:
			var f := fmod(time*1.35 + i*.2 + tower.id*.215, 1.0)
			var a := (p + Vector2(sin(i*5.1)*26, 6-60*f)).round()
			draw_rect(Rect2(a,Vector2(2,6)), Color(ICE,1-f))
			draw_rect(Rect2(a,Vector2(2,2)), Color(LIGHT,1-f))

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
	var n := 6 if dirt else 3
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
	for badge in occupied:
		if bar.intersects(badge):
			bar.position.y = badge.position.y - height - 3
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
	draw_rect(Rect2(at-Vector2.ONE*floorf(radius*.4), Vector2.ONE*floorf(radius*.4)*2), INK)

func _wreck(w: Dictionary, time: float) -> void:
	var p := Map.screen(Vector2(w.x,w.z)).round()
	var remaining := clampf(w.time/Game.WRECK_TIMEOUT,0,1)
	var tint := GOLD if remaining > .25 else EMBER.lerp(LIGHT,.25+.25*sin(time*16))
	var hover: bool = app.cursor.distance_squared_to(p) < 22*22
	var edge := LIGHT if hover else tint
	occupied.append(Rect2(p-Vector2(22,22),Vector2(44,44)))
	draw_circle(p,21,INK)
	draw_arc(p,18,0,TAU,32,ASH,3)
	draw_arc(p,18,-PI*.5,TAU*remaining-PI*.5,32,edge,3)
	_nut(p+Vector2(-9,0),6,GOLD)
	draw_string(FONT,p+Vector2(-3,6),str(w.value),HORIZONTAL_ALIGNMENT_CENTER,17,17,LIGHT)
	if hover:
		draw_arc(p,23,0,TAU,32,LIGHT,1)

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
	if not fx.get("value",0):
		return
	var t := clampf(fx.age / fx.duration,0,1)
	var alpha := minf(1,4*(1-t))
	var p := Map.screen(Vector2(fx.x,fx.z)) - Vector2(0,23+28*t)
	var label := "%+d" % fx.value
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
		"theft":
			label = "STOLEN"
			width = 56
			tint = EMBER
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
