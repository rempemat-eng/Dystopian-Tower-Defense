extends SceneTree
## Exercise the service lanes separately from the public convoy and
## verify that the new southern basin never displaces a legal mill post.
const Lift=preload("res://test/frontier/canal/scenery.gd")
const Mill=preload("res://test/frontier/mill/scenery.gd")
const Register=preload("res://test/frontier/mill/register.gd")
const Plant=preload("res://test/frontier/west_plant.gd")
var checks:=0
var failures:=0

func check(ok:bool,detail:String):
	checks+=1
	if not ok:
		push_error(detail)
		failures+=1

func glass(site:Node3D,level:MeshInstance3D,rise:float):
	var bounds:=level.mesh.get_aabb()
	check(bounds.size.is_equal_approx(Vector3(.15,.85,.034)),"Regional inspection glass has the shared bore and travel")
	check(is_equal_approx(level.position.y+bounds.position.y,rise+.295),"Glass seated above stand-off")
	check(level.position.y+bounds.end.y<rise+1.16,"Keep the sight line below the nameplate")
	check(level.get_parent()==site,"Level travels separately from the case")

func ladder(mesh:Plant.B,r:float,face:Vector3):
	# Measure both side rails at the top of the access run. Their
	# radial offset gives a shoe room to pass the shell at each rung.
	var left:=INF
	var right:=INF
	for v in mesh.verts:
		if v.y<2.528 or v.y>2.67:continue
		var offset:=v.dot(face.cross(Vector3.UP))
		if absf(offset)<.15 or absf(offset)>.225 or v.dot(face)<r+.08:continue
		var gap:=Vector2(v.x,v.z).length()-r
		if offset<0.:left=minf(left,gap)
		else:right=minf(right,gap)
	check(is_finite(left) and is_finite(right),"Two raised rails follow the face")
	check(absf(left-right)<.005 and left>.128 and left<.179,"Rail cleats have equal radial stand-off")

func _initialize():
	var g:=Register.make()
	var map=g.map
	var start:Vector2=Mill.DRAY_DRIVE.front()
	check(start.distance_to(Register.SHOPS[0][1]+Vector2.DOWN*Register.SHOPS[0][2].y)<.04,"Dray drive meets the loading door")
	check(map.distance_to_road(Mill.DRAY_DRIVE.back())<.41,"Dray drive enters the return")
	for lane in [Mill.YARD_FEED,Mill.HEAD_DRIVE]:
		check(map.distance_to_road(lane[0])<.41,"Service track meets asphalt")
	var distance:=INF
	for i in range(1,Mill.DRAY_DRIVE.size()):
		for row in [Register.SHOPS[7],Register.SHOPS[10]]:
			for j in 23:
				var point:Vector2=Mill.DRAY_DRIVE[i-1].lerp(Mill.DRAY_DRIVE[i],j/22.)
				var local:Vector2=(point-row[1]).abs()
				var room:=local.length()-1.27 if row[0]=="wash" else (local-Vector2(2.796,.782)).max(Vector2.ZERO).length()
				distance=minf(distance,room)
	check(distance>.775,"Loaded turn clear of tank and stock, gap %.3f"%distance)
	for side:float in [-1.,1.]:
		var bend:=Mill.B.new()
		Plant.pump_elbow(bend,Vector3.ZERO,side)
		var wet:=AABB()
		var dry:=AABB()
		for v in bend.verts:
			if v.y>.15 or v.y< -.1:continue
			if v.z< -.22:
				if dry.size==Vector3.ZERO:dry=AABB(v,Vector3.ONE*.001)
				dry=dry.expand(v)
			elif v.z>.45:
				if wet.size==Vector3.ZERO:wet=AABB(v,Vector3.ONE*.001)
				wet=wet.expand(v)
		check(dry.size.x>.3 and wet.size.x>.2 and absf(dry.get_center().x-wet.get_center().x)>.7,"Suction and discharge legs read separately from all tilts")
		check(maxf(dry.end.x*side,wet.end.x*side)<.532 and minf(dry.position.x*side,wet.position.x*side)>-.823,"Pipe ends clear coping and guard feet")
	var court:=Mill.B.new()
	Plant.wash_return(court)
	var nearest:=INF
	for v in court.verts:
		nearest=minf(nearest,v.z-map.bounds.end.y)
	check(nearest>.775,"Service bridge and return stay south of crew line")
	for site in Register.SITES:
		check(map.buildable(site),"Absorbed suggested crew position at %s"%site)
	# Both supports carry the weight of the winding shaft. The lead
	# under its front bearing must stay outside the turning drum.
	var works:=Lift.Batch.new()
	Lift._access(works,Vector3.ZERO)
	var gap:=INF
	var ascent:=INF
	var legs:=0
	for p in works.verts:
		if p.x>1.15 and p.y>3.29:ascent=minf(ascent,p.x)
		if p.y<.12:legs+=1
		if absf(p.z)<.679 and absf(p.x)<.64:
			gap=minf(gap,Vector2(p.x,p.y-1.627).length()-.64)
	check(is_finite(ascent) and ascent>1.2365,"Ladder must be outside winding house eaves")
	check(legs>0,"Ground shoes under service ladder")
	check(gap>.04,"Cable feed clears the winding drum")
	var lock:=Lift.Def.make()
	for i in Lift.RUNS.size():
		var contact:Vector3=Lift.RUNS[i][1]
		check(lock.map.distance_to_road(Vector2(contact.x,contact.z))<1.19,"Detached branch "+str(i))
	var pump:=Mill.new(g.map)
	glass(pump,pump.gauge,0.)
	var cylinder:=Mill.B.new()
	pump._vessel(cylinder,Vector3.ZERO,1.27,2.38,Mill.RUST)
	ladder(cylinder,1.27,Vector3.BACK)
	pump.free()
	var wharf:=Lift.new(lock.map)
	glass(wharf,wharf.level,.145)
	var tank:=Lift.Batch.new()
	var axis:=(Vector3.BACK+Vector3.RIGHT*.237).normalized()
	wharf._tank(tank,Vector3.RIGHT*3.,2.472,Lift.TEAL)
	for i in tank.verts.size():tank.verts[i]-=Vector3.RIGHT*3.
	ladder(tank,.961,axis)
	check(is_equal_approx(wharf.lens.position.y,.145+Plant.TOP),"Lock repeater seated inside lens bail")
	wharf.free()
	print("Western loading yards: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
