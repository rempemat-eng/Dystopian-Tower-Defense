extends SceneTree
const Order=preload("res://test/frontier/relief/order.gd")
const Duty=Order.Duty
const Game=preload("res://src/game.gd")
const DECK=preload("res://test/frontier/dock/rules.gd")
var failed:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func books(site:String):
	var old:Game=Order.DESKS[site].make()
	var crew:String=Duty.LEGEND[site][0]
	var issuer:Array=Order.PLAN[site].duplicate(true)
	var factor:=0.
	for mode in 3:
		var receipt:=Order.new(site,mode,mode%2)
		var g:Game=receipt.g
		check(g.waves.size()==4 and g.rules==g.map.rules and g.mode==mode,"Separate four-call dispatch book")
		check(g.reserve_id==old.reserve_id and g.map.road==old.map.road and g.map.lower==old.map.lower,"Route and resource intact")
		check(g.waves[0].scale>factor,"Increasing local pressure")
		factor=g.waves[0].scale
		check(g.tower_types().size()==6 and g.tower_types()[5]==crew,"Sixth slot holds the relief crew")
		check(g.convoy.n.type==Duty.EXTRA[crew],"Matching intruder")
		if crew=="decant":
			var body:=Vector2(1.52,.78)
			# The cart's swept diagonal fits its road reservation. The
			# extra 12 cm in Game._gap belongs to the adjoining bumper.
			check(g.convoy.n.length>=body.length(),"Keep room for both slings around the return")
			check(Game._gap(g.convoy.n,g.convoy.h)>=(body.x+g.convoy.h.length)*.5+.259,"Extra turning clearance behind Bowser")
		var seen:={}
		for row in g.waves:
			check(not seen.has(row.name) and row.formation.contains("n"),"Unique dispatch with local opponent")
			seen[row.name]=true
			if site in ["dock","mill"]:check(row.grades.length()==row.formation.length(),"Matching approach ledger")
			for i in row.formation.length():
				var ch:String=row.formation[i]
				if ch==" ":continue
				if not g.convoy.has(ch):check(false,"Missing letter "+site+" "+ch)
				if site=="dock":check((row.grades[i]=="0")==(ch in ["n","l","w"]),"Ferry clearance")
		var signature:String={"mill":"f","canal":"X","dock":"w","thaw":"B"}[site]
		check(g.waves.back().formation.contains(signature),"Machine closes book")
		g.scrap=g.tower_spec(crew).cost
		receipt.buy()
		check(g.scrap==0 and g.tower_at(2).type==crew,"Purchase for marked price")
		var t:=g.tower_at(2)
		g.scrap=t.upgrade_cost-1
		check(not g.upgrade(2,0),"No unpaid fitting")
		g.scrap=9999
		receipt.buy()
		check(t.level==3 and t.branch==mode%2 and t.upgrade_cost==0 and not g.upgrade(2,0),"One complete fitting path")
		var before:=g.scrap
		var bill:int=g.tower_spec(crew).cost+g.tower_stats(crew,1).upgrade_cost+g.tower_stats(crew,2,t.branch).upgrade_cost
		check(g.sell(2) and g.scrap==before+floori(bill*.65) and not g.sell(2),"Refund once")
		g.rules.served=6
		check(not g.rules.challenge_met(g),"Below target")
		g.rules.served+=1
		check(g.rules.challenge_met(g),"Service target at seven")
	check(old.waves.size()==10 and not old.convoy.has("n") and not crew in old.tower_types(),"Duty remains detached")
	check(issuer==Order.PLAN[site],"Read-only order book")

func setup(site:String,branch:int)->Game:
	var order:=Order.new(site,1,branch)
	var g:Game=order.g
	g.scrap=9999
	order.buy()
	g.start_wave()
	return g

func van(g:Game,t:Dictionary,letter:="n",delta:=0.)->Dictionary:
	var e:=g._make_enemy(g.convoy[letter],100)
	e.x=t.x+delta
	e.z=t.z+.71
	e.distance=26.+delta
	return e

func stroke(g:Game,t:Dictionary,primary:Dictionary,amount:int):
	var before:=g.scrap
	var total:int=g.rules.served
	var sales:int=g.ledger.salvage
	var coins:=amount if t.branch==1 else 0
	check(g._valid(t,primary),"Job in range "+t.type)
	g.rules.fire(g,t,primary)
	var served:int=g.rules.served
	check(served>total and not g._valid(t,primary),"One service per cab")
	g.rules.fire(g,t,primary)
	check(g.rules.served==served and g.scrap==before+coins and t.salvage==coins and g.ledger.salvage==sales+coins,"No double collection")
	var ordinary:=van(g,t,"r",.1)
	check(not g._valid(t,ordinary),"Wrong tool for a Runner")
	var remote:=van(g,t,"n",10.)
	check(not g._valid(t,remote),"Do not reach beyond the survey")
	g.rules.fire(g,t,remote)
	check(g.rules.served==served and g.scrap==before+coins,"No phantom payment")

func desert(branch:int):
	var g:=setup("canal",branch)
	var t:=g.tower_at(2)
	var a:=van(g,t)
	var b:=van(g,t,"n",2.)
	var c:=van(g,t,"n",3.)
	var heavy:=van(g,t,"h",1.)
	var tank:int=heavy.damage
	check(a.damage==2 and b.damage==2,"Unloaded skins take two")
	a.jammed=true
	for tick in 8:g.rules.step(g)
	check(a.damage==4 and b.damage==2 and a.unfolded,"One unfolded spare skin per stop")
	check(not g.rules.can_target(g,g.tower_at(1),a) and g.rules.can_target(g,{"type":"sight"},a),"Raised skins screen Ratchets only")
	stroke(g,t,a,6)
	check(g.rules.can_target(g,g.tower_at(1),a),"Clear shot after bleeding")
	g.rules.step(g)
	check(a.damage==1 and a.purged and not a.unfolded,"Cannot refill under load")
	check(b.purged==(branch==0) and not c.purged,"Twin yoke takes one extra")
	if branch==1:
		check(heavy.damage==tank-1,"Cross feed")
		g.rules.fire(g,t,b)
		check(heavy.damage==tank-1,"Cannot drain a Bowser twice")
	else:check(heavy.damage==tank,"No free cross feed")
	var mill:=setup("mill",branch)
	var scale:=mill.tower_at(2)
	scale.z=-6.08
	var skin:=van(mill,scale)
	skin.z=-3.18
	# A closed sorting blind must block even a second yoke.
	mill.rules.open=1
	check(not mill.rules.can_target(mill,scale,skin),"Blinds block the scale")
	mill.rules.open=0
	check(mill.rules.can_target(mill,scale,skin),"Opening restores access")

func snow_track(branch:int):
	var g:=setup("thaw",branch)
	var t:=g.tower_at(2)
	var rapid:=g.tower_at(1)
	var sight:=g.tower_at(4)
	var spot:=Vector2(6.,-9.25)
	t.x=spot.x
	t.z=spot.y+2.
	rapid.x=spot.x
	rapid.z=spot.y+4.
	sight.x=rapid.x
	sight.z=rapid.z+.7
	var sled:=van(g,t)
	sled.x=spot.x
	sled.z=spot.y
	g.rules.hot=1
	check(g.rules.throwing_snow(g,sled),"Live skis throw a plume on a clear road")
	check(g._valid(rapid,sled),"Four metres still allows a shot")
	rapid.z+=.0001
	check(not g._valid(rapid,sled),"No tracking through thrown snow beyond four metres")
	check(g._valid(sight,sled),"Long sight can track across thrown snow")
	sled.jammed=true
	check(g._valid(rapid,sled) and not g.rules.throwing_snow(g,sled),"A jam settles loose snow")
	sled.jammed=false
	sled.velocity=2.5
	check(g._valid(rapid,sled) and not g.rules.throwing_snow(g,sled),"Braking behind a wreck settles loose snow")
	sled.velocity=sled.speed
	check(not g._valid(rapid,sled),"Skis throw snow after the hold ends")
	g.spill={"x":spot.x,"z":spot.y,"radius":1.}
	check(g._valid(rapid,sled) and not g.rules.throwing_snow(g,sled),"Spillway washes down the powder")
	g.spill.clear()
	check(not g._valid(rapid,sled),"Dry lane restores the trail")
	g.rules.fire(g,t,sled)
	check(sled.gritted and g._valid(rapid,sled) and not g.rules.throwing_snow(g,sled),"Permanent clear shot after gritting")
	sled.rinse=0.
	g.rules.hot=0
	check(not g._valid(rapid,sled) and not g._valid(sight,sled),"The cleats do not clear an entire pond")
	g.rules.hot=1
	check(g._valid(rapid,sled) and not g._valid(t,sled),"Steam lifted and no second treatment")

func ice(branch:int):
	var g:=setup("thaw",branch)
	var t:=g.tower_at(2)
	t.x=5.
	t.z=-8.
	var sled:=van(g,t)
	var rear:=van(g,t,"v",-2.3)
	var front:=van(g,t,"v",1.)
	g.rules.step(g)
	check(g.rules.fogged(sled) and sled.speed==7.2 and not g.rules.obscured(g,t,sled),"Steam accelerates a bare sled")
	g.rules.divert(g)
	g.rules.step(g)
	check(sled.speed==Duty.NEW.grit.speed,"Steam diversion stops the sprint")
	g.rules.surge=.6
	g.rules.step(g)
	check(sled.speed==7.2,"Both returns vent")
	stroke(g,t,sled,5)
	check(not g.rules.fogged(sled) and sled.gritted and sled.speed==3.63,"Cleated brake through steam")
	if branch==0:check(rear.drag<1. and front.drag==1.,"Chute catches only following traffic")
	else:check(rear.rinse==2. and front.rinse==2. and rear.drag==1.,"Hot sand clears neighbours")
	sled.rinse=0.
	g.rules.step(g)
	check(sled.speed==3.63,"Skis cannot refit after steam returns")

func lift(branch:int):
	var g:=setup("dock",branch)
	var t:=g.tower_at(2)
	var hull:=van(g,t)
	var passenger:=van(g,t,"n",1.)
	passenger.grade=1
	var direct:=g.tower_at(1)
	hull.distance=DECK.MID-.01
	g.rules.after_move(g)
	check(g.rules.can_target(g,direct,hull),"No cover ahead of the cradle")
	g.rules.occupant=hull.id
	hull.distance=DECK.MID
	g.rules.after_move(g)
	check(hull.shielded and not passenger.shielded and not g.rules.can_target(g,direct,hull),"Only lift occupants raise armour")
	check(g.rules.can_target(g,{"type":"mortar"},hull),"Arcing shot into a hull")
	stroke(g,t,hull,7)
	g.rules.step(g)
	check(not hull.shielded and hull.moored and g.rules.can_target(g,direct,hull),"A moored van stays open")
	if branch==0:
		check(g.rules.held>1.55 and hull.damage==3,"Twin bitts")
		for i in 120:g.rules.step(g)
		check(g.rules.held==0. and g.rules.fraction>0.,"Automatic brake releases")
	else:check(g.rules.held==0. and hull.damage==2,"Unload without automatic brake")
	passenger.grade=0
	passenger.distance=g.map.merge
	g.rules.after_move(g)
	check(passenger.shielded,"Cover stays through merge")
	passenger.distance=g.map.merge+Duty.Harbour.LAST_BEND
	g.rules.after_move(g)
	check(not passenger.shielded,"Cover ends at last bend")

func _initialize():
	for site in Order.PLAN:books(site)
	for branch in 2:
		desert(branch)
		ice(branch)
		snow_track(branch)
		lift(branch)
	print("Second call: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
