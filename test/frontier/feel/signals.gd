extends RefCounted
## The lost amount belongs to the truck which passed the gate. Pressure
## expenditure, deliberate pump use and a refill never start a second raid.
const Map = preload("res://src/map.gd")
const Stock = preload("res://src/reserve.gd")
const Game = preload("res://src/game.gd")
const Plant = preload("res://src/quarry_mesh.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const SHOW := 1.08
const GROUP := .43
const STAMP := Rect2(529., 52., 407., 47.)
const STEEL := Color("354448")
const OCHRE := Color("e3b567")
const WHITE := Color("ede6cc")
const RED := Color("d86d4a")
var amount := 0
var age := SHOW
var _meter: MeshInstance3D
var _pointer: MeshInstance3D
var _lamp: MeshInstance3D
var _height := 0.
var _initial := 0.
var _last := -1

func reset():
	age = SHOW
	amount = 0
	_last = -1

func advance(seconds: float):
	if amount > 0:
		age = minf(age + seconds, SHOW)
		if age >= SHOW:
			amount = 0

func debit(loss: int):
	if loss <= 0: return
	if age >= GROUP: amount = 0
	amount += loss
	age = 0.

func _mill_lamp(site: Node3D):
	# A small louvred repeater sits on the water column. Mount to
	# the housing, never to the scaling liquid mesh.
	var seat := Vector3(_meter.position.x,1.33,_meter.position.z-.1)
	var bracket := Plant.new()
	bracket.block(Vector3.ZERO,Vector3(.358,.087,.226),.024,STEEL)
	bracket.pipe(Y*.031,Y*.093,.116,Color("996644"),10)
	bracket.pipe(Y*.082,Y*.245,.097,Color("713c31"),10)
	bracket.pipe(Y*.238,Y*.279,.118,STEEL,10)
	for side: float in [-1.,1.]:
		var rib := X * side * .082 + Z * .077
		bracket.pipe(rib+Y*.081,rib+Y*.261,.011,STEEL,6)
	var shroud := bracket.finish("LevelRepeater")
	shroud.scale = Vector3.ONE*.63
	shroud.position = seat
	site.add_child(shroud)
	var glass := Plant.new()
	glass.pipe(Y*.093,Y*.237,.102,Color("f25a31"),10)
	_lamp = glass.finish("LowPressure")
	_lamp.position = seat
	_lamp.scale = Vector3.ONE*.63
	site.add_child(_lamp)

func _mount(site: Node3D, id: String):
	match id:
		"canal":
			_meter = site.level
			_lamp = site.lens
		"dock":
			_meter = site.fuel
			_lamp = site.alarm
		"thaw":
			_meter = site.gauge
			_lamp = site.witness
		"mill":
			_meter = site.gauge
			_mill_lamp(site)
		_:return
	var glass := _meter.mesh.get_aabb()
	_height = glass.end.y
	# The pressed brass rider clips around the side flanges of the
	# glass. Leave a gap in front of the liquid, even while it falls.
	var span := glass.size.x * .5
	var lip := glass.end.z
	var rider := Plant.new()
	rider.block(Z*(lip+.022),Vector3(2.*span+.053,.035,.021),.008,STEEL)
	rider.box(Z*(lip+.044),Vector3(2.*span+.024,.018,.009),WHITE)
	for side: float in [-1.,1.]:
		var shoe := X * side * (span+.016)
		rider.block(shoe+Z*.004,Vector3(.021,.052,2.*lip+.027),.006,OCHRE)
		rider.pipe(shoe+Z*(lip+.026),shoe+Z*(lip+.051),.012,STEEL,6)
	_pointer = rider.finish("TankFloat")
	site.add_child(_pointer)

static func travel(seconds: float) -> float:
	# The float catches for half a beat then seats on the lower stop.
	# One small rebound suits a steel guide without ringing at rest.
	var fall := clampf((seconds-.047)/.26,0.,1.)
	var lift := clampf((seconds-.307)/.12,0.,1.)
	return fall * fall - .071 * 4. * lift * (1.-lift)

static func alarm(seconds: float) -> bool:
	return seconds < .178 or (seconds > .282 and seconds < .49)

func sync(site: Node3D, g: Game):
	if not is_instance_valid(_meter) or _meter.get_parent() != site:
		_mount(site,g.map.id)
		if not is_instance_valid(_meter): return
	var level := float(g.water) / g.starting_water()
	# Retain the real display height when several arrivals share a tick.
	# A new pump cost or a refill cancels any out-of-date travel.
	if _last < 0 or (age > .0 and _last != g.water):
		_initial = level
	elif age == 0. and _last != g.water:
		_initial = clampf((_pointer.position.y-_meter.position.y)/_height,level,1.)
	_last = g.water
	var fraction := lerpf(_initial,level,travel(age)) if g.water else .0
	_pointer.position = _meter.position + Y * (_height * fraction)
	_lamp.visible = not g.water or (amount > 0 and alarm(age))

# Three sites unload north of the gauge. The oil line unloads to
# the south. Hang the order on the yard side of each glass, avoiding
# the approach lane. If this would run off the edge, use the side.
static func ticket(p: Vector2, south := false) -> Rect2:
	var x := p.x - 85. if south else p.x - 56.
	var y := p.y + 29. if south else p.y - 90.
	if not south and p.y > 91. and p.y < 152.:
		x = p.x + 33. if p.x < 1082. else p.x - 203.
		y = p.y - 18.
	elif south and y > 577.:
		x = p.x - 203. if p.x>640. else p.x+33.
		y = p.y - 18.
	return Rect2(roundf(clampf(x,9.,1101.)),roundf(clampf(y,102.,577.)),170.,35.)

func _shortfall(board, g: Game):
	var south := g.map.DEPOT.y < _meter.position.z
	var foot := _meter.position if south else _meter.position + Y*_height
	var tip := Map.screen(Map.projected_foot(foot))
	var body := ticket(tip,south)
	var x := body.position.x
	var y := body.position.y
	var edge := tip.clamp(Vector2(4.,91.),Vector2(1276.,616.))
	var start := edge.clamp(body.position,body.end)
	var mark := start.lerp(edge,smoothstep(.0,.105,age))
	if start.distance_squared_to(mark) > .1:
		board.draw_line(start,mark,board.WELL,3.,true)
		board.draw_line(start,mark,board.ORANGE,1.25,true)
	board.slab(body,board.WELL,4)
	board.box(x+5,y+5,3,25,board.ORANGE)
	var swatch := Stock.ink(g.reserve_id)
	var left := "%02d LEFT" % g.water
	board.label(x+10,y+20,"−%d %s"%[amount,board._stock()],17,board.ORANGE,86,board.heavy)
	board.box(x+96,y+6,1,15,board.RULE)
	board.label(x+97,y+20,left,16,board.CHALK,70,board.heavy)
	var size := g.starting_water()
	var stop := minf(size,g.water+amount*(1.-travel(age)))
	for i in size:
		var tint:Color = swatch if i < g.water else (RED if i < stop else board.IRON)
		var a := roundi(148.*i/size)
		var b := roundi(148.*(i+1)/size)
		board.box(x+13+a,y+25,b-a-1,4,tint)

# The number and the two punched rules seat on the pair of audible
# contacts. The text remains fixed while the strip withdraws.
func _dispatch(driver, opening: bool):
	var board = driver.board
	var g: Game = driver.g
	var lifetime := 1.55 if opening else 1.95
	var time: float = lifetime - driver.announcement
	var width := roundf(STAMP.size.x * minf(smoothstep(-.04,.115,time),smoothstep(0.,.118,driver.announcement)))
	var x := STAMP.position.x
	var y := STAMP.position.y
	var tone:Color = Stock.ink(g.reserve_id) if opening else board.BRASS
	if width < 10.: return
	board.slab(Rect2(x,y,width,STAMP.size.y),board.WELL,4)
	board.box(x+width-6,y+5,3,36,tone)
	if width < STAMP.size.x: return
	var number := g.wave if opening else g.wave-1
	var rise := roundf(3. * (1.-smoothstep(.114,.21,time)))
	board.slab(Rect2(x+7,y+5,48,37),board.IRON,3)
	board.label(x+7,y+32+rise,"%02d"%number,26 if number<100 else 20,tone,48,board.heavy)
	var title: String
	var line: String
	if opening:
		title = g.dispatch().name.to_upper()
		line = "%d inbound    /    Protect the %s" % [board._dispatch_size,board._stock().to_lower()]
	else:
		title = "ROAD CLEAR    /    +%d SCRAP" % driver.receipt
		line = "%d earned    +    %d clear bonus" % [driver.receipt-Game.CLEAR_BONUS,Game.CLEAR_BONUS]
	board.label(x+66,y+20,title,board.fit_size(title,board.heavy,20,285),board.CHALK,-1,board.heavy)
	board.label(x+66,y+38,line,board.fit_size(line,board.font,16,285),tone)
	var passed := smoothstep(.205,.399,time)
	for i in 3:
		var n := i if opening else 2-i
		var dx := x+359.+n*11.
		var lit := tone if passed >= .18+i*.34 else STEEL
		board.draw_line(Vector2(dx,y+32.),Vector2(dx+6.,y+14.),lit,3.,true)

func draw(driver, selected: Dictionary):
	if driver.hold or driver.guide or driver.g.phase in ["won","lost"]:return
	if amount > 0:
		_shortfall(driver.board,driver.g)
	elif driver.announcement > 0 and not selected and not driver.chosen:
		_dispatch(driver,driver.g.phase=="wave")
