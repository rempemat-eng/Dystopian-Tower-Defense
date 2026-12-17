extends SceneTree
## Exercise live tide transitions and actual convoy movement, independently
## of the route tutorial, artwork and scripted purchases.
const Game=preload("res://src/game.gd")
const STOP=3
var checks:=0
var failures:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func train() -> Game:
	var g:=Game.new(STOP)
	g.start_wave()
	g.towers.clear()
	g._spawn_in=999.
	return g

func car(g:Game,key:String,distance:float) -> Dictionary:
	var unit:Dictionary=g.convoy[key]
	var e:=g._make_enemy(unit,unit.hp)
	e.distance=distance
	g._position(e)
	return e

func _clock():
	var g:=train()
	var warnings:=[]
	var aligned:=true
	# Predict absolute open and close times in seconds, across two wraps.
	for tick in range(1,5461):
		g._move()
		for e in g.events:
			if e.kind=="tide": warnings.append([tick,e.value])
		g.events.clear()
		for i in 3:
			var wet:=false
			for lap in 3:
				var onset:=(6+i*12+lap*36)*60
				if tick>=onset and tick<onset+16*60: wet=true
			if g.rules.flooded(i)!=wet:aligned=false
	check(aligned,"First flood at 6 s, then every 12 s for 16 s, wrapping all three pockets")
	check(warnings==[[180,0],[900,1],[1620,2],[2340,0],[3060,1],[3780,2],[4500,0],[5220,1]],
		"Exactly one three-second warning for each scheduled opening")
	check(g.rules.ticks==5460 and g.rules.wait(2)==660,"Next tide remains on the simulation clock")
	var fresh:=train()
	check(fresh.rules.ticks==0 and fresh.rules.levels==[0.,0.,0.],"Fresh route has an independent tide")

func _construction():
	var g:=Game.new(STOP)
	check(not g.rules.pump(g,0) and g.rules.pumped<0,"Pump unavailable during construction")
	for i in 3:
		var zone:Vector2i=g.map.equipment.pockets[i]
		var side:float=g.map.equipment.sides[i]
		var dry:=false
		var sealed:=true
		for j in range(zone.x+3,zone.y-3,4):
			var p:=g.map.road[j]
			var normal:=g.map.road[j-1].direction_to(g.map.road[j+1]).orthogonal()*side
			if g.map.buildable(p+normal*2.48):sealed=false
			if g.can_build(p-normal*2.48):dry=true
		check(sealed and dry,"Pocket %d protects the storm channel without sealing the opposite verge"%(i+1))
		check(g.rules.nearest(g,g.map.road[g.map.equipment.bank_stations[i]])==i,"Pump station selects pocket %d"%(i+1))
	check(g.rules.nearest(g,Vector2(90,90))==-1,"No pump target away from a pocket")
	check(g.can_build(g.map.sites[2]),"The tutorial's marked bend accepts a new tower")

func _pump():
	var g:=train()
	g.water=1
	g.rules.ticks=1081
	check(g.rules.flooded(0) and g.rules.flooded(1),"Tide overlaps adjacent banks for four seconds")
	check(not g.rules.pump(g,-1) and not g.rules.pump(g,3),"Invalid pump targets never cost a charge")
	check(g.rules.pump(g,1) and not g.rules.flooded(1) and g.rules.flooded(0),
		"Only the requested pocket drains")
	check(g.water==1 and g.charged and g.rules.left==960,"Pump preserves the last water and the Spillway")
	check(not g.rules.pump(g,0) and g.rules.pumped==1,"No redirecting a running pump")
	var pumps:=g.events.filter(func(event):return event.kind=="pump")
	check(pumps.size()==1 and pumps[0].value==1,"Only one pump activation cue")
	for i in 959:g._move()
	check(g.rules.left==1 and not g.rules.flooded(1),"The last protected tick remains dry")
	g._move()
	check(g.rules.left==0 and not g.rules.pump(g,2),"An expired pump stays spent")
	g._finish_wave()
	check(g.rules.ticks==0 and g.rules.left==0 and g.rules.pumped<0 and g.rules.surge==0 and g.rules.levels==[0.,0.,0.],
		"Wave cleanup clears all tide state")
	check(g.start_wave() and g.rules.pump(g,2),"One fresh charge next wave")

func _crossing(index:int):
	var g:=train()
	g.rules.ticks=400+720*index
	var bank:Vector2i=g.map.equipment.pockets[index]
	var mouth:=g.map.distances[bank.x]+1.7
	g._kill(car(g,"h",mouth+1.19))
	var wreck:=g.wrecks.front() as Dictionary
	var blocker:=car(g,"r",mouth+1.91)
	var tender:=car(g,"t",mouth)
	Game._slow(blocker,.32,6.)
	var start_cash:=g.scrap
	for i in 3:g._move()
	check(tender.afloat and tender.bank==index and tender.weave*g.map.equipment.sides[index]>0. and absf(tender.weave)<.4,
		"Tender takes the flooded side of pocket %d"%(index+1))
	check(is_equal_approx(tender.velocity,tender.get("water_speed",tender.speed)),"A road wreck cannot slow a floating Tender")
	for i in 60:g._move()
	check(tender.distance>blocker.distance and tender.distance>wreck.distance,"Afloat Tender overtakes actual traffic")
	check(wreck.passed.is_empty() and wreck.value==Game.WRECK_BASE and g.pickups.crushed==0 and g.scrap==start_cash,
		"No road crossing bonus, theft, value loss or income on water")
	for i in 90:g._move()
	check(not tender.afloat and tender.weave==0 and tender.distance-blocker.distance>=Game._gap(tender,blocker)-.001,
		"Returns to the road after clearing the slower vehicle")
	check(g.collect(wreck.id) and not g.collect(wreck.id) and g.scrap==start_cash+Game.WRECK_BASE,
		"One unaltered salvage payout")

func _eligibility():
	var g:=train()
	g.rules.ticks=600
	var tender:=car(g,"t",g.map.distances[44])
	g._move()
	check(not tender.afloat,"Clear road keeps the Tender on wheels")
	g=train()
	g.rules.ticks=600
	var edge:=g.map.distances[g.map.equipment.pockets[0].y]
	var bumper:=car(g,"r",edge-.76)
	tender=car(g,"t",edge-2.64)
	Game._slow(bumper,.35,4.)
	for i in 15:g._move()
	check(tender.jammed and not tender.afloat,"No launch with less than three metres left to pass")
	g=train()
	g.wave=6
	var bike:=car(g,"b",g.map.distances[44])
	bike.weave=g.map.shoulder
	g.rules.ticks=600
	check(is_equal_approx(g._drive(bike),bike.speed),"High water suppresses shoulder sprints")
	g.rules.pump(g,0)
	check(is_equal_approx(g._drive(bike),bike.speed*Game.SHOULDER_SPEED),"Draining restores the Runner sprint")

func _tow(pump:bool):
	var g:=train()
	var start:=g.map.distances[g.map.equipment.pockets[0].x]+4.6
	g._kill(car(g,"h",start+.8))
	var w:Dictionary=g.wrecks[0]
	var picker:=car(g,"s",start)
	for i in 188:g._move()
	var trailer:float=g.map.traffic.TRAILER
	check(picker.tow==w.id and w.owner==picker.id and absf(picker.distance-w.distance-trailer)<.01,
		"Picker hooks and reels the wreck into its normal trailing position")
	var blocker:=car(g,"r",picker.distance-4.16)
	Game._slow(blocker,picker.velocity/blocker.speed,10.)
	var tender:=car(g,"t",blocker.distance-Game._gap(blocker,g.convoy.t))
	g.rules.ticks=460
	for i in 210:
		g._move()
		if tender.afloat and picker.distance-tender.distance<2.7:break
	var safe:=Game._gap(picker,tender)+trailer
	check(tender.afloat and picker.distance-tender.distance<safe and tender.distance>blocker.distance,
		"Tender draws alongside the occupied trailer")
	g._kill(blocker)
	if pump:check(g.rules.pump(g,0),"Pump the occupied channel")
	else:g.rules.ticks=1319
	var stranded:float=tender.distance
	var safe_merge:=true
	var towed:=true
	for i in 150:
		var old_gap:float=picker.distance-tender.distance
		var old_load:float=w.distance
		g._move()
		if not is_equal_approx(picker.distance-w.distance,trailer) or w.distance<old_load or w.owner!=picker.id:towed=false
		if old_gap<safe and not tender.afloat:safe_merge=false
		if not tender.afloat:break
	check(safe_merge and not tender.afloat and tender.distance-stranded<=tender.speed*Game.TICK+.001,
		"Yield until the trailer clears on "+("pumping" if pump else "natural ebb"))
	check(towed and g.wrecks.size()==1 and w.hooked and not g.collect(w.id),"Motion and ownership stay with the tow")
	g._kill(picker)
	check(w.owner==-1 and not w.hooked and g.collect(w.id) and not g.collect(w.id),"Killing the Picker releases exactly one load")

func _queue():
	var g:=train()
	g.water=90
	var origin:=g.map.distances[29]
	var head:=car(g,"h",origin+8.1)
	Game._slow(head,.001,30.)
	var tail:=head
	for key in ["r","t","r","t","t"]:
		tail=car(g,key,tail.distance-Game._gap(tail,g.convoy[key]))
	g.rules.ticks=1229
	var ordered:=true
	var blocked:=false
	var multi:=false
	var once:=true
	var launched:={}
	var left:={}
	var previous:={}
	var floating:={}
	var cues:=0
	var capped:=false
	for step in 4100:
		g._move()
		var leaders:=[{},{}]
		var count:=0
		var ids:={}
		for e in g.enemies:
			if ids.has(e.id) or left.has(e.id):once=false
			ids[e.id]=true
			if e.distance<previous.get(e.id,-1.)-.0001 or e.delay>Game.DELAY_LIMIT+.0001:ordered=false
			previous[e.id]=e.distance
			if e.delay>=Game.DELAY_LIMIT-.001:capped=true
			var lane:=int(e.get("afloat",false))
			if lane:
				if not floating.get(e.id,false):
					var visit:=Vector2i(e.id,e.bank)
					if launched.has(visit):once=false
					launched[visit]=true
				count+=1
				if not g.rules.flooded(e.bank):blocked=true
			floating[e.id]=lane==1
			var lead:Dictionary=leaders[lane]
			if lead and lead.distance-e.distance<Game._gap(e,lead)-.001:ordered=false
			leaders[lane]=e
		if count>=2:multi=true
		for id in previous:
			if not ids.has(id):left[id]=true
		for event in g.events:
			if event.kind=="launch_boat":cues+=1
		g.events.clear()
		if g.enemies.is_empty():break
	check(multi and blocked,"Several Tenders use one shoulder before the ebb")
	check(ordered and once and cues==launched.size(),"No overlap, duplicate launches, reverse moves or duplicate IDs")
	check(capped and g.enemies.is_empty() and left.size()==6,"Delay cap releases the convoy and every chassis exits")
	check(g.rules.escaped==3 and not g.rules.challenge_met(g),"Exactly three escaped Tenders count against the objective")

func _surge():
	for cancel in [true,false]:
		var g:=train()
		var tug:=car(g,"X",g.map.distances[48])
		var target:=Vector2(tug.x,tug.z)
		g._move()
		check(tug.machine=="tug" and tug.warning>0 and g.rules.surge==0,"Gate tug telegraphs before flooding")
		if cancel:
			check(g.use_spill(target) and tug.warning==0,"A well-aimed spill interrupts the winch")
			for i in 180:g.step(Game.TICK)
			check(g.rules.surge==0 and g.water==20 and not g.charged,"No surge or second cost after interruption")
		else:
			check(g.rules.pump(g,2),"Reserve one dry bank before the surge")
			for i in 150:g._move()
			check(g.rules.surge==600 and g.rules.flooded(0) and g.rules.flooded(1) and not g.rules.flooded(2),
				"Surge floods the entire unprotected coast for ten seconds")
			check(g.use_spill(target) and g.rules.surge==600,"A late spill cannot close gates already open")
			for i in 600:g._move()
			check(g.rules.surge==0 and g.rules.flooded(0) and not g.rules.flooded(1),"Ebb restores the underlying schedule")

# Same plan coordinates, different chainages. A defender can cover both,
# whereas a vehicle must stay on its own surface to brake, hook or ram.
func _viaduct():
	var g:=train()
	var deck:=g.map.distances[317]
	var bed:=g.map.distances[120]
	var upper:=car(g,"r",deck)
	var lower:=car(g,"r",bed)
	var point:=Vector2(lower.x,lower.z)
	check(Vector2(upper.x,upper.z).distance_to(point)<.5 and upper.height>2.4 and lower.height==0.,
		"Separate elevations coincide over the flood bank")
	check(g.rules.pocket(g,upper)==-1 and g.rules.pocket(g,lower)==1,
		"Only the underpass carries an amphibious shoulder")
	check(g.build(g.map.sites[6],"repeater"),"Build a Ratchet above the sluice")
	var tower:Dictionary=g.towers.back()
	check(g._target(tower)==upper and g.set_priority(tower.id,"last") and g._target(tower)==lower,
		"Same Ratchet sees both levels and follows route progress")
	g.rules.ticks=1100
	check(g.rules.flooded(1) and g.rules.pump(g,g.rules.nearest(g,point)) and not g.rules.flooded(1),
		"Pump at the viaduct drains the second bank")
	check(g.use_spill(point,0.) and g._wet(lower) and not g._wet(upper),
		"Ground water cannot wash a truck on the raised span")
	upper.delay=Game.DELAY_LIMIT-.001
	for i in 12:g._move()
	check(not upper.jammed and not lower.jammed and upper.delay>=Game.DELAY_LIMIT-.002 and lower.delay>0.,
		"Queue order and braking budget do not reset on a second pass")

	for over in [true,false]:
		g=train()
		var crossing:=deck if over else bed
		var other:=bed if over else deck
		g._kill(car(g,"h",crossing))
		var wreck:Dictionary=g.wrecks[0]
		var picker:=car(g,"s",other-1.)
		for i in 36:g._move()
		check(picker.hook<0 and picker.tow<0 and not picker.jammed and wreck.value==Game.WRECK_BASE,
			"Picker passes a wreck on the other level without a claim or salvage bonus")
		g._kill(picker)
		var bowser:=car(g,"h",other-.104)
		for i in 12:g._move()
		check(g.wrecks.size()==1 and g.pickups.crushed==0,"Opposite Bowser leaves the wreck in place")
		g._kill(bowser)
		picker=car(g,"s",crossing-1.)
		for i in 212:g._move()
		check(picker.tow==wreck.id and wreck.hooked and wreck.height==(2.48 if over else 0.),
			"Oncoming Picker on its own road hooks and tows at the correct height")
		bowser=car(g,"h",other-.1)
		g.enemies.sort_custom(g._ahead)
		for i in 12:g._move()
		check(not picker.pushing and not bowser.jammed and not picker.jammed and wreck.hooked,
			"No shunting or broken tow across the span")
		check(g.use_spill(point,0.) and wreck.hooked==over,
			"Spill rescues only an underpass tow")
		g._kill(picker)
		check(not wreck.hooked and g.collect(wreck.id) and not g.collect(wreck.id),
			"Rescue pays once on either surface")

func _ramp():
	var g:=train()
	var west:=g.map.distances[270]+.76
	g._kill(car(g,"h",west))
	var picker:=car(g,"s",west-1.)
	picker.delay=Game.DELAY_LIMIT-.25
	var wreck:Dictionary=g.wrecks.front()
	var climbed:=false
	var descended:=false
	var ok:=true
	var max_started:=false
	for i in 1770:
		if g.enemies.is_empty():break
		g._move()
		if picker.tow<0:continue
		if picker.height>1.75 and wreck.height<picker.height-.265: climbed=true
		if picker.height<wreck.height-.265 and wreck.height>1.2: descended=true
		if picker.delay>=Game.DELAY_LIMIT:max_started=true
		if max_started and picker.delay<Game.DELAY_LIMIT:ok=false
		if wreck.height!=g.rules.elevation(g.map,wreck.distance):ok=false
	check(ok and climbed and descended and max_started,"Trailer follows its own chainage up both joints and down to the depot")
	check(g.pickups.stolen==1 and not g.wrecks,"Elevated tow exits once with its load")

func _contracts():
	var relief:=Game.new(STOP,0)
	var standard:=Game.new(STOP,1)
	var drought:=Game.new(STOP,2)
	var stock:Dictionary=standard.map.equipment
	var boost:=roundi((stock.late_hp-1.)*100.)
	check(stock.late_from==6 and stock.hard_rule.contains("+%d%% HP W6+"%boost),"Works register states the Drought increase and first affected train")
	check("+2 Tenders" in stock.hard_rule,"The extra escort is disclosed on the Drought card")
	for i in 10:
		var formation:String=standard.waves[i].formation
		check(relief.waves[i].formation==formation,"Only Drought changes the sailing order")
		var escort:=formation.find("h")
		if escort>=0:formation=formation.insert(escort+1,"h")
		if i==9:
			check("Xt" in formation,"A Tender follows the Gate tug on every mode")
			formation=formation.insert(formation.find("X")+1,"tt")
		check(formation==drought.waves[i].formation,"Drought adds two Tenders only behind the final tug")
		var base:float=standard.waves[i].scale
		var pressure:float=lerpf(stock.relief,stock.relief_end,clampf(float(i-5)/4.,0.,1.))*.01
		check(is_equal_approx(relief.waves[i].scale/base,pressure),"Relief rises over the last four trains")
		check(is_equal_approx(drought.waves[i].scale/base,1. if i<5 else stock.late_hp),"Drought escort change starts at the sixth train")
		check(standard.waves[i].scale==standard.map.waves[i].scale,"Opening one contract never modifies the next")

func run():
	_contracts()
	_clock()
	_construction()
	_pump()
	for i in 3:_crossing(i)
	_eligibility()
	_tow(true)
	_tow(false)
	_queue()
	_surge()
	_viaduct()
	_ramp()
	print("Tidal simulation: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
