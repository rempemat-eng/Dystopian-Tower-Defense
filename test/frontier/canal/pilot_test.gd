extends SceneTree
## Threshold, transfer, grapple and salvage tests. See balance.gd for full shifts.
const Layout=preload("res://test/frontier/canal/definition.gd")
const Route=preload("res://test/frontier/canal/traffic.gd")
var checks:=0
var errors:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(why)

func test_cart(branch:int):
	var g:=Layout.make()
	var tr=g.map.traffic
	check(g.tower_types().size()==6 and g.tower_types().back()=="gang","Six keys including the trial crew")
	check(not g.build(Layout.PLOTS[6],"gang") and not g.build(Vector2.ZERO,"gang"),"No dormant post on the east bank or rails")
	check(g.build(Layout.PLOTS[1],"gang"),"Staff the near bank")
	check(not g.rules.wind(g),"No call between dispatches")
	var t:=g.towers[1]
	check(not g.legal_site(Vector2(-4.6,6.2),"gang"),"West bank out of reach")
	if branch>=0:
		g.scrap+=200
		check(g.upgrade(2,branch) and g.upgrade(2,branch),"Both steps")
		check(not g.upgrade(2,branch),"No fourth refit")
	g.start_wave()
	var e:=g._make_enemy(g.convoy.t,221)
	e.distance=tr.near-9.
	g._position(e)
	g.rules.step(g)
	check(e.armor==8 and e.carts==2 and e.damage==5,"Two shield carts on one tractor")
	check(g._valid(t,e),"Within cable reach")
	var front:float=e.distance+e.length*.5
	g._shoot(t)
	check(absf(e.distance+e.length*.5-front)<.001,"Cut changes length without advancing bumper")
	var dropped:=2 if branch==1 else 1
	check(e.carts==2-dropped and e.damage==5-dropped*2 and e.armor==8-dropped*4,"Severed cart changes threat once")
	check(not g._valid(t,e) and not g.rules.can_target(g,t,g.convoy.r),"No second pull or Buggy subsidy")
	check(g.wrecks.size()==dropped and g.rules.lifted==dropped,"Physical cart drops")
	var price:int=[23,11,18][branch]
	for w in g.wrecks:check(w.distance<tr.near-3.09 and w.value==price,"Release on dry ground")
	if branch==0:
		check(e.bank_hold and e.slow>0.,"Slack rope and Last trolley")
		tr.taking=e.id
		e.distance=tr.near-Route.HALF_DECK-.157-e.length*.5
		check(tr.barrier(g,e,e.distance+.1)==e.distance and tr.held>2.5,"Near bank brake")
		check(g.wrecks[0].protected,"First heavy cannot destroy the slack cart")
	elif branch==1:
		check(g.wrecks[0].id!=g.wrecks[1].id,"Separate cart claims")
		tr.taking=e.id
		tr.release(g,e)
		check(g.rules.returned==0 and g.wrecks.size()==2,"No return stroke when a cab dies on the approach")
		var first:=g.wrecks[0]
		var original_x:float=first.x
		first.x=t.x-t.range-1.
		tr.fraction=.3
		tr.taking=e.id
		tr.release(g,e)
		check(g.rules.returned==1 and g.wrecks.size()==1,"Empty return takes one cart")
		check(g.wrecks[0].id==first.id,"Choose an in-reach load before another outside cable reach")
		first.x=original_x
	var value:int=g.scrap
	check(g.rules.wind(g) and not g.rules.wind(g) and g.scrap==value+price+12,"One capstan recovery with premium")
	check(not g.collect(g._next_id-1) and g.scrap==value+price+12,"No repeat collection")

func crossing():
	var g:=Layout.make()
	var tr=g.map.traffic
	g.towers.clear()
	g.start_wave()
	var lead:=g._make_enemy(g.convoy.h,317)
	var next:=g._make_enemy(g.convoy.t,211)
	lead.distance=tr.near
	next.distance=tr.near-7.
	tr.taking=lead.id
	g._position(lead)
	g._position(next)
	check(g.rules.wind(g),"Order a crossing hold")
	g._move()
	check(tr.held>3.4 and not tr.order,"Brake engages when loaded")
	for i in 390:
		g._move()
		if tr.fraction>.54:break
	check(absf(lead.z-lerpf(Route.NORTH.y,Route.SOUTH.y,tr.fraction))<.002 and absf(lead.angle)<.001,"No chassis spin through transfer")
	check(next.distance+next.length*.5<tr.near-Route.HALF_DECK,"Queue stays clear while crossing")
	g._kill(lead)
	check(tr.taking<0 and g.wrecks[0].distance>tr.far+Route.HALF_DECK,"Crashed load lands on the bank")
	for i in 120:
		g._move()
		if tr.taking==next.id:break
	check(tr.fraction==0. and tr.taking==next.id,"Board after empty return")
	g.rules.finish_wave(g)
	check(not tr.order and tr.taking<0 and tr.fraction==0. and tr.held==0.,"No carryover between waves")

func dredge():
	for act in ["none","collect","brake","wash","kill"]:
		var g:=Layout.make()
		var tr=g.map.traffic
		g.towers.clear()
		g.start_wave()
		var e:=g._make_enemy(g.convoy.X,1104)
		e.distance=tr.near-11.
		g._position(e)
		var blocker:=g._make_enemy(g.convoy.r,98)
		blocker.distance=tr.near-9.
		g._position(blocker)
		var w:Dictionary=g.rules._load(g,tr.near-6.)
		check(not g.rules.windup(g,e),"No snatching through blockers")
		g._kill(blocker)
		g._move()
		check(e.get("claim",-1)==w.id and e.warning>2.48 and e.velocity==0.,"Warning and hold")
		for i in 149:g._move()
		check(g.wrecks.size()==1,"2.5 s claim")
		match act:
			"collect":check(g.collect(w.id),"Click beats grapple")
			"brake":check(g.rules.wind(g),"Capstan beats grapple")
			"wash":check(g.use_spill(Vector2(e.x,e.z)),"Wash beats grapple")
			"kill":g._kill(e)
		for i in 5:g._move()
		check(g.pickups.stolen==int(act=="none") and e.get("clutched",false)==(act=="none"),"Dredger resolution "+act)
		if act in ["kill","wash"]:
			check(g.collect(w.id),"Intact loose load")
			continue
		if act!="none":continue
		for i in 480:
			g._move()
			if tr.fraction>0.:break
		check(tr.fraction>0.,"Snagged approach load")
		check(g.rules.wind(g),"Single brake still works")
		for i in 208:g._move()
		check(tr.held>0. and tr.fraction<.1,"Dredger respects brake")
		for i in 64:g._move()
		check(tr.fraction==1.,"Fast stroke completes in 1.02 s")

func survey():
	var g:=Layout.make()
	for p in g.rules.FEED:
		check(not g.can_build(p),"Poles are occupied")
	for i in range(1,g.rules.FEED.size()):
		check(not g.can_build(g.rules.FEED[i-1].lerp(g.rules.FEED[i],.5)),"Wire hangs over site")
	for rail in g.rules.FENCES:
		check(not g.can_build(rail[0].lerp(rail[1],.5)),"Fence is occupied")
	for i in range(1,Layout.PLOTS.size()):
		check(g.can_build(Layout.PLOTS[i]),"Surveyed plot %d should stay reachable"%i)

func planes():
	var g:=Layout.make()
	var tr=g.map.traffic
	g.towers.clear()
	g.start_wave()
	var e:=g._make_enemy(g.convoy.k,134)
	var boarded:=false
	for i in 1800:
		g._move()
		if tr.taking>=0:boarded=true
		if not g.enemies:break
	check(not boarded,"Glider avoids table")
	check(g.water==g.starting_water()-1,"Independent Glider route")
	check(tr.reverse_limit(g.map,tr.near)==tr.near,"Winch cannot reverse the deck")
	check(tr.reverse_limit(g.map,tr.far+12.)>tr.far+6.,"Empty throat remains impassable")

func _initialize():
	for branch in [-1,0,1]:test_cart(branch)
	crossing()
	dredge()
	survey()
	planes()
	print("Ropewalk · %d checks · %d failed"%[checks,errors])
	quit(int(errors!=0))
