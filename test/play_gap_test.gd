extends SceneTree
## Probe actual road positions in bumper-to-bumper traffic at Play scale.
const Game=preload("res://src/game.gd")
const Ice=preload("res://src/regional/thaw/register.gd")
var samples:=0
var failed:=0

# Test actual projected ground positions as well as arc length. The
# rounded footprint includes the wheels, excludes aerials and mirrors.
func body(e:Dictionary)->PackedVector2Array:
	var centre:=Game.Map.anchor(e)
	var radius:float={"bike":.15,"tender":.47,"hauler":.4,"buggy":.34,"sled":.23}.get(e.type,.34)
	var axis:=Vector2.from_angle(e.angle)*(Game._span(e)*.5-radius)
	return PackedVector2Array([centre-axis,centre+axis,Vector2(radius,0.)])

func clearance_at_turn(a:Dictionary,b:Dictionary)->float:
	var p:=body(a)
	var q:=body(b)
	var near:=Geometry2D.get_closest_points_between_segments(p[0],p[1],q[0],q[1])
	return near[0].distance_to(near[1])-p[2].x-q[2].x

func queue(g,keys:String):
	g.start_wave()
	g.towers.clear()
	g._spawn_in=999.
	var at:=14.
	var lead:={}
	for key in keys:
		var row:Dictionary=g.convoy[key]
		var car:Dictionary=g._make_enemy(row,10000)
		if lead:at-=Game._gap(car,lead)
		car.distance=at
		g._position(car)
		lead=car
	g.enemies.sort_custom(g._ahead)
	for frame in 170:
		g.step(Game.TICK)
		for i in g.enemies.size():
			var a:Dictionary=g.enemies[i]
			for j in range(i+1,g.enemies.size()):
				var b:Dictionary=g.enemies[j]
				var gap:float=absf(a.distance-b.distance)
				if gap>3.:continue
				samples+=1
				var width:=.24 if a.type=="bike" and b.type=="bike" else .66
				var separation:float=absf(a.weave-b.weave)
				var clearance:float=gap-.5*(Game._span(a)+Game._span(b))
				var turn:=clearance_at_turn(a,b)
				if turn<-.002:
					push_error("%s frame %d %s / %s overlap %.3f"%[g.map.id,frame,a.type,b.type,-turn])
					failed+=1
					return
				if separation<width and clearance<.025:
					push_error("%s frame %d %s / %s clearance %.3f offset %.3f"%[g.map.id,frame,a.type,b.type,clearance,separation])
					failed+=1
					return

# Same three vehicles and positions as the Gun nest Play clip. Inspect
# every simulation tick, including those in between the recorded frames.
func approach():
	var g:=Game.new(0)
	if not preload("res://src/regional/line/portable.gd").apply(g,["repeater","comb","mortar","winch","nest"]):
		failed+=1
		return
	g.towers.clear()
	g._place(g.map.start_site,"nest")
	g.start_wave()
	g._spawn_in=100.
	var station:=0
	for j in g.map.road.size():
		if g.map.road[j].distance_squared_to(Vector2(-21,-2.2))<g.map.road[station].distance_squared_to(Vector2(-21,-2.2)):station=j
	for i in 3:
		var spec:Dictionary=g.convoy[["r","h","b"][i]]
		var car:Dictionary=g._make_enemy(spec,spec.hp)
		car.distance=g.map.distances[station]+.72-i*1.94
		g._position(car)
	var bowser:Dictionary=g.enemies[1]
	var runner:Dictionary=g.enemies[2]
	var minimum:=INF
	var window:=INF
	var seen:=0
	for tick in 96:
		g.step(Game.TICK)
		if not runner in g.enemies or not bowser in g.enemies:break
		var gap:=clearance_at_turn(runner,bowser)
		# Each recorded frame integrates three fixed steps at 20 fps.
		if tick>=36 and tick<=56:
			seen+=1
			window=minf(window,gap)
		samples+=1
		minimum=minf(minimum,gap)
		if gap<-.002:
			if tick%4==0:print(tick," clearance ",gap," distance ",bowser.distance-runner.distance," offset ",runner.weave," ",runner.angle," ",bowser.angle)
			failed+=1
	if seen!=21 or window<.10:failed+=1
	print("Runner and Bowser, minimum clearance ",minimum,", frames 12–18 ",window," over ",seen," ticks")

func _initialize():
	quit(1)
	side_steps()
	approach()
	queue(Game.new(0),"rhrbb")
	queue(Game.new(3),"tbrbb")
	queue(Ice.make(1),"vBbb")
	print("Play clearance: %d checks, %d failed"%[samples,failed])
	quit(int(samples<500 or failed>0))

func side_steps():
	# Exercise both travel directions and the shoulder hand-off without
	# changing the station, trigger or the coordinates in the shot log.
	var g:=Game.new(0)
	var Pose=preload("res://src/queue_pose.gd")
	var Pool=preload("res://src/effect_pool.gd")
	for angle in [0.,PI*.5,PI,PI*1.5]:
		var direction:=Vector2.from_angle(angle)
		for code in ["b","r"]:
			g.enemies.clear()
			var truck:=g._make_enemy(g.convoy.h,100)
			var rider:=g._make_enemy(g.convoy[code],100)
			truck.distance=22.
			rider.distance=22.-Game._gap(rider,truck)
			truck.angle=angle
			rider.angle=angle
			truck.x=0.
			truck.z=0.
			rider.x=direction.x*(rider.distance-truck.distance)
			rider.z=direction.y*(rider.distance-truck.distance)
			var station:=Vector2(rider.x,rider.z)
			var last:=station
			for tick in 20:
				Pose.step(g)
				var next:=Game.Map.anchor(rider)
				if last.distance_to(next)>Pose.RATE*g.TICK+.0001:failed+=1
				last=next
				samples+=1
			var delta:=last-station
			if absf(direction.dot(delta))>.0001 or delta.length()<.15 or delta.length()>.22:failed+=1
			if Vector2(rider.x,rider.z)!=station or rider.weave!=0. or truck.get("sightline",0.):failed+=1
			if clearance_at_turn(rider,truck)<0.:failed+=1
			g._trace({"id":1,"x":0.,"z":0.,"type":"repeater","level":1,"branch":-1},rider,{},"",0.)
			var combat:Dictionary=g.events.back()
			var draw:=combat.duplicate()
			Pool.place_on_cab(draw)
			if Vector2(combat.tx,combat.tz)!=station or Vector2(draw.tx,draw.tz)!=last:failed+=1
			g.enemies.erase(truck)
			for tick in 20:Pose.step(g)
			if Game.Map.anchor(rider)!=station:failed+=1
			g.enemies.append(truck)
			rider.weave=.91
			for tick in 20:Pose.step(g)
			if Game.Map.anchor(rider)!=station:failed+=1
