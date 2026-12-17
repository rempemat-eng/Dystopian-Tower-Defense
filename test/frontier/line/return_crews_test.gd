extends SceneTree
## Exercise the contact and travel decisions with real post releases, lane
## lengths and traffic spacing. No Campaign file or simulated wave is saved.
const Gate=preload("res://test/season/gate.gd")
const Duty=preload("res://src/regional/line/siege/duty.gd")
var checks:=0
var failed:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func cab(g,metres:float,lane:int)->Dictionary:
	var e:Dictionary=g._make_enemy(g.convoy.r,1000,lane)
	e.distance=metres
	e.velocity=0.
	g._position(e)
	return e

func dock(g,post:Dictionary,lane:int)->Dictionary:
	var road:Array=g.map.route(lane)
	var best:=INF
	var metres:=0.
	for i in road.size()-1:
		var point:=Geometry2D.get_closest_point_to_segment(g._point(post),road[i],road[i+1])
		var gap:=point.distance_to(g._point(post))
		if gap<best:
			best=gap
			metres=g.map.lengths(lane)[i]+road[i].distance_to(point)
	return cab(g,metres,lane)

func kit(g,site:int,key:String,branch:int)->Dictionary:
	g.scrap=3000
	check(g.build(g.map.sites[site],key),key+" footing")
	var post:Dictionary=g.towers.back()
	if branch>=0:
		for level in range(2,7):
			check(g.upgrade(post.id,branch if level>=4 else -1),key+" paid stage "+str(level))
	return post

func swing(fork:int):
	var g=Gate.issue("draw")
	var t:=kit(g,9,"ball",fork)
	var truck:=dock(g,t,1)
	var gap:float=g._gap(truck,truck)
	var second:=cab(g,truck.distance-gap,1)
	var other:=cab(g,second.distance-gap,1)
	var last:=cab(g,other.distance-gap,1)
	g.enemies.sort_custom(g._ahead)
	var start:float=truck.distance
	check(Duty.bumper(g,truck).get("id")==second.id,"Nearest actual follower")
	for skip in ["grade","weave","height","afloat","burrowed","hook","tow","delay","distance"]:
		var saved=second.get(skip)
		second[skip]={"grade":0,"weave":1.,"height":1.,"afloat":true,"burrowed":true,"hook":4,"tow":5,"delay":g.DELAY_LIMIT,"distance":second.distance-.5}[skip]
		check(Duty.bumper(g,truck).is_empty(),"No phantom contact through "+skip)
		if saved==null:second.erase(skip)
		else:second[skip]=saved
	g._shoot(t)
	check(t.lock==truck.id and t.wind>0.,"Packed pair selected")
	for i in ceili(Duty.SWING/g.TICK)-1:g._shoot(t)
	check(truck.hp==1000 and second.hp==1000,"No impact before contact")
	g._shoot(t)
	check(truck.hp==1000-t.damage and t.shots==1,"One direct impact")
	check(second.hp==1000-ceili(t.damage*.5),"Follower takes half once")
	for follower in [other,last]:check(follower.hp==1000-(ceili(t.damage*.5) if fork==1 else 0),"Only Chain gang carries damage through")
	check(t.dealt==t.damage+(3 if fork==1 else 1)*ceili(t.damage*.5),"Credit each impact once")
	for i in 11:g._shoot(t)
	check(truck.distance<=start and last.hp>0,"Settle within the traffic budget")
	for i in 3:
		var front:Dictionary=g.enemies[i]
		check(front.distance-g.enemies[i+1].distance>=gap-.001,"Never interpenetrate the next cab")

func travel(fork:int):
	var g=Gate.issue("ferry")
	var t:=kit(g,2,"ferry_hand",fork)
	var e:=dock(g,t,0)
	var east:=dock(g,t,1)
	if Duty.side(t,e)!=t.side:
		var swap:=east
		east=e
		e=swap
	check(g._valid(t,e) and g._valid(t,east),"Both landings in reach")
	g._shoot(t)
	check(t.shots==1 and t.lock==e.id and e.hp==1000-t.damage,"Local bank first")
	g.enemies.erase(e)
	for step in 8:g._shoot(t)
	check(t.haul==0. and east.hp==1000,"Clear the muzzle before moving")
	g._shoot(t)
	check(t.haul>0. and t.cooldown>0. and east.hp==1000,"Reload on the cable")
	var crossed:=0
	while t.haul>0. and crossed<180:
		check(t.shots==1 and east.hp==1000,"No shots in transit")
		g._shoot(t)
		crossed+=1
	check(crossed==ceili(t.cross/g.TICK-.00001),"Carriage travels for the full crossing")
	check(t.haul==0. and t.shots==2 and t.side==Duty.side(t,east),"Release on landing")
	check(east.hp==1000-t.damage*(2 if fork==0 else 1),"First ashore doubles once")
	for step in ceili(1./(t.rate*g.TICK)):g._shoot(t)
	check(t.shots==3 and east.hp==1000-t.damage*(3 if fork==0 else 2),"Normal reload and second hit")

func pass_through():
	var g=Gate.issue("ferry")
	var t:=kit(g,2,"ferry_hand",-1)
	var e:=dock(g,t,0)
	t.side=-Duty.side(t,e)
	e.velocity=6.
	g._shoot(t)
	check(t.haul==0. and t.shots==0,"Skip a trip for a departing cab")
	e.velocity=0.
	g._shoot(t)
	check(t.haul>0.,"A stalled truck deserves the trip")

func verge_sites():
	# Count only the reference coordinates. A player is still free to
	# choose any clear verge. No sites or obstruction rules are edited.
	const Commission=preload("res://src/regional/line/commission.gd")
	const Book=Gate.Book
	var improvement:=0
	for id in Gate.SITES.slice(1):
		var book:=Book.new(false)
		var at:int=Book.IDS.find(id)
		for prior in at:book.results[Book.IDS[prior]]={Book.CAMPAIGN:Vector2i(1,10)}
		var g=Gate._file(id,"register").make(1)
		check(book.assign(at,["ball","repeater","mortar","winch","comb","flak"]) and Commission.issue(g,book,at),id+" loadout")
		Book.Shifts.apply(g,at,0)
		Commission.open_ground(g)
		var before:=0
		var after:=0
		for pos in g.map.sites:
			if not g.legal_site(pos,"repeater"):continue
			var old:bool=not g.comb_site(g.rules.snap(g.map,pos),2.56).is_empty()
			var active:bool=g.legal_site(pos,"ball")
			check(not old or active,id+" keep every old site")
			before+=int(old)
			after+=int(active)
		if id!="draw" and before<after:improvement+=1
		print("%s: %d to %d usable among %d survey sites"%[id,before,after,g.map.sites.size()])
	check(improvement>=2,"Reach more useful positions beyond First draw")

func _initialize():
	for fork in [-1,0,1]:
		swing(fork)
		travel(fork)
	pass_through()
	verge_sites()
	print("Return crews: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
