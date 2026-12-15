extends SceneTree
## Small Back shift fixtures. Use the actual fire, reward and articulated
## model paths without playing either dispatch book from start to finish.
const Order = preload("res://test/frontier/return/order.gd")
const Works = preload("res://test/frontier/return/works.gd")
const Game = preload("res://src/game.gd")
var checks := 0
var failed := 0


func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(reason)


func orders(site: String) -> void:
	var lock := site == "canal"
	var post := "block" if lock else "sorter"
	var cab := "p" if lock else "l"
	var lightest := 0.
	var old := Order.Canal.make() if lock else Order.Mill.make()
	var plan: Array = Order.PLAN[site].duplicate(true)
	for mode in 3:
		var order := Order.new(site,mode,mode%2)
		var g: Game = order.g
		check(g.map.rules == g.rules and g.mode == mode and g.waves.size() == 4, site+" detached duty")
		check(g.tower_types().size() == 6 and post in g.tower_types() and
			("gang" if lock else "bell") in g.tower_types() and
			("rack" if lock else "comb") not in g.tower_types(),site+" exchange one crew slot")
		check(g.waves[0].scale > lightest, site+" difficulty scales the local book")
		lightest = g.waves[0].scale
		for row in g.waves:
			check(not row.name.is_empty() and row.formation.contains(cab),site+" authored local threat")
			for c in row.formation.replace(" ",""):
				if not g.convoy.has(c):check(false,site+" unissued cab "+c)
			if not lock:check(row.grades.length() == row.formation.length(), "Both mill roads retain matching tickets")
		check(g.waves.back().formation.contains("X" if lock else "f"), site+" machine on last ticket")
		# Pay exactly for one new post, independent of the initial balance.
		g.scrap = g.tower_spec(post).cost
		order.buy()
		check(g.towers.size() == 2 and g.towers.back().type == post and g.scrap == 0, site+" pay issue cost once")
		g.scrap = 10000
		order.buy()
		var t := g.tower_at(2)
		check(t.level == 3 and t.branch == mode%2,site+" issue plan selects both capstones")
	check(old.waves.size() == 10 and cab not in old.convoy and post not in old.tower_types() and
		Order.PLAN[site] == plan,site+" local alterations never change either source book")


func cab(g: Game, code: String, distance: float) -> Dictionary:
	var e := g._make_enemy(g.convoy[code],g.convoy[code].hp)
	e.distance = distance
	g._position(e)
	return e


func shop(site: String) -> Game:
	var order := Order.new(site,1)
	var g: Game = order.g
	g.scrap = g.tower_spec(order.left.front()[0]).cost
	order.buy()
	g.scrap = 1000
	g.start_wave()
	return g


func nearest(g: Game, t: Dictionary) -> float:
	var low := INF
	var at := 0.
	for i in g.map.road.size():
		var distance := g.map.road[i].distance_squared_to(g._point(t))
		if distance < low:
			at = g.map.distances[i]
			low = distance
	return at


func blocks() -> void:
	var g := shop("canal")
	var t := g.tower_at(2)
	var road = g.map.traffic
	var e := cab(g,"p",road.near - 5.)
	var base: float = e.speed
	e.jammed = true
	g.rules.step(g)
	e.jammed = false
	g.rules.step(g)
	check(e.speed == base and e.waited, "Queue memory alone does not start the sprint")
	e.distance = road.near
	check(not g.rules.can_target(g,t,e), "Stop block cannot strike a moving table")
	e.distance = road.far + 4.
	g.rules.step(g)
	check(e.speed > base and e.bolt > 0., "Sprint follows the crossing")
	g.rules.fire(g,t,e)
	check(e.checked and e.speed == base and e.bolt == 0. and e.slow > 0., "Checking the cab ends its sprint")
	g.rules.step(g)
	check(not g.rules.can_target(g,t,e) and e.speed == base, "Checked cab cannot sprint a second time")
	var rider := cab(g,"b",road.near - 4.)
	check(g.rules.can_target(g,t,rider), "Light bike allowed")
	rider.delay = Game.DELAY_LIMIT
	check(not g.rules.can_target(g,t,rider), "Exhausted delay budget respected")
	for code in ["h","t","X","k"]:
		check(not g.rules.can_target(g,t,cab(g,code,road.near-5.)), "No stop on "+code)
	# At the capstone a second target in range can still be too far back.
	g.enemies.clear()
	g.upgrade(t.id,0)
	g.upgrade(t.id,0)
	var d := nearest(g,t)
	var front := cab(g,"p",d+1.8)
	var tail := cab(g,"r",d-1.7)
	check(g._valid(t,front) and g._valid(t,tail),"Both are within post reach")
	g._shoot(t)
	check(front.checked and not tail.has("checked"), "Double stop has its own shorter trailing reach")


func sorting() -> void:
	var g := shop("mill")
	var t := g.tower_at(2)
	var d := nearest(g,t)
	var truck := cab(g,"l",d+1.)
	var other := cab(g,"r",d+.2)
	other.grade = 1
	var near := cab(g,"b",d-1.)
	var far := cab(g,"r",d-3.)
	truck.jammed = true
	g.rules.step(g)
	check(not truck.rolls and near.cover > 0. and not far.has("cover") and not other.has("cover"),
		"Felt goes to only the nearest follower in the same queue")
	check(not g.rules.can_target(g,t,truck) and g.rules.can_target(g,t,near),
		"The picker aims at the wrapped cab after unloading")
	check(not g.rules.can_target(g,{"type":"repeater"},near) and g.rules.can_target(g,{"type":"mortar"},near),
		"The cover stops direct fire but permits a falling shell")
	near.cover = Game.TICK
	g.rules.step(g)
	check(not near.cover and not far.has("cover"), "Felt runs out without another throw")
	near.cover = 1.
	check(g.use_spill(g._point(near)), "Spill placed on the same lane")
	g.rules.step(g)
	check(not near.cover, "Water removes cover")
	g.enemies.clear()
	var press := cab(g,"f",d)
	check(not g._valid(t,press), "No raw press to strip")
	press.armor = 4
	g._shoot(t)
	check(press.armor == 3 and not g._valid(t,press), "Only one press layer per machine")
	g.enemies.clear()
	var dray := cab(g,"d",d)
	dray.wrapped = true
	t.cooldown = 0.
	g._shoot(t)
	check(not dray.wrapped and dray.stripped and not g._valid(t,dray), "Wrapped dray loses cloth once")


func branches(site: String, branch: int) -> void:
	var g := shop(site)
	var lock := site == "canal"
	var t := g.tower_at(2)
	var d := nearest(g,t)
	var base: float = t.rate
	for level in [2,3]:
		check(g.upgrade(t.id,branch),site+" refit")
		check((t.rate > base) == (branch == 0),site+" handling and receipts have distinct cadence")
		g.enemies.clear()
		g.events.clear()
		t.cooldown = 0.
		var a := cab(g,"p" if lock else "l",d+.91)
		var b := cab(g,"r" if lock else "d",d-1.1)
		var cargo: int = a.damage
		var money := g.scrap
		var salvage: int = g.ledger.salvage
		var credit: int = t.salvage
		check(g._valid(t,a) and g._valid(t,b),site+" both jobs in reach")
		g._shoot(t)
		var pair: bool = level == 3 and branch == 0
		check(not g._valid(t,a) and g._valid(t,b) != pair,site+" second job only at handling cap")
		var pay := g.scrap - money
		check((pay > 0) == (branch == 1) and g.ledger.salvage == salvage + pay and t.salvage == credit + pay,
			site+" unique payment matches the credited support")
		check(a.damage == maxi(1,cargo-int(level==3 and branch==1)),site+" remove one container only at accounting cap")
		var counted := 0
		for e in g.events:
			if e.kind == "salvage":counted += e.value
		check(counted == pay,site+" one matching receipt")
		g.enemies.erase(b)
		t.cooldown = 0.
		g._shoot(t)
		check(g.scrap == money + pay and t.salvage == credit + pay,site+" no repeat earnings on the same target")
		if not lock:
			var next := cab(g,"b",d-1.)
			g.rules.step(g)
			check(not a.rolls and not next.has("cover"),"An unwound carrier cannot cover another cab")
	if lock:
		g.enemies.clear()
		var bike := cab(g,"b",d)
		t.cooldown = 0.
		g._shoot(t)
		check(bike.damage == 1,"Never reduce a bike below one water")
	var n: int = g.rules.checked if lock else g.rules.stripped
	g.map.goal = n + 1
	check(not g.challenge_met(),site+" below special objective")
	g.map.goal = n
	check(g.challenge_met(),site+" at special objective")


func poses(site: String, branch: int) -> void:
	var g := shop(site)
	var lock := site == "canal"
	var host := Node3D.new()
	var works := Works.new()
	var t := g.tower_at(2)
	var e := cab(g,"p" if lock else "l",nearest(g,t))
	works.sync(host,g,0.,2)
	var frame: Node3D = works.fixtures[-t.id]
	var body: Node3D = works.fixtures[e.id]
	check(works.fixtures.size()==2 and frame.position.y>0. and body.position.x==e.x,
		site+" vehicle and crew occupy distinct fitted frames")
	var forward := Vector3(cos(e.angle),0,sin(e.angle))
	check((body.basis*Vector3.RIGHT).dot(forward)>.999,site+" body follows road bearing")
	for level in [2,3]:
		g.upgrade(t.id,branch)
		var old := frame
		works.sync(host,g,0.,1)
		frame = works.fixtures[-t.id]
		check(not is_instance_valid(old) and frame.get_meta("revision")==level,site+" refit removes previous mesh")
	g._shoot(t)
	t.cooldown -= .08
	works.sync(host,g,.08,0)
	if lock:
		var bed := frame.get_node("Bed")
		var moved := {}
		for j in bed.joints:
			if not j.transform.is_equal_approx(Transform3D.IDENTITY):
				moved[j.kind] = moved.get(j.kind,0)+1
		check(bed.low and moved.has("spool") and moved.has("weight") and moved.get("sled",0)==(2 if branch==0 else 1),
			"Low keeps moving sleds, drum and counterweight")
		check(moved.has("needle")==bool(branch), "Scale fitted only to accounting branch")
		var wheels := 0
		for j in body.get_node("Bed").joints:
			if j.kind == "wheel" and not j.basis.is_equal_approx(Basis.IDENTITY):wheels += 1
		check(wheels>0,"Pinch cab wheels turn")
	else:
		check(absf(frame.get_node("Drum").rotation.z)>0. and frame.has_node("Second" if branch==0 else "Hoist"),
			"Picker has the matching second roller or dial")
		var left := body.get_node("WrapLeft") as MeshInstance3D
		var right := body.get_node("WrapRight") as MeshInstance3D
		var wheels := 0
		for item in body.get_children():
			if item.has_meta("wheel") and not is_zero_approx(item.rotation.z):wheels += 1
		check(wheels==6 and left.visible and right.visible, "Six turning wheels and two loads")
		works.sync(host,g,.205,1)
		check(left.position!=left.get_meta("seat") and right.visible,"Wraps descend before removal")
		works.sync(host,g,.6,2)
		check(not left.visible and not right.visible,"Wraps leave the empty bed")
	g.sell(t.id)
	g._kill(e)
	works.sync(host,g,1.,2)
	check(not is_instance_valid(frame) and not is_instance_valid(body) and not works.fixtures and not works.latch,
		site+" sale and kill release the joints and latch")
	cab(g,"p" if lock else "l",nearest(g,g.towers[0]))
	works.sync(host,g,2.,2)
	works.reset()
	check(host.get_child_count()==0 and works.fixtures.is_empty(),site+" reset tears down remaining bodies")
	host.free()


func _initialize():
	for site in ["mill","canal"]:
		orders(site)
		for branch in 2:
			branches(site,branch)
			poses(site,branch)
	blocks()
	sorting()
	print("Back shift: %d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)
