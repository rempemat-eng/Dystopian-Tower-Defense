extends SceneTree
## Test projection and animation contracts without opening a display.
const Fx = preload("res://src/fx.gd")
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")

class Board extends Node2D:
	var game := Game.new()
	var clock := 0.0
	var cursor := Vector2.ZERO
	var effects: Array[Dictionary] = []

var checks := 0
var failed := 0

func _initialize():
	call_deferred("_test")

func _check(condition: bool, reason: String):
	checks += 1
	if not condition:
		failed += 1
		push_error(reason)

func _test():
	var board := Board.new()
	root.add_child(board)
	var fx := Fx.new()
	board.add_child(fx)
	var game := board.game
	# Put a pickup truck at the first bend, with a tow operator behind it.
	var picker := game._make_enemy(Game.CONVOY.s,75)
	picker.distance = 17.0
	game._position(picker)
	var wreck := {"id": 42,"x": picker.x+1.3,"z":picker.z,
		"owner":-1,"hooked":false,"value":Game.WRECK_BASE}
	game.wrecks.append(wreck)
	_check(Fx._hook_progress(wreck,{})==0.0,"Normal salvage has no timer")
	game._start_hook(picker,wreck)
	_check(Fx._hook_progress(wreck,picker)==0.0,"Cable starts retracted")
	picker.hook_time = Game.HOOK_SECONDS*.5
	_check(Fx._hook_progress(wreck,picker)==.5,"Half-time cable meter")
	var a := Map.screen(Vector2(picker.x,picker.z))
	var b := Map.screen(Vector2(wreck.x,wreck.z))
	var cast := Fx._cable_path(a,b,.12)
	var slack := Fx._cable_path(a,b,.5)
	var taut := Fx._cable_path(a,b,1.)
	_check(cast[0].is_equal_approx(a) and cast[-1].distance_to(a)<a.distance_to(b), "Hook leaves the Picker before landing")
	_check(slack[-1].is_equal_approx(b) and taut[-1].is_equal_approx(b), "Load remains attached while reeling")
	_check(slack[6].y>taut[6].y and taut[6].distance_to(a.lerp(b,.5))<=1.01, "Chain pulls taut")
	_check(Fx._lights(picker).is_empty(), "No brake lamps in free traffic")
	picker.jammed = true
	var lamps := Fx._lights(picker)
	_check(lamps.size()==2, "Jammed trucks show both lights")
	for lamp in lamps:
		var along := Vector2.from_angle(picker.angle)
		_check((lamp+Vector2(0,9)-a).dot(along*Map.SCALE)<0, "Brake lights trail the cab")
	picker.burrowed = true
	_check(Fx._lights(picker).is_empty(),"Submerged vehicles hide their lights")
	picker.burrowed = false

	var boss := game._make_enemy(Game.CONVOY.X,2000)
	boss.distance = 37.0
	boss.armor = 3
	boss.warning = Game.WARNING_SECONDS
	game._position(boss)
	var marks := Fx._route_marks(boss.segment,.5)
	_check(marks.size()==6,"Three boss chevrons ahead")
	for i in range(0,marks.size(),2):
		var d := Map.distance_to_road(Map.ground(marks[i]))
		_check(d < .03 and marks[i+1].is_normalized(), "Ram marks follow the actual bend")
	_check(Fx._route_marks(Map.road.size()-2,.5).is_empty(), "No warning beyond the depot")
	_check(Fx._wash_radius()==Game.SPILL_RADIUS*Map.SCALE.x, "Spill projection matches simulation")
	game.spill={"x":6.2,"z":4.9,"time":Game.SPILL_SECONDS}
	for kind in ["crush","plate","spill","jam","shunt","rush","drop","theft","salvage"]:
		board.effects.append({"kind":kind,"value":1,"x":2.0,"z":-2.0,"age":0.0,"duration":.75})
	var extras := {"repeat":"repeater","downwash":"repeater","fork":"flare","tray":"winch","ice":"arc"}
	for extra in extras:
		board.effects.append({"kind":"shot","type":extras[extra],"extra":extra,"x":1.0,"z":1.0,"tx":2.0,
			"tz":1.0,"flying":false,"jump":extra!="repeat","age":0.0,"duration":.14})
	# Request real CanvasItem redraws in both Picker phases. The test runner
	# fails on a Godot error even if the engine returns status 0.
	await process_frame
	await process_frame
	_check(fx.occupied.size()>=4, "Wreck, hook meter and boss labels reserved")
	wreck.hooked = true
	picker.tow = picker.hook
	picker.hook = -1
	picker.hook_time = 0.
	_check(Fx._hook_progress(wreck,picker)==1., "Completed tow ignores the old hook clock")
	boss.warning = 0.
	boss.rush = 2.0
	for fraction in [.4,.75,.99]:
		board.clock = fraction
		for event in board.effects: event.age = event.duration*fraction
		fx.queue_redraw()
		await process_frame
	_check(fx.occupied.size()>=4, "Moving tow and charge show their captions")
	_check(picker.tow==42 and wreck.value==Game.WRECK_BASE and boss.armor==3, "Animation cannot change combat or payout")
	board.queue_free()
	await process_frame
	print("Road effects: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
