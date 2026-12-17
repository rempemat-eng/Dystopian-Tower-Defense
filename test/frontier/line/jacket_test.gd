extends SceneTree
## Exercise actual dispatch flags, spawn and hit handling. Hold the resulting
## cab stationary so a pair of shells lands on the same point in both runs.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
var checks:=0
var errors:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(why)

func arrive(g,code:String)->Dictionary:
	g.enemies.clear()
	g._cursor=g.dispatch().formation.find(code)
	g._spawn_in=0.
	g._spawn()
	var e:Dictionary=g.enemies[0]
	e.x=2.
	e.z=0.
	e.height=0.
	e.velocity=0.
	e.max_hp=400
	e.hp=400
	return e

func issue(g,job:String)->Dictionary:
	g._place(Vector2.ZERO,job)
	return g.towers.back()

func dispatches():
	for stop in 8:
		var g=Runs.issue(stop,0)
		for i in g.waves.size():
			g.wave=i+1
			var tag:="%s wave %d "%[g.map.id,g.wave]
			var w:Dictionary=g.dispatch()
			var tank:bool=i>=11
			var rider:bool=(stop in [6,7] and i>=11) or (stop==0 and i==15)
			check(w.get("tank_jacket",false)==tank,tag+"Bowser issue")
			check(w.get("outriders",false)==rider,tag+"Runner issue")
			if stop==0 and i==15:check("b" in w.formation,tag+"outrider tutorial has a Runner")
			for code in ["b","h","r"]:
				if code not in w.formation:continue
				var e:=arrive(g,code)
				var protected:bool=(tank and e.type=="hauler") or (rider and e.type=="bike")
				check(e.get("screen",false)==protected,tag+e.type+" spawn")
		var challenge=Runs.issue(stop,1)
		for w in challenge.waves:
			check(not w.get("tank_jacket",false) and not w.get("outriders",false),g.map.id+" short contract")

func seam(g,code:String,blocked:Array,counters:Array):
	for job in blocked:
		var e:=arrive(g,code)
		var post:=issue(g,job)
		var tag:="%s against %s "%[job,e.type]
		check(e.get("screen",false),tag+"screen fitted")
		check(g.guarded_hit(post,e,300)==300,tag+"outer hull takes normal hits")
		check(g.guarded_hit(post,e,400)==301,tag+"one hit spanning the seam")
		g._hit(post,e,290,false)
		g._hit(post,e,30,false)
		check(e.hp==99 and post.dealt==301,tag+"only one point penetrates the core")
		g._hit(issue(g,job),e,30,false)
		check(e.hp==98,tag+"another post of the same kind still chips")
		e.max_hp=401
		e.hp=102
		check(g.guarded_hit(post,e,30)==2,tag+"fractional quarter rounds up")
	for job in counters:
		var e:=arrive(g,code)
		e.hp=100
		g._hit(issue(g,job),e,24,false)
		check(e.hp==76 and e.get("screen_open",false),job+" opens "+e.type)
		g._hit(issue(g,blocked[0]),e,24,false)
		check(e.hp==52,job+" leaves the core open")
	# Different weapons combining fire work even when neither can open
	# the core on its own. A breakaway armour plate still absorbs a hit.
	var cab:=arrive(g,code)
	cab.armor=1
	cab.hp=100
	var first:=issue(g,blocked[0])
	var second:=issue(g,blocked[1])
	g._hit(first,cab,25,false)
	g._hit(second,cab,25,false)
	check(cab.armor==0 and cab.hp==99,cab.type+" a plate absorbs the whole first hit")
	check(g.guarded_hit(first,cab,25)==25,cab.type+" mixed follow-up forecast")
	g._hit(first,cab,25,false)
	check(cab.hp==74 and cab.get("screen_open",false),cab.type+" mixed fire penetrates immediately")

func support(g):
	var e:=arrive(g,"b")
	var mortar:=issue(g,"mortar")
	mortar.level=3
	mortar.branch=0
	e.hp=100
	g._hit(mortar,e,40,false)
	check(e.hp==99 and e.drag<1.,"A shell cannot use its own brake to bypass an outrider")
	g._slow(e,.35,.55)
	check(g.guarded_hit(mortar,e,40)==1,"A shunt is not a crew brake")
	var comb:=issue(g,"comb")
	g._slow(e,1.,1.,comb)
	g._slow(e,.45,0.,comb)
	check(g.guarded_hit(mortar,e,40)==1,"A zero-length or ineffective brake does not open the core")
	g._slow(e,.45,1.,comb)
	check(g.guarded_hit(mortar,e,40)==40,"Road comb opens an outrider")
	var truck:=arrive(g,"h")
	truck.hp=100
	truck.spot=.5
	truck.observer=issue(g,"watch")
	check(not g.protected_core(truck),"Lamp mark exposes the core before impact")
	var gun:=issue(g,"repeater")
	g._hit(gun,truck,20,false)
	check(truck.hp<80 and truck.get("screen_open",false),"A marked Bowser takes full damage and the lamp bonus")
	var bike:=arrive(g,"b")
	bike.hp=100
	g.spill={"x":bike.x,"z":bike.z,"height":0.}
	g._wash(bike)
	check(g.guarded_hit(mortar,bike,40)==40,"A real wash opens an outrider")
	g.spill.clear()

func flight(g):
	var e:=arrive(g,"b")
	var mortar:=issue(g,"mortar")
	mortar.damage=240
	for i in 2:g._blast(mortar,e)
	check(g.pending.size()==2 and g.Aim.remaining(g,e)==99,"Only the first incoming shell gets the unprotected hull")
	check(e.hp==400 and not e.has("screen_hit"),"Projecting damage does not mark or damage the rider")
	for i in 2:g._impact(g.pending.pop_front())
	check(e.hp==99,"Both shells land for the forecast total")

func _initialize():
	dispatches()
	var g=Runs.issue(0,0)
	g.phase="wave"
	g.wave=16
	g.map.BLOCKERS=[]
	g.towers.clear()
	seam(g,"b",["mortar","sight","rack"],["repeater","nest"])
	seam(g,"h",["repeater","nest"],["mortar","sight","rack"])
	support(g)
	flight(g)
	print("Jackets and outriders: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))
