extends SceneTree
## Optional field report. Example: godot --headless -s test/finale_replay.gd -- 3 2 Beacon Cable
## Observe at the stock quarter-second cadence. Add --hold to omit the final Spillway only.
const Defense=preload("res://test/defense.gd")
const PLANS=[Defense.PLANS,Defense.QUARRY,Defense.SALT,Defense.COAST]

class Orders extends "res://test/defense.gd":
	var hold:=false

	func prepare():
		if hold and g.wave==10:use_spills=false
		super.prepare()

class Shift extends "res://src/game.gd":
	var threat:={}
	var seconds:=0.
	var report:={}

	func step(dt:float)->void:
		super.step(dt)
		if wave!=10:return
		seconds+=dt
		if threat.is_empty():
			for e in enemies:
				if e.type=="boss":
					threat=e
					report={"entry":seconds,"max":e.max_hp,"warning":0,"action":0}
					break
		if threat.is_empty():return
		if not report.has("when") and threat not in enemies:
			report.when=seconds
			report.progress=snappedf(inverse_lerp(map.distances.front(),map.distances.back(),threat.distance),.0001)
		for e in events:
			if e.kind=="warning":report.warning+=1
			if e.kind=="rush":report.action+=1

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	var hold:="--hold" in args
	if hold:args.remove_at(args.find("--hold"))
	if args.size()<3 or not args[0].is_valid_int() or not args[1].is_valid_int():
		push_error("Expected stop 0–3, mode 0–2 and one or more order names")
		return
	var stop:=int(args[0])
	var mode:=int(args[1])
	if stop not in range(PLANS.size()) or mode not in range(3):return
	for name in args.slice(2):
		if name not in PLANS[stop]:
			push_error("Unknown order "+name)
			return
		var d:=Orders.new(PLANS[stop][name],true)
		d.hold=hold
		var game:=Shift.new(stop,mode)
		d.g=game
		d.run()
		print("BOSS ",JSON.stringify(game.report))
		print("RUN ",JSON.stringify([stop,mode,name,true,game.phase,d.logs,game.ledger,d.spills,game.pickups,d.reels,d.swept,d.auto_lifts,game.loadout,d.transferred,game.run_summary().stars,game.towers.map(func(t):return t.type),d.orders]))
		if game.phase not in ["won","lost"] or d.logs.any(func(row):return row[7]>=150.):return
		if game.phase=="won" and not game.report.has("when"):return
	quit(0)
