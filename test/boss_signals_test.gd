extends SceneTree
## Boss warnings are snapshots of live decisions. Rendering a telegraph
## must not reserve a wreck, trigger a rush or release dust early.
const Fx = preload("res://src/fx.gd")
const Game = preload("res://src/game.gd")
const Signals = preload("res://src/boss_signals.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failures := 0

class Meter extends Node2D:
	const SCRAP_POSITION := Vector2(164,23)

class Board extends Node2D:
	var modal := ""
	var selected := -1
	var prefs := {"colorblind":true}
	var clock := .3
	var cursor := Vector2(-100,-100)
	var effects: Array[Dictionary] = []
	var game: Game
	var overlay := Meter.new()
	var fx := Fx.new()

	func _ready():
		add_child(fx)
		add_child(overlay)
		game.start_wave()

	func car(code: String, at: float) -> Dictionary:
		var unit := game._make_enemy(game.convoy[code],1000)
		unit.distance = at
		game._position(unit)
		return unit

	func paint():
		fx.queue_redraw()
		await get_tree().process_frame
		await get_tree().process_frame


func _initialize():
	call_deferred("_run")


func _check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _run():
	await _scene(0,"","TOLL COLLECTOR","RAM IN")
	await _scene(1,"rake","KILN RAKE","CHALK IN")
	await _scene(2,"jack","RAIL JACK","LIFT NOW")
	await _scene(0,"tug","GATE TUG","FLOOD IN")
	print("Boss signals: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func _caption(g: Game, e: Dictionary) -> String:
	return Signals.caption(e,Signals.warning(g,e))


func _scene(stop: int, machine: String, title: String, call: String):
	var b := Board.new()
	var g := Game.new(stop)
	b.game = g
	root.add_child(b)
	var boss := b.car("X",g.map.merge-6. if machine=="rake" else 27.)
	if machine=="tug": boss.machine = machine
	_check(_caption(g,boss)==title,"Idle badge for "+title)
	boss.warning = 1.21
	var load := {}
	if machine=="jack":
		g._kill(b.car("h",boss.distance+5.))
		g._kill(b.car("h",boss.distance+2.))
		load = g.wrecks.back()
		g.rules.windup(g,boss)
		_check(Signals.claim(g,boss)==load,"Only the actual claim gets a cable")
		load.owner = 76
		_check(Signals.claim(g,boss).is_empty(),"Never paint another driver's load")
		load.owner = -1
		var socket := Signals.magnet(boss)
		_check(socket.distance_to(Fx._point(boss))<54.,"Cable starts on the crane")
	if machine=="rake":
		var sites := Signals.rake_sites(g.map)
		_check(sites.size()==5 and sites[-1]==g.map.road[g.map.distances.bsearch(g.map.merge)],"Both grades and one seam get warning teeth")
		var fan := Vector2(g.fan.x,g.fan.z)
		g.fan.angle = fan.angle_to_point(sites[0])
		_check(g.fan_covers(sites[0],g.fan.angle) and not g.fan_covers(sites[1],g.fan.angle),"The fixed fan can protect one grade alone")
	if machine=="tug":
		for angle in [0.,PI*.25,PI*.5,PI,-PI*.75,-PI*.5]:
			boss.angle = angle
			var crest := Signals.wake(boss,.5)
			var path := (crest[5]-Fx._point(boss))/Map.pixels()
			_check(crest.size()==11 and path.normalized().dot(Vector2.from_angle(angle))>.99,"The wake follows the bow around corners")
	_check(_caption(g,boss)==call+"   1.3","Round the remaining counterplay window up")
	_check(Fx.FONT.get_string_size(_caption(g,boss),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<=100,"Countdown fits the small badge")
	for i in 5:
		var car := b.car("b",boss.distance-2.-1.4*i)
		car.hp = 190
		car.delay = 2.5
	var before := g.enemies.duplicate(true)
	await b.paint()
	_check(b.fx.bars.has(boss.id) and b.fx.occupied.filter(func(r): return r.size==Vector2(106,22)).size()==1,"One priority label and boss HP for "+title)
	const Gate=Fx.GatePaint
	var entry_point:=Gate.project(g.map,boss.grade,Gate.approach(g.map,boss.grade))
	var labels:=b.fx.occupied.filter(func(r):return r.size==Vector2(106,22))
	_check(labels.size()==1 and labels.front().get_center().distance_to(entry_point)<Map.pixels().y,"Name at inbound road for "+title)
	_check(g.enemies==before and g.dust.is_empty(),"Painting leaves convoy and road state alone")
	boss.drought_line = boss.distance
	_check(_caption(g,boss)=="ARMOUR IN   1.3" and not Signals.claim(g,boss),"Drought suppresses the local signal")
	await b.paint()
	boss.erase("drought_line")
	if machine=="rake":
		g.rules.resolve(g,boss)
		var actual := {}
		for w in g.dust: actual[Vector2(w.x,w.z)] = false
		for event in g.events:
			if event.kind=="scour": actual[Vector2(event.x,event.z)] = true
		for p in Signals.rake_sites(g.map):
			_check(actual.has(p) and actual[p]==g.fan_covers(p,g.fan.angle),"The marked deposit and coverage match the eventual cloud")
	if load:
		_check(g.collect(load.id) and not Signals.claim(g,boss) and _caption(g,boss)=="LOAD GONE","Lifting breaks the warning without retargeting")
		await b.paint()
	boss.warning = 0.
	boss.rush = 2.
	boss.armor = 36
	_check(_caption(g,boss).contains("36 PLATES"),"Drought armor outlives the warning")
	await b.paint()
	b.queue_free()
	await process_frame
