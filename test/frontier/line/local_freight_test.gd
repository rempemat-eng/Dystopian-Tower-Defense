extends SceneTree
## Run the actual load, movement, flood and visibility callbacks with
## ordinary ten-wave rules. Four-wave commissions share the same jobs.
const Gear=preload("res://test/frontier/line/local_freight.gd")
const Routes=preload("res://test/frontier/relief/order.gd").DESKS
const Game=preload("res://src/game.gd")
var checks:=0
var failed:=0

func expect(result:bool,msg:String):
	checks+=1
	if not result:
		failed+=1
		push_error(msg)

func setup(site:String,mode:=1)->Game:
	var g:Game=Game.new(3,mode) if site=="coast" else Routes[site].make(mode)
	var rules=g.rules
	Gear.apply(g)
	var ready=g.freight
	Gear.apply(g)
	expect(is_same(g.freight,ready) and g.freight!=null and is_same(g.rules,rules),site+" additive jobs")
	expect(g.waves.size()==10,site+" ordinary duty retained")
	return g

func coast():
	var g:=setup("coast")
	var e:=g._make_enemy(g.convoy.n,200)
	e.segment=g.map.equipment.pockets[0].x+1
	g.rules.ticks=g.rules.START
	g.freight.after_move(g)
	expect(e.shielded and not e.get("afloat",false),"A flooded bank lifts shields but does not open a second Tender lane")
	expect(not g.freight.can_target(g,{"type":"repeater"},e) and g.freight.can_target(g,{"type":"capstan"},e) and g.freight.can_target(g,{"type":"mortar"},e),"Coast hull restricts direct targeting")
	g.phase="wave"
	expect(g.rules.pump(g,0),"Open a dry lane")
	g.freight.after_move(g)
	expect(not e.shielded,"The bank pump exposes a Pontoon van")
	g.rules.surge=200
	e.segment=g.map.equipment.pockets[1].x+1
	g.freight.after_move(g)
	expect(e.shielded,"A second flooded pocket raises the shields again")
	e.moored=true
	g.freight.after_move(g)
	expect(not e.shielded,"A moored van cannot raise its shields again")

func dock():
	var g:=setup("dock")
	var e:=g._make_enemy(g.convoy.n,80)
	var other:=g._make_enemy(g.convoy.n,80,1)
	other.distance=g.rules.MID
	e.distance=g.rules.MID
	g.rules.occupant=e.id
	g.freight.after_move(g)
	expect(e.shielded and not other.shielded,"Hull rises on the ferry only")
	e.tied=true
	g.freight.step(g)
	expect(not e.tied and g.rules.held==1.6,"Extra line snubs the ferry")
	g.rules.held=1.
	g.freight.step(g)
	expect(g.rules.held==1.,"No recurring brake")
	e.distance=g.map.merge+Gear.Second.Harbour.LAST_BEND
	g.freight.after_move(g)
	expect(not e.shielded,"The last bend exposes the van")

func canal():
	var g:=setup("canal")
	var e:=g._make_enemy(g.convoy.p,80)
	e.jammed=true
	g.freight.step(g)
	expect(e.waited and not e.has("bolt"),"Pinch cab winds up in a jam")
	e.distance=g.map.traffic.far+1.
	e.jammed=false
	g.freight.step(g)
	expect(e.bolt>2.3 and e.speed>6.7,"Sprint after waiting for a crossing")
	for n in 155:g.freight.step(g)
	expect(e.bolt==0. and e.speed==g.convoy.p.speed,"The cab sprints only once")
	for key in ["canal","mill"]:
		var job:=setup(key)
		var cart:=job._make_enemy(job.convoy.n,74)
		cart.jammed=true
		job.freight.step(job)
		expect(cart.damage==4 and cart.unfolded and not job.freight.can_target(job,{"type":"repeater"},cart),"Folded skins fill once on "+key)
		cart.unfolded=false
		cart.purged=true
		cart.damage=1
		job.freight.step(job)
		expect(cart.damage==1 and not cart.unfolded,"Drained skins stay empty")

func mill():
	var g:=setup("mill")
	var e:=g._make_enemy(g.convoy.l,80)
	e.distance=6.
	e.x=-7.
	var rear:=g._make_enemy(g.convoy.r,80)
	rear.distance=3.
	var other:=g._make_enemy(g.convoy.r,80,1)
	other.distance=4.
	g.freight.step(g)
	expect(not e.rolls and not other.has("cover") and rear.cover>2.9,"One roll to the nearest same-lane follower")
	expect(not g.freight.can_target(g,{"type":"sight"},rear) and g.freight.can_target(g,{"type":"sorter"},rear),"Covered cab can be stripped")
	g.spill={"x":rear.x,"z":rear.z,"radius":4.}
	g.freight.step(g)
	expect(rear.cover==0.,"A wash clears the sheet")

func thaw():
	var g:=setup("thaw")
	var e:=g._make_enemy(g.convoy.n,80)
	e.x=6.
	e.z=-1.
	g.freight.step(g)
	var t:={"type":"repeater","x":1.95,"z":-1.}
	expect(e.speed==7.2 and not g.freight.can_target(g,t,e),"Sled spray masks long Ratchet sightings")
	t.x=2.
	expect(g.freight.can_target(g,t,e),"Up to 4 m remains clear")
	t.x=1.95
	e.jammed=true
	expect(g.freight.can_target(g,t,e),"Braking stops snow spray")
	e.jammed=false
	e.gritted=true
	g.freight.step(g)
	expect(e.speed==3.63 and g.freight.can_target(g,t,e),"Grit ends the sprint even in steam")

func passage(site:String,mode:int):
	var g:=setup(site,mode)
	g.towers.clear()
	var code:={"canal":"pn","mill":"ln"}.get(site,"n") as String
	g.waves.front().formation=code
	g.waves.front().grades="00".left(code.length())
	g.start_wave()
	for i in 6500:
		g.step(g.TICK)
		g.events.clear()
		if g.phase!="wave":break
	expect(g.phase=="build" and g.wave==2 and g.water<g.starting_water(),site+" reaches the depot through real traffic")
	for c in code:expect(g.sightings.get("v:"+g.convoy[c].type,false),site+" discovery "+c)
	expect(not (Game.new(3) if site=="coast" else Routes[site].make()).convoy.has("n"),site+" unlinked manifest unaffected")

func _initialize():
	quit(1)
	for site in Gear.ROSTER:
		for mode in 3:passage(site,mode)
	coast()
	dock()
	canal()
	mill()
	thaw()
	print("Line freight     ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
