extends SceneTree
## Limekiln Cut. Measure the actual meshes before batching, including the
## loaded wagon envelope and rotating plant throughout a complete cycle.
const Map:=preload("res://src/map.gd")
var checks:=0
var failed:=0

class Meter extends "res://src/fieldworks.gd":
	var lines:=[]
	func pipe(a:Vector3,b:Vector3,r:float,c:Color,sides:=8,end_radius:=-1.):
		if is_equal_approx(r,.137) and minf(a.x,b.x)<-19.:lines.append([a,b,r])
		super.pipe(a,b,r,c,sides,end_radius)

class Site extends "res://src/quarry.gd":
	var depot:=PackedVector3Array()
	var lamps:=PackedVector3Array()
	var yard:=PackedVector3Array()
	var spur:=PackedVector3Array()
	var walks:=[]
	var steps:=[]
	var taps:=[]
	var signs:={}
	func _tag(a:Vector3,w:float,code:String,c:Color):
		var start:=b.verts.size()
		super._tag(a,w,code,c)
		signs[code]=b.verts.slice(start)
	func _walk(a:Vector3,end:Vector3,w:float):
		var start:=b.verts.size()
		super._walk(a,end,w)
		walks.append(b.verts.slice(start))
	func _ladder(at:Vector3,width:Vector3,height:float,tab:=Vector3.ZERO):
		steps.append(at)
		super._ladder(at,width,height,tab)
	func _kiln(p:Vector3,r:float,h:float):
		taps.append([p,r,h])
		super._kiln(p,r,h)
	func _depot(p:Vector3):
		var start:=b.verts.size()
		super._depot(p)
		depot=b.verts.slice(start)
	func _service():
		var start:=b.verts.size()
		super._service()
		yard=b.verts.slice(start)
	func _loading_siding(track:Vector3):
		var start:=b.verts.size()
		super._loading_siding(track)
		spur=b.verts.slice(start)
	func _lamp(p:Vector3,height:float):
		var start:=b.verts.size()
		super._lamp(p,height)
		if p.z>15.:lamps.append_array(b.verts.slice(start))

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func envelope(points:PackedVector3Array)->AABB:
	var box:=AABB(points[0],Vector3.ZERO)
	for p in points:box=box.expand(p)
	return box

func freight(q:Site):
	# Only the x coordinate changes, so testing z covers the entire siding.
	var train:=envelope(q.carts.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	var reserve:=train.position.z-envelope(q.depot).end.z
	check(reserve>.095,"Loaded train clears the depot, its tilted panel and ladder")
	check(not q.lamps.is_empty() and envelope(q.lamps).position.z>train.end.z+.08,"Lamp heads clear passing wagons")
	var bed:=-INF
	var grab:=INF
	for v in q.spur:
		if absf(v.x-19.61)<1. and absf(v.z-11.953)<.56 and v.y<.68:bed=maxf(bed,v.y)
	for v in q.yard:
		if absf(v.x-19.61)<.66 and absf(v.z-11.953)<.53:grab=minf(grab,v.y)
	check(bed>.63 and grab<1.1 and grab-bed>.12,"Lowered grab stops above the second wagon bed")
	print("Train to depot %.3f m, grab to bed %.3f m"%[reserve,grab-bed])

func machinery(q:Site):
	var crusher:Vector3=q.origins.crusher
	var panel:=envelope(q.signs.C3)
	check(panel.position.z-crusher.z>.88,"C3 enamel plate stands forward of the hopper ribs")
	check(envelope(q.signs["05"]).position.y>.216,"Scale office number is above the floor rubble")
	var front:=-INF
	for v in q.yard:
		var p:=v-crusher
		if is_equal_approx(p.y,1.335) and p.z>0.:front=maxf(front,p.z)
	check(front>.68 and q.rollers.size()==2,"Crusher casing and both drive wheels measured")
	for roller in q.rollers:
		var wheel:=envelope(roller.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		# Wheel rotation is about Z, so the closest face holds at every angle.
		check(roller.position.z+wheel.position.z-crusher.z>front+.035,"Rotating rim stands proud of the casing")
	var mouth:Vector3=q.kilns[0]
	var axis:=q.belt_base.direction_to(q.belt_top)
	var entry:=q.belt_top-axis*((q.belt_top.x-mouth.x+.68)/axis.x)
	check(entry.y-.36>mouth.y+.05,"Bottom stringer clears the kiln lip")
	check(q.taps[0][0].distance_to(q.taps[1][0])>(q.taps[0][1]+q.taps[1][1])*1.042,"Separate firebrick foundations")
	var nearest:=INF
	var discharged:=false
	for load in q.loads:
		var rock:PackedVector3Array=load.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for k in 49:
			var place:=q.belt_base.lerp(q.belt_top,k/48.)+Vector3.UP*.18
			for v in rock:
				var d:=place+load.basis*v-mouth
				if Vector2(d.x,d.z).length()<.662:
					nearest=minf(d.y,nearest)
					if k==48 and absf(d.x)<.17:discharged=true
	check(discharged and nearest>.12,"All seven moving limestone loads rise over the rim and discharge over the mouth")

func header(q:Site):
	var reader:=Meter.new()
	q.b=reader
	q._water_and_power()
	var meter:=preload("res://src/receiving.gd").new(q.map,"water")
	var collar:=Vector3(meter.foot.x,.357,13.72)
	var seated:=false
	var raised:=false
	for line in reader.lines:
		var a:Vector3=line[0]
		var b:Vector3=line[1]
		if Geometry3D.get_closest_point_to_segment(collar,a,b).distance_to(collar)<.002:seated=true
		if a.x<-22.65 and a.x>-24.78:
			raised=true
			check(minf(a.y,b.y)-line[2]>.277,"Main crosses above concrete on saddles")
	check(raised and seated,"Final rise occurs after the depot gauge tap")
	meter.free()

func access(q:Site):
	var verified:={}
	for points in q.walks:
		var deck:=envelope(points)
		var at:=deck.get_center()
		if at.distance_to(q.origins.kiln)<2.45:
			check(deck.end.z<q.kilns[2].z-.3,"Inspection walk behind the exhaust stack")
			verified.kiln=true
		if at.distance_to(q.origins.slaker)<3. and deck.size.x>4.:
			if at.z>q.origins.slaker.z:
				check(deck.position.y>.85,"Forward deck above the wash pipe clamps")
				verified.outlets=true
			else:
				check(deck.end.z<q.origins.slaker.z-1.02,"Rear deck behind the return pipes")
				verified.tanks=true
		if at.distance_to(q.origins.duct)<1.9:
			check(deck.position.z>q.origins.duct.z+1.106,"Side walk clear of the cooling drums")
			check(deck.position.x>-23.28,"Cooler platform ends before the truck standpipe")
			verified.cooler=true
	for foot:Vector3 in q.steps:
		if foot.distance_to(q.origins.conveyor)<1.4:
			check(absf(foot.y)<.005,"Belt ladder lands on the ground")
			verified.ladder=true
	check(verified.size()==5,"All service platforms and the belt ladder located")

func _initialize():call_deferred("run")
func run():
	quit(1)
	var q:=Site.new(Map.new(1))
	root.add_child(q)
	freight(q)
	machinery(q)
	access(q)
	header(q)
	q.free()
	print("Quarry clearances: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
