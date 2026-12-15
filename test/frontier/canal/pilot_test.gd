extends SceneTree
## Threshold, transfer and salvage tests. A --balance pass plays three full runs.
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
	g._shoot(t)
	var dropped:=2 if branch==1 else 1
	check(e.carts==2-dropped and e.damage==5-dropped*2 and e.armor==8-dropped*4,"Severed cart changes threat once")
	check(not g._valid(t,e) and not g.rules.can_target(g,t,g.convoy.r),"No second pull or Buggy subsidy")
	check(g.wrecks.size()==dropped and g.rules.lifted==dropped,"Physical cart drops")
	for w in g.wrecks:check(w.distance<tr.near-3.09 and w.value==18,"Release on dry ground")
	if branch==0:
		check(e.bank_hold and e.slow>0.,"Slack rope and Last trolley")
		tr.taking=e.id
		e.distance=tr.near-5.8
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
	check(g.rules.wind(g) and not g.rules.wind(g) and g.scrap==value+30,"One capstan recovery with premium")
	check(not g.collect(g._next_id-1) and g.scrap==value+30,"No repeat collection")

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

func balance(route:int):
	var g:=Layout.make()
	var series:=[]
	for i in 5:
		if route>=0:
			if i==0:
				g.build(Layout.PLOTS[1],"gang")
				g.build(Layout.PLOTS[6],"repeater")
			else:
				if i>1:g.upgrade(2,route)
				g.upgrade(1,0)
				if i==1:g.upgrade(2,route)
				g.upgrade(3,0)
				g.build(Layout.PLOTS[2],"mortar")
				g.build(Layout.PLOTS[7],"sight")
		g.start_wave()
		for step in 900:
			g.step(.2)
			if route>=0:
				if g.rules.prize(g):g.rules.wind(g)
				for w in g.wrecks.duplicate():g.collect(w.id)
			g.events.clear()
			if g.phase!="wave":break
		check(g.phase!="wave","No stuck transfer")
		series.append("%d/%d"%[g.water,g.scrap])
		if g.phase!="build":break
	print(["Last trolley","Empty return","Gate only"][route],"    ",series,"    ",g.phase)
	check(g.phase==("won" if route>=0 else "lost"),"Pilot outcome")

func _initialize():
	for branch in [-1,0,1]:test_cart(branch)
	crossing()
	if "--balance" in OS.get_cmdline_user_args():
		for route in [-1,0,1]:balance(route)
	print("Ropewalk · %d checks · %d failed"%[checks,errors])
	quit(int(errors!=0))
