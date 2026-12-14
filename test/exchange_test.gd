extends SceneTree
const G=preload("res://src/game.gd")
const P=preload("res://src/profile.gd")
var checks:=0
var failed:=0

func check(value:bool,msg:String):
	checks+=1
	if not value:
		failed+=1
		push_error(msg)

func _initialize():
	quit(1)
	_pads()
	_crane()
	_detector()
	_ledger()
	print("Exchange: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))

func _unit(g:G,k:String,d:float)->Dictionary:
	var e:=g._make_enemy(g.convoy[k],999)
	e.distance=d
	g._position(e)
	return e

func _pads():
	var g=G.new(2)
	check(g.map.sites.size()==11 and g.map.distances.back()>58.39*1.5 and g.map.distances.back()<58.39*2.,"Three long causeways on eleven pads")
	check(g.tower_stats("axel",1).is_empty(),"No fallback damage for a missing machine")
	for i in g.map.sites.size():
		var p:Vector2=g.map.sites[i]
		check(g.map.reason(p)=="" and g.rules.snap(g.map,p+Vector2.ONE)==p,"Clear numbered pad and edge snap")
		check(g.can_build(p)==(i>0),"Only the starter pad is occupied")
	check(not g.can_build(Vector2(-15,7)),"No towers on unpiled salt")
	check(g.build(g.map.sites[1]+Vector2(1,0),"axle"),"Place a detector from near the pad")
	var t:Dictionary=g.towers.back()
	check(Vector2(t.x,t.z)==g.map.sites[1] and not g.can_build(g.map.sites[1]),"Anchor at pad centre and reserve")
	check(not g.set_priority(t.id,"last") and not g._target(t),"Arrival sensor has no target selector")
	for i in 2:
		var earlier=G.new(i)
		check(not earlier.build(earlier.map.sites[2],"axle") and earlier.tower_types().size()==5,"Earlier roster unchanged")
	var save:=P._encode(g)
	var resumed:=P._decode(save)
	check(resumed!=null and resumed.towers[1].get("detector",false),"Rehydrate detector")
	save.towers[1].x+=.25
	check(P._decode(save)==null,"No off-pad checkpoints")
	for wave in g.waves:
		var valid:=true
		for ch in wave.formation:
			if ch!=" " and not g.convoy.has(ch):valid=false
		check(valid,"Authored formation resolves in "+wave.name)
	var hard:=G.new(2,2)
	for i in 10:
		check(is_equal_approx(hard.waves[i].scale,g.waves[i].scale*(1.075 if i>=5 else 1.)),"Hardened second half only on Salt Drought")

func _crane():
	var g=G.new(2)
	g.start_wave()
	g._spawn_in=300
	g.towers.clear()
	g._kill(_unit(g,"h",22.))
	var w:Dictionary=g.wrecks[0]
	var thief:=_unit(g,"s",21.)
	g._start_hook(thief,w)
	check(not g.rules.bank(g,w.id) and w.owner==thief.id,"Cannot bank a hooked wreck")
	g._drive(thief)
	thief.hook_time=g.hook_seconds
	g._drive(thief)
	check(w.hooked and not g.rules.bank(g,w.id) and g.ledger.salvage==0,"No lift from an active tow")
	g._kill(thief)
	var worker:=_unit(g,"d",20.9)
	check(g.contested(w),"Crew sees flatbed on approach")
	g.step(G.TICK)
	check(worker.working and not g.rules.bank(g,w.id) and not g.collect(w.id),"No pickup from a welding rig")
	check(g.use_spill(Vector2(worker.x,worker.z)),"Can spend water to release the load")
	g.step(G.TICK)
	check(g.rules.bank(g,w.id) and g.ledger.salvage==42 and g.pickups.saved==1,"A released load banks at full price exactly once")
	g._kill(_unit(g,"h",28.))
	check(not g.rules.bank(g,w.id) and not g.rules.bank(g,g.wrecks[0].id),"One lift per wave, no replay")
	check(g.collect(g.wrecks[0].id) and g.ledger.salvage==60,"Failed lift leaves correct manual value")
	g._finish_wave()
	check(g.rules.tool_status(g)=="ON CALL","Crane is idle between waves")
	g.start_wave()
	check(g.rules.tool_status(g)=="READY","Fresh lift on the next train")

func _detector():
	var g=G.new(2)
	g.build(g.map.sites[1],"axle")
	var t:Dictionary=g.towers.back()
	g.rules.after_move(g)
	var e:=_unit(g,"b",7.)
	e.x=t.x
	e.z=t.z
	e.jammed=true
	for i in 720:g.rules.after_move(g)
	check(t.ticks==1 and e.hp==999,"A stationary queue earns just one count")
	e.x=t.x+8
	g.rules.after_move(g)
	e.x=t.x
	var wing:=_unit(g,"k",6.)
	wing.x=t.x
	wing.z=t.z
	g.rules.after_move(g)
	check(t.ticks==1,"No recount after re-entry, no Glider count")
	var auger:=_unit(g,"c",5.)
	auger.x=t.x
	auger.z=t.z
	auger.burrowed=true
	g.rules.after_move(g)
	check(t.ticks==1,"No buried trigger without Track circuit")
	g.scrap=1000
	check(g.upgrade(t.id,0) and t.ticks==1,"Refit preserves the partial count")
	var truck:=_unit(g,"h",4.)
	truck.x=t.x
	truck.z=t.z
	g.rules.after_move(g)
	check(t.ticks==0 and e.hp==999-t.damage and truck.hp==e.hp,"Heavy closes both treadles and discharges once")
	check(auger.hp==999 and wing.hp==999,"Buried chassis and air untouched")
	check(g.upgrade(t.id) and t.level==3,"Weigh ticket refit")
	var boss:=_unit(g,"X",3.)
	boss.x=t.x
	boss.z=t.z
	boss.armor=4
	g.rules.pulse(g,t,boss.distance)
	check(not boss.armor and boss.hp==999-t.damage,"Four plates stripped before the pulse")
	boss.armor=36
	g.rules.pulse(g,t,boss.distance)
	check(boss.armor==31 and boss.hp==999-t.damage,"Remaining plates absorb one hit normally")
	g.sell(t.id)
	g.build(g.map.sites[1],"axle")
	t=g.towers.back()
	g.upgrade(t.id,1)
	truck.x=t.x+7
	e.x=t.x+7
	g.rules.pulse(g,t,6.)
	check(truck.hp==999-125-2*196-t.damage and e.hp==999-125-2*196,"Echo runs back three metres, never ahead")
	check(auger.hp==999,"Return line alone misses buried targets")
	g.upgrade(t.id)
	g.rules.after_move(g)
	if auger.has("counted"):auger.counted.clear()
	g.rules.after_move(g)
	check(t.ticks==1,"Track circuit registers buried entries")
	g.rules.pulse(g,t,6.)
	check(auger.hp==999-t.damage and wing.hp==999,"Track circuit reaches only ground vehicles")
	g.rules.finish_wave(g)
	check(t.ticks==0,"No stored pulse carried between waves")

func _ledger():
	var g=G.new(2)
	g.start_wave()
	g._spawn_in=300.
	g._kill(_unit(g,"h",30.))
	var e:=_unit(g,"d",29.)
	g.step(2.6)
	check(e.type=="buggy" and g.rules.rebuilds==1 and not g.challenge_met(),"Successful rebuild voids the optional goal")
	g._kill(e)
	g._finish_wave()
	var save:=P._encode(g)
	var resumed:=P._decode(save)
	check(resumed!=null and not resumed.challenge_met(),"Rebuild loss persists through a save")
	save.rules.rebuilds=2
	check(P._decode(save)==null,"Impossible rebuild totals fail closed")
