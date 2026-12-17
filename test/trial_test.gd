extends SceneTree
## Gated Pass dispatches. No terrain, graphics context or profile required.
const Trial=preload("res://src/trial_game.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func _initialize():
	quit(1)
	roster()
	buffer()
	orders()
	train()
	vehicle_rules()
	print("Dry Road: ",checks," checks, ",failed," failed")
	quit(int(failed>0))

func add(g:Trial,code:String,at:float)->Dictionary:
	var unit:Dictionary=g.convoy[code]
	var e:=g._make_enemy(unit,unit.hp)
	e.distance=at
	g._position(e)
	if code=="X":g._align_train()
	return e

func empty()->Trial:
	var g:=Trial.new()
	g.towers.clear()
	g.start_wave()
	g._cursor=g.dispatch().formation.length()
	return g

func roster():
	var plain:=Game.new()
	var trial:=Trial.new()
	var relief:=Trial.new(0)
	var drought:=Trial.new(2)
	check(trial.is_field_trial() and not plain.has_method("is_field_trial"),"Trial detection independent of challenge")
	check(not trial.challenge and not trial.overtime and trial.stop==0,"Separate local duty")
	check(trial.map.road==plain.map.road and trial.map.sites==plain.map.sites,"Unchanged Pass")
	check(trial.waves.size()==10 and plain.waves==Game.WAVES and trial.waves!=plain.waves,"Separate dispatch list")
	check(trial.waves[0].scale>relief.waves[0].scale and drought.water==15,"Difficulty rules")
	check(trial.waves==Trial.DISPATCHES and Trial.new().waves==trial.waves and Game.new().convoy==Game.CONVOY,"No shared mutations across modes")
	check(trial.convoy.r.type=="breaker" and plain.convoy.r.type=="buggy" and not plain.convoy.has("o"),"Keep campaign jobs")
	check(Trial.Stock.valid(0,trial.loadout,true) and trial.loadout.has("repeater"),"A volunteer can cover both roads and air")
	check(trial.set_loadout(["comb","watch","pitch","rack","flak"],true),"Other five crews available")
	var book:=""
	for row in trial.waves:
		check(row.formation.strip_edges()==row.formation and row.spacing>0. and row.gap>0. and "  " not in row.formation,row.name+" is spaced")
		book+=row.formation.replace(" ","")
	for code in trial.convoy:
		check(book.contains(code) and trial.convoy[code].damage>0 and trial.convoy[code].name!="","Reachable job "+code)
	check(book.count("X")==1 and trial.waves.back().formation.contains("X"),"Only one inspection")

func buffer():
	var g:=empty()
	var unseen:=add(g,"s",2.9)
	var waiting:=add(g,"r",1.3)
	g._slow(unseen,.65,4.)
	g.step(.5)
	check(waiting.x<g.VISIBLE_FROM and waiting.compression==0. and not waiting.get("spent",false),"Entry is too early to start a counter")
	g.step(.95)
	check(waiting.x>=g.VISIBLE_FROM and waiting.compression>0. and waiting.compression<.6,"Player gets a full reaction window inside the gate")
	g=empty()
	var lead:=add(g,"s",11.)
	var rear:=add(g,"r",11.-g._gap(g.convoy.s,g.convoy.r))
	g._slow(lead,.65,4.)
	g.step(59.*Game.TICK)
	check(rear.compression>.96 and not lead.has("pulse"),"Rail compresses for a full second")
	g.step(Game.TICK)
	check(rear.spent and lead.has("pulse"),"First stroke")
	var start:float=lead.distance
	g.step(.5)
	check(lead.distance-start<=1.+.5*lead.speed*.65+1e-6 and lead.distance-start>.5*lead.speed*.65+.8,"One metre of extra travel, spread over time")
	check(not lead.has("pulse") and is_zero_approx(rear.compression),"No repeated shove")
	for cause in ["wet","arrest","loss"]:
		g=empty()
		lead=add(g,"s",11.)
		rear=add(g,"r",11.-g._gap(g.convoy.s,g.convoy.r))
		g._slow(lead,.65,4.)
		g.step(.6)
		match cause:
			"wet":g.use_spill(Vector2(rear.x,rear.z))
			"arrest":g._slow(rear,0.,.7)
			"loss":g._kill(lead)
		g.step(.6)
		check(rear.spent and rear.compression==0. and not lead.has("pulse"),cause+" cancels the buffer")
	g=empty()
	var h:=add(g,"h",10.)
	g._kill(h)
	rear=add(g,"r",9.9)
	g.step(1.)
	check(g.wrecks.size()==1 and g.pickups.crushed==0 and g.wrecks[0].value>Game.WRECK_BASE,"Breaker passes but cannot crush a load")

func order_setup()->Trial:
	var g:=empty()
	add(g,"h",17.)
	add(g,"o",14.95)
	add(g,"r",13.16)
	return g

func orders():
	var g:=order_setup()
	var escort:=g.enemies[2]
	var boss:=g.enemies[1]
	g.step(1.96)
	check(boss.flag>0. and boss.flag<.1 and not escort.passing,"Road boss warns before the pass")
	g._kill(boss)
	g.step(.4)
	check(not escort.passing,"No order survives a lost flag car")
	g=order_setup()
	escort=g.enemies[2]
	boss=g.enemies[1]
	g.step(2.35)
	check(boss.flag_used and escort.passing and escort.weave>.88,"One shoulder order, no speed bonus")
	g._kill(boss)
	g.step(.4)
	check(escort.passing and is_equal_approx(escort.velocity,escort.speed),"A committed car keeps its lane")
	g.step(10.)
	check(not escort.passing and escort.weave==0.,"Return through a gap before the crossing")
	g=order_setup()
	escort=g.enemies[2]
	g.step(1.96)
	add(g,"b",escort.distance-.5)
	g.step(.12)
	check(not escort.passing,"An occupied shoulder refuses a pass")

func train():
	var g:=empty()
	var cab:=add(g,"X",35.)
	check(g.enemies.size()==1 and cab.damage==20 and cab.hp==340 and g.coupling.hp==145,"A cab and two couplings count as one arrival")
	var axle:=g.drawbar.train_axles(35.)
	var first:int=g.coupling.id
	var t:=Trial.stats("repeater",1)
	t.type="repeater"
	t.id=1
	t.branch=-1
	t.level=1
	g._hit(t,g.coupling,145,false)
	check(g.wrecks.size()==1 and g.wrecks[0].id==first and g.wrecks[0].tank==2 and is_equal_approx(g.wrecks[0].distance,axle[2]),"Rear wreck at its axle")
	check(cab.damage==12 and cab.tanks==1 and g.coupling.id!=first and g.ledger.bounty==0,"One tank left, no phantom cab award")
	g._hit(t,g.coupling,145,false)
	check(cab.damage==4 and cab.tanks==0 and not g.coupling and g.wrecks.size()==2,"Both detached")
	g._hit(t,cab,340,false)
	check(not g.enemies and g.ledger.bounty==50 and g.wrecks.size()==2,"Single cab bounty")
	for n in 3:
		g=empty()
		cab=add(g,"X",g.map.distances.back()-.01)
		for i in 2-n:g._kill(g.coupling)
		g.step(.1)
		check(g.water==20-(4+8*n) and not g.tractor and not g.coupling and g.last_leak=="Last Draw","Arrival once with %d attached"%n)
	g=empty()
	cab=add(g,"X",35.)
	g._kill(cab)
	check(g.wrecks.size()==2 and is_equal_approx(g.wrecks[1].distance,axle[1]) and g.collect(g.wrecks[0].id),"Cab kill releases both recoverable tanks")
	check(g.ledger.salvage==18 and not g.collect(first),"Only one payment per load")
	g=empty()
	g.wave=10
	g._cursor=g.dispatch().formation.length()
	cab=add(g,"X",35.)
	g._kill(cab)
	g.step(.05)
	check(g.phase=="won" and g.pickups.saved==2 and g.ledger.salvage==36,"Winning shot returns both tanks")
	g=empty()
	var crossing:PackedFloat64Array=g.map.traffic.cuts
	cab=add(g,"X",crossing[1]+4.)
	var waiting:=add(g,"r",crossing[0]-g.map.traffic.STOP)
	g.step(.45)
	check(is_equal_approx(waiting.distance,crossing[0]-g.map.traffic.STOP),"Trailing tank keeps the crossing reserved")
	g.step(2.)
	check(waiting.distance>crossing[0]-g.map.traffic.STOP,"Cross traffic moves after the train")
	g=empty()
	g._cursor=0
	cab=add(g,"X",5.1)
	g._spawn()
	check(g.enemies.size()==1,"Blocked gate even when the tractor is beyond five metres")
	g.step(1.5)
	check(g.enemies.size()>1,"Next arrival after the ladder clears")
	g=empty()
	cab=add(g,"X",20.)
	g._place(Vector2(g.coupling.x,g.coupling.z+1.5),"repeater")
	g._shoot(g.towers[0])
	check(cab.tank_hp==136 and cab.hp==340 and g.enemies.size()==1,"A real shot hits the exposed tank at its axle")
	g.towers[0].cooldown=0.
	g.towers[0].priority="strongest"
	g.towers[0].x=cab.x
	g.towers[0].z=cab.z+1.5
	g._shoot(g.towers[0])
	check(cab.hp==331 and g.enemies.size()==1,"A real shot can hit the cab independently")

func vehicle_rules():
	var g:=empty()
	var h:=add(g,"h",15.)
	g._kill(h)
	var s:=add(g,"s",14.)
	g.step(1.95)
	check(s.hook==h.id and s.tow<0,"Visible hook timer")
	g.step(.25)
	check(s.tow==h.id and g.wrecks[0].value==18,"Original load under tow")
	g._kill(s)
	check(g.collect(h.id) and g.ledger.salvage==18,"Rescue intact")
	g=empty()
	var c:=add(g,"c",14.)
	g._hit({"type":"repeater"},c,roundi(c.hp*.6),false)
	g.step(.02)
	check(c.burrowed,"Auger drills after a hit")
	g=empty()
	add(g,"h",10.)
	var rider:=add(g,"b",8.)
	g.step(2.)
	check(rider.distance>g.enemies[-1].distance and rider.weave>.6,"Runner slips through")
