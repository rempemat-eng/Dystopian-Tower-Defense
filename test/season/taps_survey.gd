extends SceneTree
## Tests the actual two street links, stock debit, escort release and
## stop-line geometry. Does not issue any training or consume save slots.
const Gate=preload("res://test/season/gate.gd")
const Dispatch=preload("res://src/regional/taps/dispatch.gd")
var errors:=0
var checks:=0

func expect(ok:bool,reason:String):
	checks+=1
	if not ok:
		push_error(reason)
		errors+=1

func sockets(g):
	var rules=g.rules
	for grade in 2:
		var truck=g._make_enemy(g.convoy.m,200,grade)
		var seat:float=g.map.distances.back()-rules.BERTH
		g._advance_vehicle(truck,seat+.29)
		expect(is_equal_approx(truck.distance,seat),"Crossed service stop")
		var marks:Array=rules.outlets(g.map,grade)
		for side:float in [-1.,1.]:
			var hose:=Vector2(-.613-.308*side,1.417*side).rotated(truck.angle)
			var center:=Vector2(truck.x,truck.z)
			var coupling:Vector2=marks[int(side>0.)]
			expect((center+hose).distance_to(coupling)<.01,"Coupling misses the pipe")
			expect(not rules.footing_reason(g.map,coupling).is_empty(),"Post hides the socket")
		for i in ceili(1.0/g.TICK):rules.step(g)
		expect(truck.working and truck.link>0. and not rules.charged,"Premature charge")
		if grade==0:
			g.towers.append({"type":"winch","latch":truck.id})
			rules.step(g)
			g.towers.pop_back()
		for i in ceili(3./g.TICK):rules.step(g)
		expect(not truck.working and truck.link==0.,"Hose not retracted")
		expect(rules.charged==(grade==1),"Winch did not cut link, or east side failed")
		g.enemies.clear()
	var leak:={"damage":2}
	rules.leak(g,leak)
	rules.leak(g,leak)
	expect(leak.damage==3 and not rules.charged,"One link must cost one extra water once")
	rules.finish_wave(g)
	expect(not rules.charged and not rules.coupled,"Link outlasted its wave")

func escorts(g):
	var r=g.rules
	var w=Dispatch.rows().back()
	expect(w.formation.count("w")==1 and w.escorts.size()==2,"Finale train manifest")
	var boss=g._make_enemy(g.convoy.w,600,0)
	r.step(g)
	g._cursor=w.escorts.front()
	expect(r.waiting(g,w),"First escort too early")
	boss.stage=1
	r.step(g)
	expect(not r.waiting(g,w),"Lost coupling did not release escorts")
	g._cursor=w.escorts.back()
	expect(r.waiting(g,w),"First coupling released two groups")
	r.clock=w.release[1]
	expect(not r.waiting(g,w),"Escort release needed a kill")
	expect(r.released==2 and not r.waiting(g,w),"Extra hidden escort")
	r.finish_wave(g)
	g.enemies.clear()
	g.challenge=true
	r.commission_cycle(g)
	var trial=g.waves[14]
	expect(trial.has("escorts"),"No convoy in Shift change")
	for dispatch in trial.escorts:
		g._cursor=dispatch
		expect(r.waiting(g,trial),"Challenge convoy not held")
		r.fallen+=1
		expect(not r.waiting(g,trial),"Challenge convoy not released")
		for i in range(dispatch,trial.formation.find(" ",dispatch)):
			expect(trial.grades[i]=="1","Challenge escort on wrong avenue")
	expect(not Dispatch.rows()[14].has("escorts"),"Challenge overwrote campaign")

func _initialize():
	var g=Gate.issue("taps")
	sockets(g)
	escorts(g)
	print("Two taps, one tank · %d checks, %d failed"%[checks,errors])
	quit(1 if errors else 0)
