extends SceneTree
## Drive both maps through real canvas redraws. The marker layout is local,
## and repeated frames must not modify the live tower, convoy or payments.
const Fx = preload("res://src/fx.gd")
const Wind = preload("res://src/wind.gd")
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failures := 0

class Meter extends Node2D:
	const SCRAP_POSITION := Vector2(164,23)

class Fleet extends RefCounted:
	var instances:={}

class Board extends Node2D:
	var rigs:=Fleet.new()
	var modal := ""
	var selected := -1
	var prefs := {"colorblind":false,"scale":100}
	var overlay := Meter.new()
	var game: Game
	var clock := .15
	var cursor := Vector2(-100,-100)
	var effects: Array[Dictionary] = []
	var wind := Wind.new()
	var fx := Fx.new()

	func _ready():
		add_child(wind)
		add_child(fx)
		add_child(overlay)

	func vehicle(code: String, at: Vector2, hp := 100) -> Dictionary:
		var e := game._make_enemy(game.convoy[code],100)
		e.x = at.x
		e.z = at.y
		e.hp = hp
		e.delay = 1.5
		return e


func _initialize():
	call_deferred("_run")


func _check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _redraw(b: Board):
	b.wind.queue_redraw()
	b.fx.queue_redraw()
	await process_frame
	await process_frame


func _run():
	for index in 2: await _map(index)
	await _glider_edges()
	print("Road readability: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func _map(index: int):
	var b := Board.new()
	b.game = Game.new(index)
	var g := b.game
	g.phase = "wave"
	root.add_child(b)
	var center: Vector2 = g.map.road[g.map.distances.bsearch(g.map.merge)] if index else g.map.road[162]
	var fx := b.fx
	var at := Map.screen(center)
	var ordinary := b.vehicle("r",center+Vector2(-.3,1.5))
	await _redraw(b)
	_check(fx._pressure(at) == 0.0 and fx.bars[ordinary.id].size == Vector2(29,11), "Normal HP and delay bar alone on "+g.map.title)
	var quiet := {"kind":"kill","age":.1,"x":center.x,"z":center.y,"value":2}
	_check(fx._payments([quiet,quiet]).size()==2, "Quiet stretches preserve separate payment flights")
	var tower := g.towers[0]
	tower.x = center.x
	tower.z = center.y+2.65
	tower.priority = "weakest"
	b.selected = tower.id
	var target := b.vehicle("b",center+Vector2(.9,.8),7)
	var boss := b.vehicle("X",center+Vector2(2.4,-1.1),55)
	boss.warning = 1.4
	boss.armor = 3
	var picker := b.vehicle("s",center+Vector2(-1.3,-.1))
	var wreck := {"id":71,"x":center.x,"z":center.y,"value":Game.WRECK_BASE,"owner":-1,"hooked":false}
	g.wrecks.append(wreck)
	g._start_hook(picker,wreck)
	picker.hook_time = 1.2
	for i in 6: b.vehicle("r",center+Vector2(-3.+i,-1.5))
	var hurt := b.vehicle("r",center+Vector2(-2.3,1.35),54)
	var lone := b.vehicle("h",Vector2(-14.,4.5),35)
	var exiting := b.vehicle("h",g.map.road.back()-Vector2(1,0))
	exiting.distance = g.map.distances.back()-1.
	for kind in Game.TYPES:
		b.effects.append({"kind":"shot","type":kind,"x":center.x+2.,"z":center.y+2.,
			"tx":center.x,"tz":center.y,"tower_id":17,"level":3,"flying":false,"age":.07,"duration":.23})
	for i in 3:
		b.effects.append({"kind":"kill","x":center.x+i*.6,"z":center.y,"age":.12,
			"duration":.75,"value":2+i,"tag_bonus":i})
	if index:
		for offset in [-1.6,0.,1.6,3.2]:
			g.dust.append({"x":center.x+offset,"z":center.y,"time":1.2})
	var before := b.effects.duplicate(true)
	await _redraw(b)
	_check(fx._pressure(at) == 1.0 and fx._pressure(Fx._point(lone)) == 0.0, "An isolated bend stays independent")
	_check(fx._focus == target and fx.bars.has(target.id), "The selected tower's live target keeps a bar")
	_check(fx.bars.has(boss.id) and fx.bars.has(picker.id) and fx.bars.has(exiting.id), "Ram, cable and imminent leak stay visible")
	_check(fx.occupied.any(func(rect): return rect.size.x == 106.) and fx.occupied.any(func(rect): return rect.size.x == 80.), "Ram countdown and hook meter retain label space")
	_check(not fx.bars.has(ordinary.id) and fx.bars[lone.id].size.x == 29., "Low delay on healthy vehicles fades only in the crowd")
	_check(not fx.bars.has(hurt.id) or fx.bars[hurt.id].size.x == 22., "A damaged truck uses a local compact slot")
	_check(fx._crossfire({"tower_id":17},at) > .9 and fx._crossfire({"tower_id":b.selected},at) == 0., "Selected traces stay legible in crossfire")
	_check(fx._rewards.size() == 1 and fx._rewards[0].value == 9 and fx._rewards[0].tag_bonus == 3, "Co-tick ground bounties and tag income sum exactly")
	_check(before == b.effects and picker.hook_time == 1.2 and boss.warning == 1.4, "Painting does not change event values or timers")
	var separated := before.duplicate(true)
	separated[-1].age += .01
	separated[-2].flying = true
	_check(fx._payments(separated).size() == 3, "Air and later payments remain independent")
	if index:
		_check(b.wind.markers.size() == 1, "A connected chalk trail has one sight-loss marker")
		for marker in b.wind.markers:
			_check(not b.wind._silhouettes.any(func(box): return marker.intersects(box)), "The crossed eye sits clear of the traffic")
		_check(b.wind._opacity(at) > .1 and b.wind._opacity(at) < .4 and b.wind._opacity(Vector2(30,60)) == 1., "Chalk thins over cabs but stays visible")
	b.prefs.colorblind = true
	b.cursor = Fx._point(ordinary)-Vector2(0,11)
	await _redraw(b)
	_check(fx._inspect == ordinary.id and fx.bars[ordinary.id].size == Vector2(29,13), "Inspect restores full-size high-contrast HP and resistance")
	var free := true
	for i in fx.occupied.size():
		for j in i:
			if fx.occupied[i].intersects(fx.occupied[j]): free = false
	_check(free, "Crowded labels, plates, chalk and health bars retain separate spaces")
	var stamp := b.wind.markers.duplicate()
	await _redraw(b)
	_check(stamp == b.wind.markers and before == b.effects, "Paused paint keeps the same markers and payments")
	b.queue_free()
	await process_frame


func _glider_edges():
	var b:=Board.new()
	b.game=Game.new()
	b.game.phase="wave"
	root.add_child(b)
	var e:=b.vehicle("k",Vector2.ZERO,60)
	e.flight=1.
	e.height=2.55
	e.delay=0.
	for pitch:float in Map.TILTS:
		Map.pitch=pitch
		for zoom:float in [Map.PLAY_ZOOM,3.]:
			Map.magnification=zoom
			for y:float in [109.,316.,603.,-33.,733.]:
				var cab:=Vector2(640.,y)
				Map.translation=cab-Map.ORIGIN+Map.lift(e.height)+Vector2(0.,Map.glider_lift(e.flight))
				b.cursor=cab
				await _redraw(b)
				var visible:=y>0. and y<650.
				var bar:Rect2=b.fx.bars.get(e.id,Rect2())
				_check(visible==bar.has_area(),"Inspect the sail, even while the ground below it is behind the dock")
				if not visible:continue
				_check(b.fx._inspect==e.id and bar.position.y>=98. and bar.end.y<650.,"Glider ticks inside the playfield")
				if y==109.:
					_check(bar.position.y>y and bar.position.y-y<.55*Map.pixels().y+Map.lift(.51*Map.vehicle_height()).y+10.,"Top-edge ticks stay by the airframe")
	Map.pitch=Map.PITCH
	Map.magnification=1.
	Map.translation=Vector2.ZERO
	b.queue_free()
	await process_frame
