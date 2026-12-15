extends SceneTree
## Measure the issued deck and the generated service lines, including
## the actual sag and the irregularity of each span. No display needed.
const Map=preload("res://src/map.gd")
const Fleet=preload("res://src/fleet.gd")
const Depot=preload("res://src/depots.gd")
const Service=preload("res://src/pass_service.gd")
const OTHER=[null,preload("res://src/quarry.gd"),preload("res://src/salt.gd"),preload("res://src/coast.gd")]
var failed:=0
var checks:=0

class Meter extends "res://src/fieldworks.gd":
	var wire:=PackedVector3Array()
	var parked:=[]
	func park(at:Vector3,yaw:float,kit:int,paint:Color=Yard.SERVICE):
		var first:=verts.size()
		super.park(at,yaw,kit,paint)
		parked.append([verts.slice(first),colors.slice(first)])
	func lead(a:Vector3,end:Vector3,sag:float,r:=.014):
		var first:=verts.size()
		super.lead(a,end,sag,r)
		wire.append_array(verts.slice(first))

class PassMeter extends Service:
	var wire:=PackedVector3Array()
	var parked:=[]
	func park(at:Vector3,yaw:float,kit:int,paint:Color=Yard.SERVICE):
		var first:=verts.size()
		super.park(at,yaw,kit,paint)
		parked.append([verts.slice(first),colors.slice(first)])
	func lead(a:Vector3,end:Vector3,sag:float,r:=.014):
		var first:=verts.size()
		super.lead(a,end,sag,r)
		wire.append_array(verts.slice(first))

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(message)

func _initialize():
	call_deferred("run")

func _distance(point:Vector2,nearby:Array)->float:
	var best:=INF
	for segment in nearby:
		var q:=Geometry2D.get_closest_point_to_segment(point,segment[0],segment[1])
		best=minf(best,point.distance_squared_to(q))
	return sqrt(best)

func _footings(map:Map):
	var depot:=Depot.new()
	var garage:=Node3D.new()
	var near:=[]
	for path in [map.road,map.lower]:
		for j in range(1,path.size()):
			if path[j].distance_to(map.start_site)<4.9:near.append([path[j-1],path[j]])
	var worst:=INF
	for i in 5:
		var level:=1 if not i else 2+(i-1)%2
		var deck:=depot.spawn("repeater"+str(level),garage,0 if i<3 else 1)
		Depot.lay_out(deck,"repeater")
		var plinth:=deck.get_node("Plinth") as MeshInstance3D
		var foot:=INF
		for v:Vector3 in plinth.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var pos:=plinth.transform*v*Map.tower_scale()
			if pos.y>.16:continue
			var at:=map.start_site+Vector2(pos.x,pos.z)
			foot=minf(foot,_distance(at,near))
		check(foot>Service.KERB+.06 and is_finite(foot),"%s issue %d, foot %.3f m"%[map.title,i,foot])
		worst=minf(worst,foot)
	print(map.title,"  nearest Ratchet foot ",snappedf(worst,.001)," m")
	garage.free()

func _power(wire:PackedVector3Array,map:Map):
	var clear:=true
	var deck:=INF
	# Keep the entire cross-section, including the inner side of a bend.
	var segments:=[]
	for path in [map.road,map.lower]:
		for j in range(1,path.size()):segments.append([path[j-1],path[j]])
	var seen:={}
	for at:Vector3 in wire:
		if seen.has(at):continue
		seen[at]=true
		if at.y<.12:clear=false
		if at.y>2.53 and map.id!="deadwater":continue
		var q:=Vector2(at.x,at.z)
		for edge in segments:
			if q.distance_squared_to(edge[0])>6.25:continue
			if q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,edge[0],edge[1]))<1.41*1.41:
				deck=minf(deck,at.y)
				break
	check(wire.size()>150 and clear,map.title+" conductors above grade")
	check(deck>2.53,map.title+" running lane power clearance "+str(deck))
	if map.id=="deadwater":
		check(deck>2.61 and deck<3.,"One live penstock crossing between the two masts")
		print("Penstock cable low point above roadway ",snappedf(deck,.001)," m")

func _scale(map:Map):
	var tanker:=Fleet.new().make("hauler")
	var size:=tanker.paint.get_aabb().size
	check(Service.BED>size.x+1. and Service.TRACK>size.z+.68,"Whole Bowser fits including the folded crane")
	tanker.free()
	for site:Vector3 in Service.CHECKS:
		var steel:=Service.new()
		steel._scale(site,Service.BRASS)
		var margin:=0.
		var top:=0.
		var near:=[]
		for segment in map.spans:
			if segment[0].distance_squared_to(Vector2(site.x,site.z))<16.:near.append(segment)
		for point:Vector3 in steel.verts:
			var d:=_distance(Vector2(point.x,point.z),near)
			margin=maxf(margin,d)
			top=maxf(top,point.y)
		check(margin<1.09 and top<.05,"Recessed scales inside the shoulder at %s, %.3f m"%[site,margin])

func _bays(map:Map,fleet:Array):
	const Ticket=preload("res://src/dispatch.gd")
	var issued:={"deadwater":1,"limekiln":3,"salt":3,"coast":0}
	check(fleet.size()==issued[map.id],map.title+" parked vehicles surveyed")
	if not fleet:return
	for truck in fleet:
		var inks:PackedColorArray=truck[1]
		check(inks.has(Color("80c4b5")) and not inks.has(Ticket.RUST),map.title+" parked vehicle belongs to the Union")
	if map.id=="deadwater":
		var yard:Array=map.SCENERY[5]
		var start:Vector2=yard[1]
		var pivot:=Transform3D(Basis(Vector3.UP,yard[3]),Vector3(start.x,0,start.y))
		var truck:=preload("res://src/scenery.gd").new()
		truck.make("wreck")
		var part:=truck.get_node("wreck") as MeshInstance3D
		var box:=part.get_aabb()
		check(box.size.x<2.59 and box.end.y<.62 and box.size.z<1.23,"Truck and trestles stay inside the repair apron")
		fleet.append([pivot*part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]])
		truck.free()
	# Use the generated panels and mirrors at each real parking angle.
	# Include the edges of their convex hull as well as their corners.
	var edge:=INF
	for truck in fleet:
		var points:=PackedVector2Array()
		for v:Vector3 in truck[0]:points.append(Vector2(v.x,v.z))
		var hull:=Geometry2D.convex_hull(points)
		for path in [map.road,map.lower]:
			for j in range(1,path.size()):
				for k in range(1,hull.size()):
					var q:=Geometry2D.get_closest_points_between_segments(hull[k-1],hull[k],path[j-1],path[j])
					edge=minf(edge,q[0].distance_to(q[1]))
	check(edge>1.35 and is_finite(edge),"%s staff and shoulder gap %.3f m"%[map.title,edge])
	print(map.title," parked clearance ",snappedf(edge,.001)," m")

func _corner(map:Map):
	var field:=preload("res://src/terrain.gd").new()
	var steel:=PassMeter.new()
	steel.paint(field)
	_power(steel.wire,map)
	_bays(map,steel.parked)
	var stock:=0
	for rail in Service.RAILS:stock+=rail[2]+1
	check(steel._posts.size()==stock-2,"One terminal per return at the repair yard and boiler corner")
	var pad:Vector2=map.sites[9]
	var spacing:=INF
	for v:Vector3 in steel.verts:
		if v.y>.31 and v.y<1.6:spacing=minf(spacing,pad.distance_to(Vector2(v.x,v.z)))
	check(spacing>.96,"The eastern boiler fence leans away from the work pad, %.3f m"%spacing)
	field.free()

func _joint():
	# A capped tube has no open edges or hidden end caps at each bend.
	var meter:=Meter.new()
	meter.lead(Vector3(-4,3,1),Vector3(3,2.9,2),.481)
	var edges:={}
	var smooth:=true
	var directions:={}
	for i in range(0,meter.verts.size(),3):
		for j in 3:
			var a:=meter.verts[i+j]
			var z:=meter.verts[i+(j+1)%3]
			var key:=[a,z] if a<z else [z,a]
			edges[key]=edges.get(key,0)+1
			if i>=12 and i<meter.verts.size()-12:
				if directions.has(a) and directions[a]!=meter.normals[i+j]:smooth=false
				directions[a]=meter.normals[i+j]
	check(edges.size()>300 and edges.values().all(func(n):return n==2),"Jacket is a closed continuous skin")
	check(smooth,"Same radial normal through every conductor joint")

func run():
	quit(1)
	_joint()
	for i in 4:
		var map:=Map.new(i)
		_footings(map)
		if i==0:
			_scale(map)
			_corner(map)
		else:
			var district=OTHER[i].new(map)
			var meter:=Meter.new()
			district.b=meter
			root.add_child(district)
			_power(meter.wire,map)
			_bays(map,meter.parked)
			district.free()
	print("Service survey: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
