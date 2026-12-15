extends SceneTree
## Use actual Salt events so the effect payload cannot drift from its source.
const Fx = preload("res://src/fx.gd")
const Exchange = preload("res://src/exchange_fx.gd")
const Game = preload("res://src/game.gd")
var checks := 0
var failed := 0

class Meter extends Node2D:
	const SCRAP_POSITION := Vector2(164,23)

class Board extends Node2D:
	var modal := ""
	var selected := -1
	var prefs := {"colorblind":false}
	var game := Game.new(2)
	var clock := 0.0
	var cursor := Vector2(-100,-100)
	var overlay := Meter.new()
	var fx := Fx.new()
	var effects: Array[Dictionary] = []

	func _ready() -> void:
		add_child(fx)
		add_child(overlay)
		game.start_wave()

	func vehicle(code: String, at: float) -> Dictionary:
		var e := game._make_enemy(game.convoy[code],500)
		e.distance = at
		game._position(e)
		return e

	func receive() -> void:
		effects.clear()
		for event in game.events:
			event.duration = .22 if event.kind == "shot" else .75
			event.age = 0.
			effects.append(event)
		game.events.clear()

	func paint(t: float) -> void:
		for event in effects: event.age = t*event.duration
		fx.queue_redraw()
		await get_tree().process_frame
		await get_tree().process_frame


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)


func _run() -> void:
	await _crossings()
	await _rebuild()
	await _crane()
	print("Exchange signals: %d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)


func _crossings() -> void:
	var b := Board.new()
	root.add_child(b)
	var g := b.game
	# Salt's surveyed pads are off the tarmac. The live indicator records
	# strip sections at the actual crossing rather than at the tower centre.
	for pad in g.map.sites:
		if g.legal_site(pad,"comb"):
			g._place(pad,"comb")
			break
	var tower: Dictionary = g.towers.back()
	b.selected = tower.id
	tower.deploy=1.
	var strip: Dictionary=tower.strip
	for i in 3:
		_check(Fx._aim_reason(g,tower,{})=="%d / 3"%(3-i),"Live count before crossing %d"%(i+1))
		await b.paint(0.)
		# A permanent DEPOT stencil can share this viewport. Compare with
		# the unselected view, then require one extra crossing-count stamp.
		var selected_count:=b.fx.occupied.size()
		var no_target:bool=b.fx._focus.is_empty()
		b.selected=-1
		await b.paint(0.)
		_check(no_target and selected_count==1+b.fx.occupied.size(),"Only the strip count appears on selection")
		b.selected=tower.id
		var cab := b.vehicle("r",strip.distance+.1)
		cab.prior=strip.distance-.1
		g.Crews.strip(g,tower)
		b.receive()
		_check(b.effects.size()==1 and b.effects[0].extra=="comb","One contact consumes one section")
		_check(b.effects[0].tx==cab.x and b.effects[0].tz==cab.z,"Dust follows the tyre")
		for t in [0.,.27,.71,.99]:await b.paint(t)
		_check(tower.teeth==2-i,"Drawing never consumes a second section")
		for e in g.enemies:e.prior=e.distance
	_check(Fx._aim_reason(g,tower,{})=="RESET","Spent road comb signals its reset")
	tower.retracted=true
	_check(Fx._aim_reason(g,tower,{})=="FLOODED","A flooded strip explains why it is retracted")
	b.queue_free()
	await process_frame


func _rebuild() -> void:
	var b := Board.new()
	root.add_child(b)
	var g := b.game
	g._kill(b.vehicle("h",28.))
	var crew := b.vehicle("d",26.8)
	var wreck := g.wrecks[0]
	g.rules.step(g)
	_check(Exchange.rebuilding(crew) and Exchange.progress(crew)==0. and not g.collect(wreck.id),"The lock starts with the repair claim")
	for i in 75: g.rules.step(g)
	_check(is_equal_approx(Exchange.progress(crew),.5),"The repair bar tracks elapsed work, independent of the Picker clock")
	for i in 5: b.vehicle("r",25.0+i)
	b.prefs.colorblind = true
	await b.paint(0.)
	_check(b.fx._urgent(crew) and b.fx.bars.has(crew.id),"A busy crew retains a high-contrast bar in a jam")
	_check(b.fx.occupied.any(func(box): return box.size==Vector2(80,22)), "The repair warning has reserved label space")
	g.events.clear()
	for i in 75: g.rules.step(g)
	b.receive()
	_check(not Exchange.rebuilding(crew) and Exchange.progress(crew)==0. and b.effects.front().kind=="returned","Completion replaces the weld with the ignition spark")
	for t in [.0,.24,.75]: await b.paint(t)
	_check(crew.type=="buggy" and not g.wrecks and not b.fx._rewards,"Revival cannot produce a second car or a fake payment")
	b.queue_free()
	await process_frame


func _crane() -> void:
	var b := Board.new()
	root.add_child(b)
	var g := b.game
	g._kill(b.vehicle("h",32.))
	g.events.clear()
	_check(g.rules.bank(g,g.wrecks[0].id),"Crane lifts a loose wreck")
	b.receive()
	_check(b.effects.size()==2 and b.effects.back().kind=="crane","The hoist accompanies the normal salvage signal")
	for t in [.02,.35,.9]: await b.paint(t)
	_check(b.fx._rewards.size()==1 and b.fx._rewards[0].value==Game.WRECK_CAP and g.ledger.salvage==Game.WRECK_CAP,"One lift, one nut flight and one payout")
	b.queue_free()
	await process_frame
