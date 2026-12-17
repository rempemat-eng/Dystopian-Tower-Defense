extends SceneTree
## Sweep real road samples and replay queue transitions against every authored stop.
const Game = preload("res://src/game.gd")
var checks:=0
var failed:=0

func check(result: bool, detail:String):
	checks+=1
	if not result:
		failed+=1
		push_error(detail)

func _initialize():
	for stop in Game.Map.MAPS.size():
		var g:=Game.new(stop)
		for grade in (2 if g.map.merge>=0 else 1):
			_survey(g,grade)
			_trailer(stop,grade)
			_drill(stop,grade)
	print("Service clearance: %d checks, %d failed"%[checks,failed])
	quit(int(failed!=0))

func _survey(g:Game, grade:int):
	var m:=g.map
	var lane:=m.route(grade)
	var dist:=m.lengths(grade)
	var label:=m.title+" road "+str(grade)
	check(absf(lane.front().x)>Game.Map.ENTRY_LIMIT,label+" enters through the boundary")
	check(dist.size()==lane.size() and lane.back().distance_to(m.DEPOT)<.01,label+" has a measured destination")
	var continuous:=true
	for i in range(1,dist.size()):
		if dist[i]<=dist[i-1] or not lane[i].is_finite():continuous=false
	check(continuous, label+" strictly increasing chainage")
	for block in m.SCENERY:
		# The flat recovery apron flares into the road. Its paint carries traffic.
		if block[0]=="tow_bay":continue
		var gap:=INF
		for p in lane:
			var local:Vector2=(p-block[1]).rotated(block[3])
			gap=minf(gap,(local.abs()-block[2]).max(Vector2.ZERO).length())
		check(gap>1.29,"%s clear of %s by %.2f"%( [label,block[0],gap] ))
	for index in m.BLOCKERS:
		var part:Array=m.SCENERY[index]
		var half:Vector2=part[2]
		var start:Vector2=part[1]+Vector2(half.x*.91,-half.y-.24).rotated(-part[3])
		var line:=Vector2.DOWN.rotated(-part[3])
		check(m.sight_limit(start,line,2.)<=.241,label+" blocks the outer edge of "+part[0])
	var cab:=g._make_enemy(g.convoy.r,100,grade)
	for i in [lane.size()-2,35,6,18]:
		cab.distance=dist[i]+(dist[i+1]-dist[i])*.5
		g._position(cab)
		var mid:=lane[i].lerp(lane[i+1],.5)
		check(cab.segment==i and mid.distance_to(Vector2(cab.x,cab.z))<.002,label+" reprojects behind a bend")
	var wing:=g._make_enemy(g.convoy.k,100)
	for duty in [1,10]:
		g.wave=duty
		var distances:Array=m.sky_distances if duty<m.high_from else m.ridge_distances
		var clear:=true
		for span in distances:
			wing.distance=span*m.glide_ratio(duty)
			g._position(wing)
			if span>=3.71 and span<=distances.back()-3.71:
				if wing.height+1.7*wing.flight<=4.:clear=false
			elif span==0. or span==distances.back():
				check(wing.flight<.001 and not m.buildable(Vector2(wing.x,wing.z)),label+" landing and launch decks reserved")
		check(clear,label+" cruise clears work decks on both routes")

func vehicle(g:Game, code:String, at:float, grade:int):
	var unit:=g._make_enemy(g.convoy[code],999,grade)
	unit.distance=at
	g._position(unit)
	return unit

func _trailer(stop:int,grade:int):
	var g:=Game.new(stop)
	var base:=g.map.lengths(grade)[0]
	g._kill(vehicle(g,"h",base+1.6,grade))
	var load:Dictionary=g.wrecks.front()
	var picker:Dictionary=vehicle(g,"s",base+.18,grade)
	for i in 126:g._move()
	check(load.hooked and load.distance<=base+1.6 and load.distance>=base, g.map.title+" hook near entrance cannot push a wreck")
	for i in 165:g._move()
	var follower:Dictionary=vehicle(g,"h",picker.distance-3.9,grade)
	var closest:=INF
	for frame in 75:
		g._move()
		closest=minf(closest,picker.distance-follower.distance)
	check(closest>=Game._gap(follower,picker)+g.map.traffic.TRAILER-.001,g.map.title+" full trailer stays clear of next cab")
	g._release(picker)
	check(load.owner==-1 and not load.hooked and load.value==Game.WRECK_BASE,g.map.title+" clean drop restores ownership and value")

func _drill(stop:int,grade:int):
	const Dig=preload("res://src/auger.gd")
	var g:=Game.new(stop)
	var lane:=g.map.lengths(grade)
	var crawler:Dictionary=vehicle(g,"c",lane[0],grade)
	for d in lane:
		crawler.distance=d
		g._position(crawler)
		if absf(crawler.x)<Game.Map.ENTRY_LIMIT and Dig.clear_run(g.map,crawler):break
	var start:float=crawler.distance
	g._kill(vehicle(g,"h",start+.04,grade))
	g._hit(g.towers[0],crawler,500,false)
	check(crawler.burrowed,g.map.title+" a hit triggers a dive on the first clear stretch")
	g._cross(crawler,start+.075)
	check(g.wrecks.size()==1 and not g.contested(g.wrecks[0]),g.map.title+" a submerged drill cannot claim a load")
	crawler.inspected=true
	g._cross(crawler,start+.075)
	check(g.wrecks.size()==1,g.map.title+" detection alone cannot crush a wreck")
	g.wrecks.clear()
	var surfaced:=start+Dig.RUN
	crawler.distance=surfaced
	g._position(crawler)
	Dig.advance(crawler,g.TICK)
	g._kill(vehicle(g,"h",surfaced+.04,grade))
	g._cross(crawler,surfaced+.075)
	check(not crawler.burrowed and not g.wrecks and g.pickups.crushed==1,g.map.title+" surface contact can crush")
