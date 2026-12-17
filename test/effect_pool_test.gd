extends SceneTree
## Exercise slot pressure and redraw with the real effects canvas.
const Pool = preload("res://src/effect_pool.gd")
const Fx = preload("res://src/fx.gd")
const Game = preload("res://src/game.gd")

class Meter extends Node2D:
	const SCRAP_POSITION := Vector2(164,23)

class Store:
	func gauge_area()->Rect2:return Rect2(742,308,11,24)

class Yard:
	var receiving:=Store.new()

class Board extends Node2D:
	var rigs:=Yard.new()
	var modal := ""
	var selected := -1
	var chosen := ""
	var prefs := {"colorblind":false}
	var overlay := Meter.new()
	var game := Game.new()
	var clock := 0.0
	var cursor := -Vector2.ONE * 100
	var effects: Array[Dictionary] = []

var checks := 0
var failed := 0

func _initialize():
	call_deferred("_run")

func _check(ok: bool, what: String):
	checks += 1
	if not ok:
		failed += 1
		push_error(what)

func _cue(kind: String) -> Dictionary:
	return {"kind":kind,"x":0.,"z":0.,"age":0.,"duration":.75,"value":0}

func _pressure(tier: int):
	var pool := Pool.new()
	var live := pool.active
	pool.advance(0.,tier)
	for kind in Pool.RECEIPTS:
		pool.push(_cue(kind))
		pool.push(_cue("impact"))
		pool.advance(.5,tier,.25)
		_check(live[0].age==.25 and live[1].age==.5,kind+" stays readable at double speed")
		pool.advance(.25,tier,.25)
		_check(live.size()==1 and live[0].kind==kind,"Speed change preserves receipt")
		pool.advance(.25,tier,.25)
		_check(live.is_empty(),"Normal retirement")
	pool.push(_cue("hook"))
	_check(live.is_empty(),"Hook state comes directly from the live cable")
	var event := _cue("crane")
	event.duration = 2.
	pool.push(event)
	var first := live[0]
	for i in 100: pool.push(_cue("jam"))
	pool.push(_cue("spill"))
	for i in 100: pool.push(_cue("shot"))
	_check(live.size()==Pool.CAPACITY[tier],"Crowds respect the preset limit")
	_check(live.any(func(f):return f.kind=="spill") and live.any(func(f):return f.kind=="crane"),
			"Preserve both equipment cues even during a saturated volley")
	pool.advance(.25,0)
	_check(live.size()==Pool.CAPACITY[0] and first.age==.25,"Step down without resetting age")
	_check(event.age==0. and not event.has("rank"),"Pool owns its mutable presentation state")
	pool.advance(.5,0)
	_check(live.size()==1 and is_same(first,live[0]),"Bulk expiration keeps long-lived effects")
	pool.advance(1.25,0)
	_check(live.is_empty(),"Expire on the exact tick")
	var sky := _cue("kill")
	sky.flying = true
	pool.push(sky)
	_check(is_same(first,live[0]),"Reuse free slots")
	live.clear() # Lesson reset.
	pool.push(_cue("kill"))
	_check(is_same(first,live[0]) and not live[0].has("flying"),"Reset removes optional fields")
	live.clear()
	pool.push({"kind":"jam","age":0.,"duration":.75})
	_check(not live[0].has("value"),"Never carry a payment between kinds")
	live.clear()
	pool.push({"kind":"shot","age":0.,"duration":.37,"jump":true})
	live.clear()
	pool.push({"kind":"shot","age":0.,"duration":.16,"branch":1})
	_check(not live[0].has("jump") and live[0].branch==1,"Equal-size shot records do not inherit a second target")
	live.clear()
	pool.push(_cue("impact"))
	_check(live.size()==1 and live[0].rank>Pool.PRIORITY.shot,"A landing remains visible over a launch")

func _run():
	_check(Fx._notches()==[24,30,33,36,39,42],"Notches follow each gain through diminishing returns")
	var board := Board.new()
	root.add_child(board)
	board.add_child(board.overlay)
	var fx := Fx.new()
	board.add_child(fx)
	# A first arrival gets a small sign at the sight glass. Neither it
	# nor its collision reservation survives a fade or later wave.
	fx.queue_redraw()
	await process_frame
	await process_frame
	var static_areas:=fx.occupied.duplicate()
	_check(static_areas.size()==2 and static_areas.has(board.rigs.receiving.gauge_area()) and fx._rewards.is_empty(),"First arrival gets one depot label")
	board.overlay.self_modulate.a=0.
	fx.queue_redraw()
	await process_frame
	await process_frame
	_check(fx.occupied==[board.rigs.receiving.gauge_area()],"Clean view removes the idle label")
	board.overlay.self_modulate.a=1.
	board.game.wave=2
	fx.queue_redraw()
	await process_frame
	await process_frame
	_check(fx.occupied==[board.rigs.receiving.gauge_area()],"No idle billboard on subsequent waves")
	board.cursor=board.rigs.receiving.gauge_area().get_center()
	fx.queue_redraw()
	await process_frame
	await process_frame
	_check(fx.occupied==static_areas,"Hover identifies the same physical gauge")
	for tier in 3:
		_pressure(tier)
		var pool := Pool.new()
		board.effects = pool.active
		fx.tier = tier
		pool.advance(0.,tier)
		var flood:=_cue("spill")
		flood.value=board.game.spill_cost()
		pool.push(flood)
		for i in 64: pool.push(_cue("jam"))
		fx.queue_redraw()
		await process_frame
		await process_frame
		_check(fx.occupied.size()==static_areas.size()+1 and fx._rewards.size()==1 and fx._rewards[0].kind=="spill","Paid Spillway gets a receipt at every detail level")
		var spent := fx._particles
		_check(spent>0 and spent+fx._count(1000)==Fx.DEBRIS[tier],"Secondary particles are bounded")
		_check(fx._count(10)==0,"Allowance is shared between effects")
		pool.advance(.75,tier)
		fx.queue_redraw()
		await process_frame
		await process_frame
		_check(fx.occupied==static_areas and fx._rewards.is_empty() and not fx._particles,"No lingering receipts or spent particle allowance")
	board.free()
	print("Effect pool: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
