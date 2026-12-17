extends SceneTree
## Exercise the live Regional Line books. Classic direct constructors still
## own the previous repair and powered-reel rules for archived replays.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Game=preload("res://src/game.gd")
const Snapshot=preload("res://src/wave_start.gd")
var checks:=0
var errors:=0

func check(ok:bool,why:String):
	checks+=1
	if ok:return
	push_error(why)
	errors+=1

func wreck(g:Game)->Dictionary:
	var cab:=g._make_enemy(g.convoy.h,1)
	g._kill(cab)
	return g._wreck(cab.id)

func settle(index:int,contract:int):
	var g:Game=Runs.issue(index,contract)
	var tag:="%s %d "%[g.map.id,contract]
	check(not g.sweep and not g.toggle_sweep(),tag+"no timer")
	g.wave=5
	g.water=12
	g.scrap=1200
	check(g.repair_limit()==0 and g.repair_cost()==0 and not g.can_repair() and not g.repair(),tag+"no repair stock")
	check(g.water==12 and g.scrap==1200 and g.ledger.repairs==0,tag+"no spare reserve or charge")
	check(g.start_wave(),tag+"launch")
	var hand:=wreck(g)
	var loose:=wreck(g)
	var denied:=wreck(g)
	denied.owner=999
	var hooked:=wreck(g)
	hooked.hooked=true
	loose.value=Game.scorched_price(36)
	loose.scorched=true
	loose.gross=36
	check(g.collect(hand.id) and not g.collect(hand.id),tag+"one click, one receipt")
	check(g.hand_salvage()==1 and not g.collect(hooked.id),tag+"no taking a secured tow")
	var before:int=g.ledger.salvage
	g._finish_wave()
	check(g.phase=="build" and g.wrecks.is_empty() and g.pickups.discarded==2,tag+"no abandoned claims paid")
	check(g.pickups.saved==2 and g.hand_salvage()==1 and g.ledger.salvage==before+loose.value,tag+"current price, separate hand receipt")
	var receipts:=0
	for event in g.events:
		if event.get("banked",false) and event.kind=="salvage" and event.value==loose.value:receipts+=1
	check(receipts==1,tag+"single clear receipt")
	check(not g.collect(loose.id) and not g.yard_ready() and g.clear_yard()==0,tag+"no duplicate sales during building")
	check(not g.repair() and g.water==12,tag+"same reserve after a clear")
	g.start_wave()
	wreck(g)
	g.water=0
	g._finish_wave()
	check(g.phase=="lost" and g.pickups.saved==2 and not g.wrecks and g.ledger.salvage==before+loose.value,tag+"no settlement on depot loss")

func challenge():
	for clicks in [11,12]:
		var g:Game=Runs.issue(0,1)
		g.wave=g.waves.size()
		g.start_wave()
		for n in clicks:
			var load_=wreck(g)
			check(g.collect(load_.id),"Count a hand pickup")
		wreck(g)
		g._finish_wave()
		check(g.pickups.saved==clicks+1 and g.hand_salvage()==clicks,"Loose wreck pays but cannot meet Hand salvage")
		check(g.phase==("won" if clicks==12 else "lost"),"Twelfth hand pickup required")
		if clicks==12:
			var before:=g.scrap
			check(g.keep_going() and g.scrap==before+g.clear_bonus(g.wave-1),"Continuing credits clear pay once")
			check(g.start_wave() and g.pickups.saved==13 and g.hand_salvage()==12,"No second credit on Infinite entry")

func checkpoint():
	var g:Game=Runs.issue(0,0)
	var start:=Snapshot.new()
	g.start_wave()
	wreck(g)
	g._finish_wave()
	var money:=g.scrap
	start.take(g,0.)
	g.start_wave()
	check(g.collect(wreck(g).id),"Manual salvage after checkpoint")
	check(start.restore(g) and g.scrap==money and g.hand_salvage()==0 and g.pickups.saved==1,"Retry restores both counters and settled scrap")
	g.start_wave()
	wreck(g)
	g._finish_wave()
	check(g.pickups.saved==2 and g.hand_salvage()==0,"One more payment after retry")

func yard():
	var g:Game=Runs.issue(2,0)
	g.start_wave()
	check(g.rules.bank(g,wreck(g).id),"Crane still recovers a loose load")
	var load_=wreck(g)
	load_.distance=g.map.traffic.centers[0]
	check(not g.map.traffic.blocked(g,0),"Rail deck release")
	check(g.hand_salvage()==0 and g.pickups.saved==2,"Machine lifts are separate from hand pickups")
	g._finish_wave()
	check(g.ledger.salvage==g.WRECK_CAP+g.WRECK_BASE,"No second credit for the crane or track gang")

func tow():
	for index in [0,4]:
		var line:Game=Runs.issue(index,0)
		line._place(Vector2.ZERO,"winch")
		var hook:Dictionary=line.towers.back()
		check(not line.can_change_priority(hook) and not line.set_priority(hook.id,"first") and hook.priority=="smart","Tow hook always uses the biggest load")
		line._place(Vector2(1.,1.),"repeater")
		var gun:Dictionary=line.towers.back()
		check(line.can_change_priority(gun) and line.set_priority(gun.id,"first"),"Other posts retain manual targeting")
		check("reel" not in line.tower_spec("winch").description and "Picker" in line.tower_paths("winch")[1].cap_description,"Tow hook card explains the current cable")
	var g:Game=Runs.issue(0,0)
	g.scrap=1000
	g._place(Vector2(0.,1.),"winch")
	var t:Dictionary=g.towers.back()
	for side in [0,0,1,1,1]:check(g.upgrade(t.id,side),"Second drum and Right of way")
	check(not g.toggle_reel(t.id) and not t.reel,"Tow hook has no salvage mode")
	g.start_wave()
	var load_=wreck(g)
	load_.x=1.
	load_.z=0.
	g._spawn_in=6.
	g.step(4.)
	check(g.wrecks.size()==1 and not g.pickups.saved,"No timed or automatic pickup mid-wave")
	var picker:=g._make_enemy(g.convoy.s,500)
	picker.x=1.
	picker.z=0.
	picker.distance=16.
	g._start_hook(picker,load_)
	var rear:=g._make_enemy(g.convoy.h,500)
	var front:=g._make_enemy(g.convoy.h,500)
	rear.x=1.
	rear.z=0.
	rear.distance=14.
	front.x=1.5
	front.z=0.
	front.distance=15.
	check(g._target(t).id==front.id,"Biggest load, then nearest the depot, even with a Picker hooking")
	g._shoot(t)
	check(t.latch==front.id and front.drag<1. and picker.hook==load_.id,"One cable holds one cab")
	front.x=rear.x+20.
	rear.x=30.
	t.cooldown=0.
	g._shoot(t)
	check(t.latch==picker.id and picker.hook<0 and load_.owner<0 and t.rescues==1,"Right of way breaks a hook")
	check(g.wrecks.size()==1 and t.salvage==0 and not g.pickups.saved,"Freed wreck stays on the road")
	picker.tow=load_.id
	load_.owner=picker.id
	load_.hooked=true
	t.cooldown=0.
	g._shoot(t)
	check(picker.tow<0 and not load_.hooked and t.rescues==1 and g.collect(load_.id),"A taut tow drops too, with one rescue per load")

func _initialize():
	for index in 8:
		for contract in 3:settle(index,contract)
	challenge()
	checkpoint()
	yard()
	tow()
	var legacy:=Game.new(0,0)
	check(legacy.sweep and legacy.repair_limit()==3 and legacy.toggle_sweep(),"Classic book remains playable")
	print("Regional salvage: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))
