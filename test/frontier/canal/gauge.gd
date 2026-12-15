extends SceneTree
## Sweep the occupied hulls of the baked road equipment around the towpath.
## Position and material paths are shared with the running stop. No display.
const Site=preload("res://test/frontier/canal/scenery.gd")
const Layout=preload("res://test/frontier/canal/definition.gd")
const Rules=preload("res://test/frontier/canal/rules.gd")
const Plans=preload("res://test/frontier/canal/orders.gd")
const Books=preload("res://test/frontier/books.gd")
const KEYS:=["tractor","lead","rear","dredger"]
var hulls:={}
var worst:={}
var gaps:=[INF,INF]
var errors:=0

func check(pass_test:bool,note:String):
	if not pass_test:
		push_error(note)
		errors+=1

func hull(key:String)->PackedVector2Array:
	var section:Dictionary=Site.PARTS.get_meta("lock")[key]
	var sections:=[section.skin]
	for j in section.joints:sections.append(j.mesh)
	var unique:={}
	var ratio:float=Site.SPANS[key]/section.bounds.size.x
	for mesh:ArrayMesh in sections:
		var data:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for p in data:
			var point:=Vector2(section.bounds.get_center().x-p.x,-p.z)*ratio
			unique[point]=true
	return Geometry2D.convex_hull(PackedVector2Array(unique.keys()))

func _pose(m,s:float,key:String,d:float):
	var body:=Site.chassis(m,s,d,Site.SPANS[key])
	var pos:=Vector2(body.origin.x,body.origin.z)
	var turn:=Transform2D(Vector2(body.basis.x.x,body.basis.x.z),Vector2(body.basis.z.x,body.basis.z.z),pos)
	var poly:PackedVector2Array=turn*hulls[key]
	var dist2:=.0
	var begin:int=maxi(0,m.distances.bsearch(s+d-4.)-1)
	var end:int=mini(m.road.size()-1,m.distances.bsearch(s+d+4.)+1)
	var deck:bool=m.traffic.near<=s and s<=m.traffic.far
	for p in poly:
		if deck:
			dist2=maxf(dist2,pow(p.y-pos.y,2.))
			if absf(p.x)>3.06:check(false,"Overhanging deck")
		else:
			var near:=INF
			if p.x>=23.94:near=pow(p.y+8.05,2.)
			if p.x>=-3.09 and p.x<=3.09:
				near=pow(p.y-(-5. if s<m.traffic.near else 4.21),2.)
			for j in range(begin,end):
				if j==m.traffic.opening+2:continue
				var a:=Geometry2D.get_closest_point_to_segment(p,m.road[j],m.road[j+1])
				near=minf(near,p.distance_squared_to(a))
			dist2=maxf(dist2,near)
	worst[key]=maxf(worst[key],sqrt(dist2))
	return [pos,poly]

class Survey extends "res://src/fieldworks.gd":
	var rails:=[]
	var sleepers:=[]
	var wheels:=[]
	func beam(a:Vector3,b:Vector3,w:float,d:float,_c:Color):
		if absf(b.z-a.z)>10. and absf(a.y+d*.5-Site.TRACK_Y)<.001:
			rails.append(a.x)
		if absf(b.x-a.x)>1. and a.y<Site.TRACK_Y:
			sleepers.append(Vector2(a.x,b.x))
	func pipe(a:Vector3,b:Vector3,r:float,_c:Color,sides:=8,_end_radius:=-1.):
		if is_equal_approx(r,Site.TREAD):
			wheels.append(Vector2((a.x+b.x)*.5,a.y-r*cos(PI/sides)))

func wheel_gauge():
	for side:float in [-1.,1.]:
		var gauge:=Survey.new()
		Site._track(gauge,side)
		Site._bogie(gauge,side)
		check(gauge.sleepers.size()==Site.TIES,"Missing sleepers")
		check(gauge.wheels.size()==4 and gauge.rails.size()==2,"Each side rides two pairs of wheels on two rails")
		if gauge.rails.size()!=2:continue
		gauge.rails.sort()
		check(Site.BOGIE+Site.TIE*.5<3.09 and Site.STOP>1.3 and Site.STOP+5.3<8., "Avoid lock walls, bumpers and gate leaves")
		for sleeper:Vector2 in gauge.sleepers:
			var start:float=gauge.rails[0]-sleeper.x
			var end:float=sleeper.y-gauge.rails[1]
			check(start>.2 and absf(start-end)<.001,"Common centred tie with matching ends")
		for rail:float in gauge.rails:
			var seats:=0
			for wheel:Vector2 in gauge.wheels:
				if absf(wheel.x-rail)<.001 and absf(wheel.y-Site.TRACK_Y)<.001:seats+=1
			check(seats==2,"Both trolley wheelsets sit on each running surface")

func _initialize():
	wheel_gauge()
	var g:=Layout.make()
	var m=g.map
	var tr=m.traffic
	for key in KEYS:
		hulls[key]=hull(key)
		worst[key]=0.
	var s:=3.07
	while s<m.distances.back():
		var ahead:=[]
		for j in 4:
			var offset:=0.
			if j<3:
				offset=Rules.OPEN*.5-(Rules.CAB*.5 if j==0 else Rules.CAB+Rules.SPAN*(j-.5))
			var box:Array=_pose(m,s,KEYS[j],offset)
			if j in [1,2]:
				var axis:Vector2=box[0].direction_to(ahead[0])
				var h:=INF
				var t:=-INF
				for p:Vector2 in ahead[1]:h=minf(h,p.dot(axis))
				for p:Vector2 in box[1]:t=maxf(t,p.dot(axis))
				gaps[j-1]=minf(gaps[j-1],h-t)
			ahead=box
		s+=.105
	print("Swept half-widths ",worst,", clear gaps ",gaps)
	for key in KEYS:check(worst[key]<=1.185,key+" beyond running shoulder")
	for span in gaps:check(span>0.,"Coupling conflict")
	check(absf(tr.far-tr.near-9.21)<.001,"Cable run")
	check(m.spill_site(Vector2(0.,2.92)),"Spill reaches moving deck")
	check(not m.spill_site(Vector2(2.11,1.34)),"No phantom diagonal at table exit")
	check(not g.can_build(Vector2(25.18,-6.28)),"Keep outgoing tractor nose clear")
	for posture in [0,1,2]:
		var shift:=Layout.make()
		Books.start(shift,posture)
		if posture==1:
			shift.start_wave()
			check(not shift.use_spill(m.road[g.map.SPILL_SITES[0]]),"Dry shift cuts supply")
		if posture==2:
			shift.wave=11
			Books.advance(shift)
			check(shift.waves.size()==15 and shift.waves[14].formation.contains("X"),"Dredger returns on fifth extra dispatch")
			check(shift.stand_down(),"Intact tank stands down")
		for slot in 10:
			var plan:Dictionary=shift.waves[slot]
			for code in plan.formation:check(code==" " or shift.convoy.has(code),"Unknown traffic")
	for i in Plans.TITLE.size():
		var game:=Layout.make()
		var order:=Plans.new(i,true)
		game.scrap=4000
		order.buy(game)
		check(order.queue.is_empty(),"Late purchase blocked in "+Plans.TITLE[i])
	print("Ropewalk gauge: ",errors," failed")
	quit(int(errors!=0))
