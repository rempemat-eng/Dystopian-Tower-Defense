extends SceneTree
## Shore access and winter maintenance equipment. The tests use the
## emitted vertices, with vertical checks in metres on the working sites.
const Dock=preload("res://test/frontier/dock/definition.gd")
const Winter=preload("res://test/frontier/thaw/register.gd")
const Port=preload("res://test/frontier/dock/scenery.gd")
const Snow=preload("res://test/frontier/thaw/scenery.gd")
const B=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var checks:=0
var failures:=0

func check(value:bool,note:String):
	checks+=1
	if not value:
		failures+=1
		push_error(note)

func mesh(pts:PackedVector3Array)->TriangleMesh:
	var surface:=TriangleMesh.new()
	surface.create_from_faces(pts)
	return surface

func clearance(b:B,m,margin:float,limit:float):
	var edge:=INF
	var pad:=INF
	var lowest:=INF
	var highest:=-INF
	for v:Vector3 in b.verts:
		lowest=minf(lowest,v.y)
		highest=maxf(highest,v.y)
		var p:=Vector2(v.x,v.z)
		for q:Vector2 in m.sites:pad=minf(pad,q.distance_to(p))
		for q:Vector2 in m.road:edge=minf(edge,q.distance_to(p))
	check(edge>margin,"Carriageway and site details separated by %.3f m"%edge)
	check(pad>limit,"Crew station distance %.3f m"%pad)
	check(lowest<-.035 and highest>.084,"Grounded relief")

func harbour():
	var m=Dock.make().map
	var port:=Port.new(m)
	var rescue:=B.new()
	port._rescue(rescue)
	clearance(rescue,m,1.91,1.08)
	var wall:=mesh(port.fixed_surface.get_child(0).mesh.get_faces())
	for p:Vector3 in Port.RESCUE:
		# Two full rungs above the changing waterline and one near it.
		for i in 4:
			var q:=p+Z*.4-Y*(.163+i*.275)
			for x:float in [-.171,0.,.171]:
				var step:=q+X*x
				check(not wall.intersect_segment(step+Y*.056,step-Y*.056).is_empty(),"Quay rung missing at "+str(step))
		# Test the clear space used to step onto the apron.
		for h:float in [.138,.318,.616,.87]:
			var reach:=p+Y*h
			for x:float in [-.166,0.,.166]:
				var hit=wall.intersect_segment(reach+X*x+Z*.683,reach+X*x-Z*.661)
				check(not hit,"Blocked ladder approach "+str(hit))
		var hook:=p+X*.792-Z*.295+Y*.683
		check(not wall.intersect_segment(hook+X*.277-Z*.152,hook+X*.277+Z*.156).is_empty(),"Rescue float beside the opening")
		check(not wall.intersect_segment(hook+Z*.093,hook+Z*.281),"No paint cap filling the float")
	# New skin should leave the bow's tow line and foredeck clear.
	var skin:=B.new()
	port._ship_skin(skin)
	var stern:=INF
	var bow:=-INF
	for point:Vector3 in skin.verts:
		stern=minf(stern,point.x-Port.SHIP.x)
		bow=maxf(bow,point.x-Port.SHIP.x)
	check(stern> -7.421 and bow<4.728,"Stern stair and bow bollard clear")
	port.free()

func winter():
	var m=Winter.make().map
	var snow:=Snow.new(m)
	var banks:=B.new()
	snow._banks(banks)
	clearance(banks,m,1.49,1.45)
	var frost:=B.new()
	snow._banks(frost)
	check(frost.verts==banks.verts and frost.colors==banks.colors,"Wind pockets are fixed through the shift")
	for s:float in [-1.,1.]:
		var slope:=PackedVector3Array()
		for v:Vector3 in banks.verts:
			if v.z*s>0.:slope.append(v)
		var envelope:=AABB(slope[0],Vector3.ZERO)
		for v in slope:envelope=envelope.expand(v)
		check(envelope.size.x>42. and envelope.size.y>.26,"Wind rumples the verge without a parade of identical banks")
	var boot:=B.new()
	snow._rounds(boot)
	var crest:=-INF
	for v:Vector3 in boot.verts:crest=maxf(crest,v.y)
	check(crest<0. and boot.verts.size()>540,"The patrol trail stays below the road paint")
	for i in 2:
		var cracks:=B.new()
		var center:Vector2=Winter.NORTH if i==0 else Winter.SOUTH
		snow._fracture(cracks,Vector3(center.x,0,center.y),i)
		var furthest:=0.
		for v:Vector3 in cracks.verts:
			var local:=(Vector2(v.x,v.z)-center)/Winter.RADII
			furthest=maxf(furthest,local.length())
		check(furthest<.815,"Cold-water seam stays in the return pond %.3f"%furthest)
		check(snow.open[i].mesh.get_faces().size()>cracks.verts.size(),"Seams ride on the retracting ice mesh")
	for entry in [[Vector3(-23.103,0.,-3.956),5.03,3.319,2.4],[Vector3(23.246,0.,9.669),4.97,2.653,2.126]]:
		var drain:=B.new()
		snow._melt(drain,entry[0],entry[1],entry[2],entry[3])
		var clear:=true
		for v:Vector3 in drain.verts:
			var q:Vector3=v-entry[0]
			if q.x> -1.42 and q.x<.76 and q.y<1.928:clear=false
		check(clear,"Roof drainage leaves the shutter and lintel free")
	snow.free()

func _initialize():
	harbour()
	winter()
	print("Winter and harbour finish: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
