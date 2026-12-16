extends SceneTree
## Inspect the geometry submitted by the actual local service builders.
## A wire can clear every road yet miss its post or go through a shed.
const Map=preload("res://src/map.gd")
const Cut=preload("res://src/quarry.gd")
const Salt=preload("res://src/salt.gd")
const Coast=preload("res://src/coast_works.gd")
var checks:=0
var failed:=0

class Survey extends "res://src/fieldworks.gd":
	var spans:=[]
	var conduit:=[]
	var terminals:=PackedVector3Array()
	func pipe(a:Vector3,b:Vector3,r:float,c:Color,sides:=8,end_radius:=-1.0):
		if is_equal_approx(r,.026) and b.y>a.y+1.:conduit.append([a,b])
		if c==PATINA and is_equal_approx(r,.048):terminals.append(a+Y*.13)
		if c==BRASS and is_equal_approx(r,.028):terminals.append(a.lerp(b,.5))
		super.pipe(a,b,r,c,sides,end_radius)
	func lead(a:Vector3,end:Vector3,sag:float,r:=.014):
		var first:=verts.size()
		super.lead(a,end,sag,r)
		spans.append([a,end,verts.slice(first)])
	func seated(tip:Vector3)->bool:
		for pin in terminals:
			if pin.distance_to(tip)<.002:return true
		return false

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func endpoints(label:String,s:Survey,count:int):
	check(s.spans.size()==count,label+" lead count")
	for wire in s.spans:
		for side in 2:
			check(s.seated(wire[side]),label+" loose terminal at "+str(wire[side]))

func clear_above(label:String,s:Survey,index:int,height:float):
	var lowest:=INF
	for v:Vector3 in s.spans[index][2]:lowest=minf(lowest,v.y)
	check(lowest>height,"%s low point %.3f m must clear %.3f m"%[label,lowest,height])

func intake_access(site:Coast):
	var map:=Map.new(3)
	var drive:Array=map.equipment.tracks[2]
	var fittings:={}
	for row in map.SCENERY:
		fittings[row[0]]=Vector3(row[1].x,0.,row[1].y)
	var pipe:=Survey.new()
	site.b=pipe
	site._hall_feed(fittings.hall,fittings.intake)
	var outside:=INF
	var shallowest:=-INF
	var buried:=false
	for point:Vector3 in pipe.verts:
		var at:=Vector2(point.x,point.z)
		var offset:=INF
		for i in range(1,drive.size()):
			offset=minf(offset,at.distance_to(Geometry2D.get_closest_point_to_segment(at,drive[i-1],drive[i])))
		if point.y>.02:outside=minf(outside,offset)
		if offset<.42:
			if point.y<-.17:buried=true
			shallowest=maxf(shallowest,point.y)
	check(outside>.5 and is_finite(outside),"Both risers stand beyond the service drive and its turn")
	check(buried and shallowest<-.149,"Intake feed stays buried across the drive with maintenance on the verges")

func _initialize():
	quit(1)
	var q:=Cut.new(Map.new(1))
	var meter:=Survey.new()
	q.b=meter
	for item in q.map.SCENERY:q.origins[item[0]]=q._at(item[1])
	q._switch_house(q.origins.head)
	endpoints("Switch house",meter,0)
	var foot:=Vector3(2.804,0,1.254)
	var face:Vector3=q.origins.head+foot
	check(meter.conduit.any(func(w):return w[0].is_equal_approx(face) and w[1].is_equal_approx(face+Vector3.UP*1.071)),"Switch house conduit stays on the front wall below the eaves")
	meter=Survey.new()
	q.b=meter
	q._water_and_power()
	endpoints("Slaker",meter,5)
	var end:Vector3=meter.spans[-1][1]-q.origins.slaker
	check(end.z<-.96 and end.y>3.,"Slaker drop must stop above the rear walk, outside the vat")
	q.free()

	var salt:=Salt.new(Map.new(2))
	meter=Survey.new()
	salt.b=meter
	salt._extraction()
	endpoints("Salt siding",meter,6)
	clear_above("Weigh hut roof",meter,-2,1.123)
	var leg:Vector3=salt._at(salt.map.SCENERY[0][1],Salt.BED)
	var eye:Vector3=meter.spans[-1][1]-leg
	check(absf(eye.x+.676)<.02 and absf(eye.z-1.594)<.02 and eye.y>3.07,"Lead above the stationary rear post, clear of the trolley")
	salt.free()

	var works:=Coast.new()
	meter=Survey.new()
	works.b=meter
	works._keeper_feed(Vector3(-24.78,0.,1.52))
	endpoints("Quay",meter,5)
	clear_above("Keeper's roof",meter,-1,1.245)
	for i in [0,2]:
		var inner:=-INF
		var outer:=INF
		for v:Vector3 in meter.spans[i][2]:outer=minf(outer,v.x)
		for v:Vector3 in meter.spans[i+1][2]:inner=maxf(inner,v.x)
		check(outer-inner>.05,"Quay conductors stay on opposite sides of the poles for the whole run")
	intake_access(works)
	works.free()
	print("Service feeds: ",checks," checks, ",failed," failed")
	quit(int(failed>0))
