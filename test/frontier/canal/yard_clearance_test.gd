extends SceneTree
## Off-line geometry tests for the two inland trial yards, in world metres.
## Exercise the same batches and moving nodes the 3D view uses.
const Lock=preload("res://src/regional/canal/scenery.gd")
const Paper=preload("res://src/regional/mill/scenery.gd")
const Mill=preload("res://src/regional/mill/register.gd")
const Board=preload("res://src/map.gd")
var failures:=0
var checks:=0

func expect(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failures+=1

func points(node:MeshInstance3D)->PackedVector3Array:
	return node.transform*(node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array)

func envelope(g,skin:PackedVector3Array,height:float):
	# A spatial index keeps long banks and thousands of rock vertices
	# cheap. Include both returns and all sampled spans of the transfer.
	var bins:={}
	for route in [g.map.road,g.map.lower]:
		for i in range(1,route.size()):
			var a:Vector2=route[i-1]
			var b:Vector2=route[i]
			var lo:=Vector2i(((a.min(b)-Vector2.ONE*1.35)*.5).floor())
			var hi:=Vector2i(((a.max(b)+Vector2.ONE*1.35)*.5).floor())
			for x in range(lo.x,hi.x+1):
				for z in range(lo.y,hi.y+1):
					var key:=Vector2i(x,z)
					if not bins.has(key):bins[key]=[]
					bins[key].append([a,b])
	var near:=1.35
	var where:=Vector3.ZERO
	var seen:={}
	for p in skin:
		if p.y<.09 or p.y>height:continue
		var q:=Vector2(p.x,p.z)
		if seen.has(q):continue
		seen[q]=true
		var key:=Vector2i((q*.5).floor())
		if not bins.has(key):continue
		for edge in bins[key]:
			var d:=q.distance_to(Geometry2D.get_closest_point_to_segment(q,edge[0],edge[1]))
			if d<near:
				near=d
				where=p
	print(g.map.title," / narrowest static vertex ",snappedf(near,.001)," m off route at ",where)
	expect(near>1.18,"Footing, decoration or hardware in vehicle envelope at "+str(where))

func ropewalk():
	var g:=Lock.Def.make()
	var plant:=Lock.new(g.map)
	var skin:=points(plant.fixed_surface.get_node("Ropewalk"))
	envelope(g,skin,2.1)
	# Uniform swept volume around the vertical axis, with the hub
	# allowed to mate to the bearing. Includes the extended spoke ends.
	var rotating:=INF
	for v in points(plant.head):
		var q:=v-Lock.WHEEL
		if Vector2(q.x,q.z).length()>.2:rotating=minf(rotating,q.y)
	var stationary:=-INF
	for v in skin:
		var q:=v-Lock.WHEEL
		var radius:=Vector2(q.x,q.z).length()
		if radius>.2 and radius<.61:stationary=maxf(stationary,q.y)
	expect(is_finite(stationary) and is_finite(rotating) and rotating-stationary>.015,"Capstan rotates clear of pedestal and inlet elbow")
	var cart:AABB=Lock.PARTS.get_meta("lock").rear.bounds
	var zextent:=Lock.SPANS.rear*.5*(sin(.46)+cos(.46)*cart.size.z/cart.size.x)
	expect(Lock.LANDING-zextent>.84,"Detached cart settles off the plinth")
	var clear:=INF
	var post:=Lock.Def.PLOTS[0]
	var limit:=INF
	for i in range(35,161):
		var station:float=g.map.traffic.near-i*.1
		var point:=Lock._point(g.map,station,0.)
		var side:=point.direction_to(Lock._point(g.map,station,.1)).orthogonal()
		for offset:float in [-.69,.69]:
			var q:=point+side*offset
			for s in 51:
				var at:=Lock.haul_position(Vector3(q.x,.039,q.y),s*.02)
				clear=minf(clear,Lock.WHEEL.z-at.z-zextent)
				limit=minf(limit,post.distance_to(Vector2(at.x,at.z)))
	print("Capstan apron / nearest plinth centre ",clear," m, cutting post ",limit," m")
	expect(clear>.816 and limit>1.74,"Load must approach from the road and bypass the cutting post")
	expect(not g.map.buildable(Vector2(-4.625,-2.51)),"Keep the landing clear for carts")
	for side:float in [-1.,1.]:
		var b:=Lock.Batch.new()
		Lock._bogie(b,side)
		var bar:=0.
		var lip:=INF
		for v in b.verts:
			var x:=absf(v.x-side*Lock.BOGIE)
			if absf(v.z)>1.:bar=maxf(bar,x)
			elif v.y<Lock.TRACK_Y:lip=minf(lip,x)
		expect(bar>.2 and is_finite(lip) and lip-bar>.012,"Wheel flanges clear the carriage stringer")
	for run in Lock.RUNS:
		var at:=Vector2(run[0].x,run[0].z)
		for site in Lock.Def.SITES:
			var edge:Vector2=(at-site[1]).abs()-site[2]
			expect(maxf(edge.x,edge.y)>-.04,"Service track inside "+site[0])
	for site in Lock.Def.SITES:
		expect(Lock._reserved(site[1]),"Missing debris mask for "+site[0])
	# The main cable has a through run plus two drops. Neither
	# span should see the pins end-on, even on the return bend.
	var lines:=Wires.new()
	plant._pump_feed(lines)
	for i in range(0,4,2):
		var lead:Vector3=lines.pairs[i][0]
		var along:Vector3=lead.direction_to(lines.pairs[i][1])
		var pitch:Vector3=lines.pairs[i+1][0]-lead
		expect(absf(along.cross(pitch).y)>.29,"Two wires on one visual track")
	plant.free()

class Wires extends "res://src/fieldworks.gd":
	var pairs:=[]
	func lead(a:Vector3,end:Vector3,_sag:float,_r:=.014):
		pairs.append([a,end])

func weigh_window(g,plant):
	# Actual footprints at register 1. With the returns open, neither
	# the top hem nor the fixed drive should cover a foot of the scale.
	var kit:=preload("res://src/regional/relief/works.gd").new()
	var at:Vector2=Mill.SITES[1]
	var point:=Vector3(at.x,.02,at.y)
	var facing:float=kit.post_yaw(g.map,at)
	var outside:=0.
	var width:=0.
	for state in [[1,-1],[2,0],[3,0],[2,1],[3,1]]:
		var rig:Node3D=kit.model("decant",state[0],state[1])
		var bed=rig.get_node("Bed")
		var basis:Transform3D=Transform3D(Basis(Vector3.UP,facing),point)*bed.transform
		for j in 8:
			var corner:Vector3=basis*bed.limits.get_endpoint(j)
			outside=maxf(outside,corner.z-at.y)
			width=maxf(width,absf(corner.x-at.x))
		rig.free()
	var before:=Board.pitch
	var minimum:=INF
	for pitch in Board.TILTS:
		Board.pitch=pitch
		for zoom:float in [1.,1.65,2.44,3.]:
			var clearance:=INF
			for node in [plant.panels[1],plant.drums[1],plant.bars[1]]:
				var box:AABB=node.get_aabb()
				for i in 8:
					var edge:Vector3=node.transform*box.get_endpoint(i)
					clearance=minf(clearance,Board.projected_foot(edge,zoom).y-(at.y+outside))
			minimum=minf(minimum,clearance)
			expect(clearance>.025,"Open roller leaves the scale clear, margin %.3f"%clearance)
	Board.pitch=before
	expect(width<.91,"Scale clears the left guide and its bearing")
	print("Mill / minimum projected clearance at weighing station: %.3f metres"%minimum)

func paper():
	var g:=Mill.make()
	var plant:=Paper.new(g.map)
	var skin:=points(plant.fixed_surface.get_node("BleachCourt"))
	# Actual convoy bounds at Fit, including the protective felts.
	var crown:=0.
	# The repair vehicle now flies. Its basket goes above the roof.
	for type in ["press","dray","carrier"]:
		var vehicle:Node3D=Paper.Stock.convoy(type,1) if type!="carrier" else preload("res://src/regional/return/mill_kit.gd").model(type,1,-1)
		for child in vehicle.get_children():
			if child is MeshInstance3D:
				var box:AABB=child.transform*child.get_aabb()
				crown=maxf(crown,box.end.y)
		vehicle.free()
	envelope(g,skin,crown*Board.vehicle_height(1.)+.10)
	var top:=0.
	for v in skin:
		if v.x>24. and v.x<27. and absf(v.z-.92)<1.52:top=maxf(top,v.y)
	expect(top>2.6 and top<3.056,"Receiving canopy must leave sky clearance")
	var gap:=INF
	var wash:=Vector2(-24.99,9.38)
	for p in skin:
		var q:=Vector2(p.x,p.z)-wash
		if q.x>.8 and q.x<1.6 and q.y>.66 and q.y<1.32 and p.y>2. and p.y<2.08:
			gap=minf(gap,q.length()-1.27)
	expect(is_finite(gap) and gap>.12,"Wash valve must clear the tank wall and ladder")
	expect(Paper.PITCH>.576 and absf(Paper.SEAT-.1205-.288*cos(PI/14))<.002,"Band feet seat on the pallet without touching adjacent stock")
	expect(absf(Vector2(.5*Paper.PITCH,Paper.RISE).length()-.567)<.002,"Upper rolls cradle between lower rolls")
	plant.sync_local(g,0.)
	weigh_window(g,plant)
	g.rules.transfer()
	for step in 19:
		plant.sync_local(g,(step+1)/60.)
		for i in 3:
			var drum:MeshInstance3D=plant.drums[i]
			var hem:MeshInstance3D=plant.bars[i]
			var low:=INF
			for corner in points(hem):
				var r:=corner-drum.position
				low=minf(low,Vector2(r.y,r.z).length())
			expect(low>.12,"Hem or latch strikes roller "+str(i))
			for span:Vector3 in [hem.position,drum.position]:
				expect(absf(span.z-g.rules.WINDOWS[i].z)>1.35,"Drying frame overhangs cart lane")
	plant.free()

func _initialize():
	ropewalk()
	paper()
	print("Inland yard clearances: ",checks," checks, ",failures," failed")
	quit(int(failures!=0))
