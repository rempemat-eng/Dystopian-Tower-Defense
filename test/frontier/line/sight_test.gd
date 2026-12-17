extends SceneTree
## Exercise the actual Regional Line, distinct from the original checkpoint
## contracts. Stationary pairs isolate target choice from scenery and traffic.
const Runs=preload("res://test/frontier/line/modes_runs.gd")
const Fx=preload("res://src/fx.gd")
const Trail=preload("res://src/drill_trail.gd")
var errors:=0
var checks:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(why)

func scene(index:int,contract:=0):
	var g=Runs.issue(index,contract)
	g.towers.clear()
	g.map.BLOCKERS=[]
	g._place(Vector2.ZERO,"repeater")
	g.phase="wave"
	return g

func arrive(g,code:String,distance:=3.6)->Dictionary:
	var e:Dictionary=g._make_enemy(g.convoy[code],400)
	e.x=distance
	e.z=0.
	e.height=0.
	return e

func drays():
	for mode in 3:
		var g=scene(5,mode)
		var gun:Dictionary=g.towers[0]
		gun.range=5. # Separate the vision boundary from the stock 4 m firing limit.
		var e:=arrive(g,"d",4.25)
		var label:="Contract %d  "%mode
		check(not g._valid(gun,e) and Fx.conditions(g,e,false)==Fx.HIDDEN,label+"canvas closes at distance")
		g._place(Vector2(-.2,0.),"watch")
		var lamp:Dictionary=g.towers[1]
		var other:=arrive(g,"r")
		other.wrapped=true
		other.cover=3.
		check(g._valid(gun,other) and g._target(lamp).id==e.id,label+"ignore blind, prefer hidden dray")
		g._shoot(lamp)
		check(g._valid(gun,e) and Fx.conditions(g,e,false)==Fx.MARK,label+"lamp opens fire for all crews")
		e.age+=1.
		e.spot=0.
		check(not g._valid(gun,e),label+"beam expires")
		lamp.x=.25
		check(g._valid(gun,e),label+"any nearby sentry can call the target")
		lamp.x=.24
		check(not g._valid(gun,e),label+"outside 4 m")
		g.map.SCENERY=[["wall",Vector2(1.5,0.),Vector2(.12,.4),0.]]
		g.map.BLOCKERS=[0]
		e.x=2.
		check(g.concealed(e) and not g._valid(lamp,e),label+"wall still blocks sentry and beam")
		g.map.BLOCKERS=[]
		check(g._valid(gun,e),label+"direct close shot")

func freight():
	for pair in [[3,"n"],[4,"n"],[5,"r"],[6,"n"],[6,"l"],[7,"n"]]:
		var g=scene(pair[0])
		var e:=arrive(g,pair[1],4.2)
		var t:Dictionary=g.towers[0]
		t.range=5.
		match e.type:
			"raft":e.shielded=true
			"bladder":e.unfolded=true
			"buggy":e.cover=3.
			"sling":
				g.rules.occupant=e.id
				g.rules.fraction=.45
			"sled":
				e.gritted=false
				e.velocity=e.speed
		check(g.freight.can_target(g,t,e) and g._valid(t,e),e.type+" remains targetable")
		g._hit(t,e,100,false)
		check(e.hp==(350 if e.type in ["raft","buggy"] else 300),e.type+" protection")
		e.cover=0.
		e.shielded=false
		g._hit(t,e,100,false)
		check(e.hp==(250 if e.type in ["raft","buggy"] else 200),e.type+" shields down")
	var g=scene(1)
	var gun:Dictionary=g.towers[0]
	var cab:=arrive(g,"r")
	g.dust.append({"x":1.5,"z":0.,"time":2.})
	check(g._valid(gun,cab),"Chalk does not remove the target")
	g._shoot(gun)
	check(is_equal_approx(gun.cooldown,1./(.75*gun.rate)),"Long direct shots cycle slower through chalk")
	gun.cooldown=0.
	cab.x=2.9
	g._shoot(gun)
	check(is_equal_approx(gun.cooldown,1./gun.rate),"Close shots keep full rate")

func drills():
	var g=scene(1)
	var gun:Dictionary=g.towers[0]
	var e:=arrive(g,"c")
	e.distance=5.
	g._hit(gun,e,200,false)
	check(e.burrowed and g._valid(gun,e) and Fx.conditions(g,e,false)==Fx.ARMOUR,"Half-health drill leaves cab targetable")
	e.dig_time=1.
	var d:=Trail.depth(e,0.,0.,true)
	check(d>0. and d<.25,"Cutter down, cab still visible")
	g._hit(gun,e,40,false)
	check(e.hp==180,"Drill shield halves damage")
	g._place(Vector2.ZERO,"mortar")
	var mortar:Dictionary=g.towers[1]
	mortar.branch=1
	mortar.level=2
	g._hit(mortar,e,40,false)
	check(e.hp==140,"Listening set bypasses drill plate")
	g.Drill.advance(e,1.)
	check(not e.burrowed and not Fx.conditions(g,e,false),"Cutter up, shield gone")

func stencils():
	var g=scene(0)
	var e:=arrive(g,"r")
	e.relay_until=1.
	e.spot=2.
	e.burn=1.
	e.slow=.3
	e.armor=1
	e.cover=1.
	check(Fx.conditions(g,e,true)==(Fx.ARMOUR|Fx.MARK|Fx.FOCUS|Fx.BURN|Fx.BRAKE_STATE),"Overlapping marks and shields get one icon each")
	check(g.guarded_hit(g.towers[0],e,20)==10,"Protection does not stack")

func _initialize():
	drays()
	freight()
	drills()
	stencils()
	print("Regional Line sight: %d checks, %d failed"%[checks,errors])
	quit(int(errors>0))
