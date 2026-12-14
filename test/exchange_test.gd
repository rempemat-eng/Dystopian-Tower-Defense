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
	_freight()
	_crossings()
	_interlock()
	_deck_clearance()
	_drought()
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
	check(e.type=="buggy" and g.rules.rebuilds==1 and g.challenge_met(),"First rebuild uses one of two allowances")
	g._kill(e)
	g._finish_wave()
	var save:=P._encode(g)
	var resumed:=P._decode(save)
	check(resumed!=null and resumed.rules.rebuilds==1 and resumed.challenge_met(),"Rebuild count persists through a save")
	resumed.rules.rebuilds=2
	check(resumed.challenge_met(),"Two rebuilds still qualify")
	resumed.rules.rebuilds=3
	check(not resumed.challenge_met(),"Third rebuild loses the star")
	save.rules.rebuilds=2
	check(P._decode(save)==null,"Impossible rebuild totals fail closed")

const Alerts:=preload("res://src/hud_alert.gd")
const Rail:=preload("res://src/rules/rail.gd")

func _yard(mode:=1)->G:
	var g:=G.new(2,mode)
	g.towers.clear()
	g.wave=10
	g.start_wave()
	g._spawn_in=120.
	return g

func _freight():
	var g:=_yard()
	var r:Rail=g.map.traffic
	var alarm:=Alerts.new()
	check(r.centers.size()==3 and r.centers[0]>r.centers[1] and r.centers[1]>r.centers[2],"Northbound freight meets road traffic in reverse order")
	for i in 3:
		var sample:int=g.map.equipment.crossings[i]
		check(g.map.road[sample]==Vector2(0,7-7*i) and r.centers[i]==g.map.distances[sample],"Each stop line uses its own road distance")
	for n in Rail.HEADWAY:
		r.tick(g)
		if n==59:
			alarm.read(g)
			check(alarm.cue=="freight" and alarm.left==3,"Three-second yard warning")
		if n==239:
			alarm.read(g)
			check(alarm.text(g).contains("GATES DOWN"),"Closure replaces the countdown")
		for i in 3:
			var first:=Rail.FIRST+i*Rail.STRIDE
			if n+1 in [first-1,first,first+Rail.CLOSED-1,first+Rail.CLOSED]:
				check(bool(r.down&(1<<i))==(n+1>=first and n+1<first+Rail.CLOSED),"Staggered closure, exact tick boundaries")
	check(not r.down and r.rail_tick==0,"Freight schedule repeats on the tick")
	r.rail_tick=Rail.FIRST
	g._finish_wave()
	check(r.rail_tick==0 and not r.down,"Fresh freight clock after wave and restore")

func _crossings():
	for i in 3:
		var g:=_yard()
		var r:Rail=g.map.traffic
		var stop:=r.centers[i]-Rail.LINE
		r.rail_tick=Rail.FIRST+Rail.STRIDE*i-1
		var lead:=_unit(g,"r",stop-.008)
		var bike:=_unit(g,"b",stop-.012)
		var glider:=_unit(g,"k",stop-.019)
		var bowser:=_unit(g,"h",lead.distance-1.85)
		lead.delay=G.DELAY_LIMIT-.01
		g.step(.5)
		check(lead.distance==stop and bike.distance==stop and glider.distance>stop,"Bikes and drivers share the red light, Gliders do not")
		check(lead.jammed and bowser.jammed and lead.distance-bowser.distance>=G._gap(lead,bowser)-.0001,"A shunt cannot cross a gate or collapse a queue")
		check(lead.delay==G.DELAY_LIMIT and bike.delay>0,"Waiting spends the same finite delay budget")
		g.step(5.)
		check(lead.distance>stop and bike.distance>stop and lead.delay==G.DELAY_LIMIT,"A green light releases both lanes, preserving immunity")
		for code in ["d","s","h"]:
			g=_yard()
			r=g.map.traffic
			r.rail_tick=Rail.FIRST+Rail.STRIDE*i-1
			g._kill(_unit(g,"h",stop+.46))
			var w:Dictionary=g.wrecks.back()
			var e:=_unit(g,code,stop-.08)
			g.step(.3)
			check(e.distance==stop and w.owner<0 and g.wrecks.has(w),"Cannot grab, rebuild or crush through a lowered barrier")
			check(g.rules.bank(g,w.id),"Crane can lift over the barrier before it opens")

func _interlock():
	var g:=_yard()
	var r:Rail=g.map.traffic
	var center:=r.centers[1]
	r.rail_tick=Rail.FIRST+Rail.STRIDE+Rail.APPROACH-1
	g._kill(_unit(g,"h",center+1.3))
	var load:Dictionary=g.wrecks.front()
	var picker:=_unit(g,"s",center)
	g.step(G.TICK)
	var alarm:=Alerts.new()
	alarm.read(g)
	check(picker.hook==load.id and alarm.cue=="hook","Hook countdown takes priority over routine freight")
	g.step(2.15)
	check(picker.tow==load.id and r.hold>0 and not g.rules.bank(g,load.id),"Cab waits for a committed tow, rope ownership intact")
	g.step(1.45)
	check(r.hold>0 and picker.distance>center+2.35,"A trailer still on the rails holds the interlock after the cab clears")
	g.step(1.1)
	check(r.hold==0 and load.distance>center+2.35 and load.value==G.WRECK_BASE,"Freight follows the trailer without stripping a load")
	g._kill(picker)
	check(g.rules.bank(g,load.id),"Killing the Picker releases the tow to the crane")
	# Force a static queue across two crossings to prove that the signal
	# can recover without a tower killing the blocked driver.
	g=_yard()
	r=g.map.traffic
	r.rail_tick=Rail.FIRST+2*Rail.STRIDE+Rail.APPROACH-1
	_unit(g,"h",r.centers[2])
	for j in Rail.CLOSED+1:r.tick(g)
	check(r.retreat and r.down==7,"Interlocked queues cause a signalled retreat")
	for j in Rail.HEADWAY/2:r.tick(g)
	check(not r.down,"The retreat releases all queues before the next slot")

func _drought():
	var g:=_yard(2)
	var r:Rail=g.map.traffic
	var boss:=_unit(g,"X",G.DROUGHT_LINE)
	g.step(G.TICK)
	check(not boss.warning and is_equal_approx(boss.drought_line,r.centers[2]+2.),"Rail jack defers its Drought warning until the first crossing")
	boss.distance=boss.drought_line
	g._position(boss)
	g.step(G.TICK)
	var alert:=Alerts.new()
	alert.read(g)
	check(boss.warning==G.WARNING_SECONDS and alert.cue=="spill" and boss.x>1.9 and boss.x<2.1,"On-screen armor warning just beyond the northern rails")
	check(g.use_spill(Vector2(boss.x,boss.z)) and not boss.has("drought_line"),"Spillway can cancel the yard boss at its signal")

func _deck_clearance():
	for i in 3:
		var g:=_yard()
		var r:Rail=g.map.traffic
		var at:=r.centers[i]
		var bill:=Rail.FIRST+i*Rail.STRIDE+Rail.APPROACH
		r.rail_tick=bill-1
		g._kill(_unit(g,"h",at))
		var first:=g.wrecks[0]
		first.value=G.WRECK_BASE+G.WRECK_STEP
		first.reeling=1
		g._kill(_unit(g,"h",at+3.4))
		var second:Dictionary=g.wrecks.back()
		g.events.clear()
		r.tick(g)
		check(g.wrecks.has(first) and not g.ledger.salvage,"The closing gate leaves the last manual pickup window")
		r.tick(g)
		check(g.events.size()==1 and g.events[0].kind=="salvage" and g.events[0].deck==i,"A single salvage cue records the rail sweep")
		check(g.ledger.salvage==first.value and g.pickups.saved==1 and not g.rules.last_lift and not g.rules.bank(g,first.id),"A deck payment cannot be sold again or consume a crane charge")
		check(g.wrecks==[second] and g.rules.bank(g,second.id),"Outside the freight clearance envelope the load remains available")
		check(g.ledger.salvage==first.value+G.WRECK_CAP and g.pickups.saved==2,"Independent crane payment and rail transfer reconcile")
		g=_yard()
		r=g.map.traffic
		r.rail_tick=bill-1
		g._kill(_unit(g,"h",at+.11))
		var reserved:=g.wrecks[0]
		var worker:=_unit(g,"d",at-1.29)
		g.step(.31)
		check(worker.working and reserved.owner==worker.id and r.hold>0 and not g.ledger.salvage,"A live repair blocks the train and cannot be cashed out")
		check(r.occupied&(1<<i)!=0,"The arm stays retracted under a committed chassis")
		g.step(5.)
		check(not r.hold and r.rail_tick>bill and g.pickups.rebuilt==1 and not g.ledger.salvage,"A completed flatbed job releases the signal and never pays twice")
