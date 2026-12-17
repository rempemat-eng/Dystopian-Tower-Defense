extends SceneTree
## Exercise the actual signed campaign, challenge and infinite boards.
## No player action advances a schedule and an automatic clock only
## advances on simulation ticks, independently of camera or frame rate.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
var checks:=0
var errors:=0

func check(condition:bool,label:String):
	checks+=1
	if not condition:
		errors+=1
		push_error(label)

func tick(g,seconds:float):
	for i in roundi(seconds/g.TICK):g.rules.step(g)

func sweep(contract:int):
	var g=Runs.issue(1,contract)
	var f=g.rules
	var sites:Array=f.rake_sites(g.map)
	var bearing:float=g.fan.angle
	var fixed:bool=contract==1
	check(not g.aim_fan(.15),"No dispatch bearing")
	g.step(4.)
	check(g.fan.angle==bearing and f.next_sweep==f.STROKE,"Fan paused on the build board")
	check(g.start_wave() and not g.aim_fan(.15),"Unattended fan")
	check(g.fan_covers(sites[0],bearing) and not g.fan_covers(sites[1],bearing),"The first bearing faces the high approach")
	tick(g,f.STROKE-f.SWING*.5)
	check((g.fan.angle==bearing)==fixed,"Only the Challenge locks the sweep")
	tick(g,f.SWING*.5)
	check(g.fan_covers(sites[1],g.fan.angle)!=fixed,"The other stroke faces the rail approach")
	check(f.resolve(g,{"machine":"rake"}) and g.dust,"Rake burst leaves chalk outside the fan")
	for cloud in g.dust:
		check(not g.fan_covers(Vector2(cloud.x,cloud.z),g.fan.angle),"The active vent is clear")
	tick(g,f.STROKE)
	g._dust_step()
	check(g.fan.angle==bearing,"Two strokes return to the same bearing")
	for cloud in g.dust:
		check(not g.fan_covers(Vector2(cloud.x,cloud.z),bearing),"A sweep clears old chalk too")
	tick(g,f.STROKE)
	f.finish_wave(g)
	check(g.fan.angle==bearing and f.next_sweep==f.STROKE,"Next dispatch resets the cam")

func table(contract:int):
	var g=Runs.issue(4,contract)
	var t=g.map.traffic
	var r=g.rules
	check(g.start_wave() and not r.wind(g),"No manual brake")
	var e=g._make_enemy(g.convoy.r,150)
	e.distance=t.near
	var load:={"distance":t.near-6.,"value":18}
	r.kill(g,e,load)
	check(load.value==30,"First loose west load shows the capstan bonus")
	load.value=18
	r.kill(g,e,load)
	check(load.value==18,"No duplicate allowance")
	e.distance=t.barrier(g,e,e.distance+1.)
	check(t.fraction>0. and t.taking==e.id and "East" in r.tool_status(g),"Occupied crossing counts down")
	var waiting=g._make_enemy(g.convoy.p,100)
	check(not waiting.get("was_jammed",true),"A fresh cab starts outside a queue")
	var next:float=t.barrier(g,waiting,t.near+1.)
	check(next<t.near,"Next cab waits at the west end")
	for i in ceili(t.LOADED_TIME/g.TICK):e.distance=t.barrier(g,e,e.distance+1.)
	check(e.distance>=t.far and t.fraction==1.,"The table reaches the far bank")
	t.release(g,e)
	g.enemies.clear()
	check("West" in r.tool_status(g),"Empty stroke counts down")
	for i in ceili(t.EMPTY_TIME/g.TICK):t.advance(g)
	check(t.fraction==0. and t.taking<0,"The return stroke frees the deck")

func blinds(contract:int):
	var g=Runs.issue(5,contract)
	var r=g.rules
	check(not r.transfer() and r.open==0 and "Court" in r.tool_status(g),"Returns first, court next")
	check(g.start_wave() and not r.transfer(),"Blinds reject a manual switch")
	tick(g,r.TRANSFER)
	check(r.open==1 and r.lock==r.TRANSFER,"Court opens on schedule")
	tick(g,r.TRANSFER)
	var e=g._make_enemy(g.convoy.f,500,1)
	e.x=0.
	e.z=-9.14
	r.step(g)
	check(e.armor==4 and r.turns==1,"Felt press can still take four layers under the closed blind")
	tick(g,r.TRANSFER*2.)
	check(r.turns==1 and r.open==0,"A second pass cannot add another wrap")
	tick(g,r.TRANSFER)
	r.finish_wave(g)
	check(r.open==0 and r.lock==r.TRANSFER,"Blinds reset before a new wave")

func vents(contract:int):
	var g=Runs.issue(7,contract)
	var r=g.rules
	check(not r.divert(g) and r.hot==0 and r.lock==r.CHANGE,"North vent first")
	check(g.start_wave() and not r.divert(g),"Vents reject manual switching")
	var e=g._make_enemy(g.convoy.r,120)
	e.x=5.
	e.z=-6.
	var cold:float=e.speed
	r.step(g)
	check(is_equal_approx(e.speed,cold*r.THRUST),"Steam accelerates ordinary cabs")
	tick(g,r.RUN)
	check(is_equal_approx(e.speed,cold),"Burst expires even inside a live plume")
	tick(g,r.CHANGE-r.RUN-g.TICK)
	check(r.hot==1 and r.lock==r.CHANGE,"Vents alternate")
	e.x=-5.
	e.z=4.
	r.step(g)
	check(e.speed>cold,"One burst on the other bend")
	e.rinse=1.
	r.step(g)
	check(is_equal_approx(e.speed,cold),"Rinsing immediately cuts the sprint")
	var van=g._make_enemy(g.convoy.v,120)
	van.distance=g.map.distances[g.map.equipment.service_stops[0]]
	tick(g,r.PURGE)
	check(r.surge>6.3 and r.purges==1 and "Both" in r.tool_status(g),"Service van opens both vents")
	tick(g,6.5)
	check(r.surge==0. and r.purges==1,"Purge expires while the schedule keeps moving")
	r.finish_wave(g)
	check(r.hot==0 and r.lock==r.CHANGE and not r.thaw,"Repeatable dispatch start")

func _initialize():
	for contract in 3:
		sweep(contract)
		table(contract)
		blinds(contract)
		vents(contract)
	print("Automatic tools: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))
