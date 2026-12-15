extends SceneTree
## Collision probes use the whole measured plan box, including the wheels
## and rail ends. No camera scale or view-dependent dimensions.
const Trial=preload("res://src/trial_game.gd")
const STOCK={"bike":"runner","breaker":"breaker","chief":"chief",
	"scrapper":"picker","crawler":"auger","hauler":"bowser"}
var sizes:={}
var failed:=0
var checks:=0

func check(ok:bool,reason:String):
	checks+=1
	if not ok:
		failed+=1
		if failed<12:push_error(reason)

# Separating axes of oriented rectangles. A positive value is a clear gap.
func gap(a:Dictionary,b:Dictionary)->float:
	var first:=Vector2.from_angle(a.angle)
	var second:=Vector2.from_angle(b.angle)
	var q:Vector2=(sizes[a.type] as Vector2)*.5
	var p:Vector2=(sizes[b.type] as Vector2)*.5
	var delta:=Vector2(b.x-a.x,b.z-a.z)
	var c:=absf(first.dot(second))
	var s:=absf(first.cross(second))
	var ux:=absf(delta.dot(first))-q.x-c*p.x-s*p.y
	var uz:=absf(delta.cross(first))-q.y-c*p.y-s*p.x
	var vx:=absf(delta.dot(second))-p.x-c*q.x-s*q.y
	var vz:=absf(delta.cross(second))-p.y-c*q.y-s*q.x
	return maxf(maxf(ux,uz),maxf(vx,vz))

func pair(g:Trial,a:Dictionary,b:Dictionary,lane:bool)->float:
	var tight:=INF
	var traffic:Trial.TrialTraffic=g.map.traffic
	var close:=g._gap(a,b)
	a.weave=0.
	b.weave=0.
	if lane:
		a.weave=g.map.shoulder if a.type=="bike" else traffic.ESCORT_OFFSET
		b.weave=g.map.shoulder if b.type=="bike" else traffic.ESCORT_OFFSET
	for i in g.map.road.size()-1:
		for u in [.001,.5,.999]:
			a.distance=lerpf(g.map.distances[i],g.map.distances[i+1],u)
			b.distance=a.distance+close+(traffic.inside[i] if lane else traffic.bend[i])
			if b.distance>=g.map.distances.back():return tight
			g._position(a)
			g._position(b)
			tight=minf(tight,gap(a,b))
	return tight

func queue_pairs():
	var g:=Trial.new()
	var bodies:={}
	for key in ["r","s","c","h","o","b"]:bodies[key]=g._make_enemy(g.convoy[key],1000)
	for outside in [false,true]:
		var keys:=["r","b"] if outside else ["r","s","c","h","o"]
		var tight:=INF
		for a in keys:
			for b in keys:
				var clearance:=pair(g,bodies[a],bodies[b].duplicate(),outside)
				check(clearance>0.,"Pair %s/%s at %.4f m"%[a,b,clearance])
				tight=minf(tight,clearance)
		print("Tightest ",("shoulder" if outside else "centre")," separation ",snappedf(tight,.001)," m")

	# A rider can pass on the whole road. The wider rail ends can pass
	# only between the flags. Check both noses and the moment abreast.
	for key in ["b","r"]:
		var rider:Dictionary=bodies[key].duplicate()
		rider.weave=g.map.shoulder if key=="b" else g.map.traffic.ESCORT_OFFSET
		var closest:=INF
		for i in range(1,g.map.road.size()-1):
			rider.distance=g.map.distances[i]
			if key=="r":
				var open:=false
				for reach in g.map.traffic.laybys:
					if rider.distance>=reach.x and rider.distance<=reach.y:open=true
				if not open:continue
			g._position(rider)
			for code in ["r","s","c","h","o"]:
				var truck:Dictionary=bodies[code]
				truck.weave=0.
				for step in range(-15,16):
					var offset:=.1*step
					truck.distance=rider.distance+offset
					if truck.distance<=0. or truck.distance>=g.map.distances.back():continue
					g._position(truck)
					closest=minf(closest,gap(rider,truck))
		print("Passing ",rider.type," minimum ",snappedf(closest,.001)," m")
		check(closest>.035,rider.type+" clears a vehicle alongside it")

func convoy():
	var g:=Trial.new()
	g.towers.clear()
	g.wave=6
	g.start_wave()
	g.dispatch().merge({"formation":"horrbbbscrhhbobrs","spacing":.45},true)
	g.water=200
	var passed:=false
	var joined:=false
	var tight:=INF
	var taken:=false
	for i in 5400:
		g.step(g.TICK)
		if not g.phase=="wave":break
		for j in g.enemies.size():
			var a:=g.enemies[j]
			if a.get("passing",false):passed=true
			if a.type=="breaker" and a.has("limit") and not a.passing and a.weave==0.:joined=true
			if not taken and a.type=="hauler" and a.distance>22.:
				g._slow(a,.48,3.)
				taken=true
			for k in range(j+1,g.enemies.size()):
				var b:=g.enemies[k]
				if a.distance-b.distance>3.:break
				if absf(a.x-b.x)>3. or absf(a.z-b.z)>3.:continue
				var margin:=gap(a,b)
				if margin<tight:
					tight=margin
					if margin<0. and failed<12:
						check(false,"%.3f m at tick %d. %s %.3f [%.2f] / %s %.3f [%.2f]"%[
							margin,i,a.type,a.distance,a.weave,b.type,b.distance,b.weave])
	print("Moving convoy minimum ",snappedf(tight,.001)," m")
	check(tight>0.,"No overlap in a moving queue")
	check(passed and joined,"One authorised pass and return")
	check(g.phase=="build","The queue clears before the timeout")

func _initialize():
	quit(1)
	# Derive dimensions from the packed render meshes on each run. Rounded
	# catalogue numbers can hide a corner at full shoulder displacement.
	var packed:Dictionary=load("res://art/trial_fleet.res").get_meta("fleet")
	for unit in STOCK:
		var data:Dictionary=packed[STOCK[unit]]
		var bounds:Vector3=data.bounds.size
		sizes[unit]=Vector2(data.length,data.length*bounds.z/bounds.x)
	queue_pairs()
	convoy()
	print("Trial clearance: ",checks," checks, ",failed," failed")
	quit(int(failed>0))
