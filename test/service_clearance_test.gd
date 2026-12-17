extends SceneTree
## Measure the issued deck and the generated service lines, including
## the actual sag and the irregularity of each span. No display needed.
const Map=preload("res://src/map.gd")
const Auger=preload("res://src/auger.gd")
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

class TankMeter extends "res://src/pass_works.gd":
	var terminals:Array[Vector3]=[]
	var low:=INF
	func lead(a:Vector3,end:Vector3,sag:float,r:=.014):
		terminals.append_array([a,end])
		var first:=verts.size()
		super.lead(a,end,sag,r)
		for point in verts.slice(first):low=minf(low,point.y)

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

# The low sample can on Wash gauge can catch a footing when the rider
# banks into the reservoir turn. Use the deployed shoulder on the correct
# side of the lane. The inside of a bend and the outside differ by 1.96 m.
func _reservoir(map:Map):
	var carrier:=Fleet.new().make("bike")
	var kit:=preload("res://src/regulars.gd")
	kit.fit("bike",1,carrier)
	var points:PackedVector3Array=carrier.paint.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var reach:=0.
	# Include the maximum local steering lag on this gentle bend, a
	# suspension trough, braking, and the short dip on a hit.
	for sample:Vector2 in [Vector2(-.02,.035),Vector2(.042,.0146),Vector2(-.04,.054),Vector2(.084,.003)]:
		var pose:=Basis.from_euler(Vector3(-.042,-.004,sample.x))
		pose=pose.scaled_local(Vector3(1.,Map.vehicle_height(1.),1.+.05*Map.fit_boost(1.)))
		for p in Transform3D(pose,Vector3.ZERO)*points:
			if p.y+sample.y<.4:reach=maxf(reach,-p.z)
	carrier.free()
	var yard:=Node3D.new()
	var depot:=Depot.new()
	var narrow:=INF
	# Closest kit corner per verge from a full sweep of the issued meshes.
	for order in [[7,"repeater",3,0],[8,"flak",3,1],[9,"mortar",3,0],[11,"comb",3,0],[13,"mortar",3,1],[13,"rack",2,1]]:
		var site:Vector2=map.sites[order[0]-1]
		var deck:=depot.spawn(order[1]+str(order[2]),yard,order[3])
		Depot.lay_out(deck,order[1])
		var part:=deck.get_node("Plinth") as MeshInstance3D
		for full in [false,true]:
			Depot.detail(part,full)
			var outline:=PackedVector2Array()
			var vertices:PackedVector3Array=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for p in (deck.transform*part.transform)*vertices:
				if p.y*Map.tower_scale(1.)<=.4:
					outline.append(site+Vector2(p.x,p.z)*Map.tower_scale(1.))
			var hull:=Geometry2D.convex_hull(outline)
			var gap:=INF
			for j in map.road.size()-1:
				var a:=map.road[j]
				if a.distance_squared_to(site)>13.:continue
				var b:=map.road[j+1]
				var offset:=a.direction_to(b).orthogonal()*map.shoulder
				for k in range(1,hull.size()):
					var pair:=Geometry2D.get_closest_points_between_segments(a+offset,b+offset,hull[k-1],hull[k])
					gap=minf(gap,pair[0].distance_to(pair[1])-reach)
			check(is_finite(gap) and gap>.006,"Pass site %d, %s: %.4f m sample-can clearance"%[order[0],order[1],gap])
			narrow=minf(narrow,gap)
	print("Pass low-carrier clearance at full lean %.4f m"%narrow)
	yard.free()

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
		if at.y>2.53:continue
		var q:=Vector2(at.x,at.z)
		for edge in segments:
			if q.distance_squared_to(edge[0])>6.25:continue
			if q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,edge[0],edge[1]))<1.41*1.41:
				deck=minf(deck,at.y)
				break
	check(wire.size()>150 and clear,map.title+" conductors above grade")
	check(deck>2.53,map.title+" running lane power clearance "+str(deck))

func _pass_feeder(map:Map,meter:PassMeter):
	# A high-point sample can miss a cable through a curve between posts.
	# Here the entire run under the lane must be buried and reach both ends.
	var sub:=PassMeter.new()
	sub._power(map)
	check(meter.wire.is_empty(),"No overhead span or dangling secondary at a decommissioned mast")
	var feet:=[]
	for index in Service.RISERS:
		var site:Vector2=map.SCENERY[index][1]
		var at:=Vector3(site.x,Service.DUCT,site.y)
		feet.append(at)
		var box:=preload("res://src/scenery.gd").new()
		box.make("pole")
		var body:=box.get_child(0) as MeshInstance3D
		var size:=body.mesh.get_aabb()
		var base:=false
		var top:=false
		for p in sub.verts:
			if Vector2(p.x,p.z).distance_to(site)>.11:continue
			if absf(p.y-Service.DUCT)<.001:base=true
			if p.y>.19 and p.y<.27:top=true
		check(size.position.y<-.05 and size.end.y<.89 and top and base,"Cabinet reaches its footing and duct at "+str(site))
		box.free()
	var crossing:=false
	for i in range(0,sub.verts.size(),3):
		for j in 3:
			var a:=sub.verts[i+j]
			var b:=sub.verts[i+(j+1)%3]
			if a.distance_to(feet[2])<.08 and b.distance_to(feet[3])<.08 or b.distance_to(feet[2])<.08 and a.distance_to(feet[3])<.08:
				crossing=true
	check(crossing and Service.DUCT<-.35,"One continuous duct under the return from cabinet to cabinet")
	# At the coast take-off the cable formerly cut through the pipe.
	var crossings:=[]
	for i in range(0,sub.verts.size(),3):
		var hit=Geometry3D.segment_intersects_triangle(Vector3(-6.04,1.,Service.TRAY),Vector3(-6.04,-.7,Service.TRAY),sub.verts[i],sub.verts[i+1],sub.verts[i+2])
		if hit!=null:crossings.append(hit.y)
	check(crossings.size()>=2 and crossings.max()<-.35,"Cable passes under the coast take-off")
	for terminal in Service.TERMINALS:
		var seen:=false
		for point in sub.verts:
			if point.distance_to(terminal)<.06:seen=true
		check(seen,"Service tail reaches "+str(terminal))
	var walk:=true
	for point in sub.verts:
		if point.y>.065 and point.x>3. and point.x<7. and point.z>8. and point.z<12.:
			if map.distance_to_road(Vector2(point.x,point.z))<1.17:walk=false
	check(walk,"No raised electrical fitting, pipe marker or wire in the east lane")
	for pair in Service.ROAD_SLEEVES:
		for end in 2:
			var target:Vector2=pair[end].move_toward(pair[1-end],.48)
			var marker:=false
			for point in sub.verts:
				if point.y>.11 and Vector2(point.x,point.z).distance_to(target)<.177:marker=true
			check(marker,"Matching water crossing plate at "+str(target))

func _scale(map:Map):
	var tanker:=Fleet.new().make("hauler")
	var size:=tanker.paint.get_aabb().size
	check(Service.BED>size.x+1. and Service.TRACK>size.z+.68,"Whole Bowser fits including the folded crane")
	tanker.free()
	var sites:=[Vector2(-24.12,-2.138),Vector2(8.47,10.11),Vector2(-21.12,8.512)]
	check(Service.WEIGHBRIDGES.size()==sites.size(),"Ticket, south and depot scales retained")
	for i in Service.WEIGHBRIDGES.size():
		var footprint:Rect2=Service.WEIGHBRIDGES[i]
		var site:=footprint.get_center()
		check(site.is_equal_approx(sites[i]) and not map.buildable(site),"Keep scale in the lane at "+str(site))
		var steel:=Service.new()
		steel._scale(footprint)
		var margin:=0.
		var top:=0.
		var flush:=true
		for point:Vector3 in steel.verts:
			var plan:=Vector2(point.x,point.z)
			flush=flush and footprint.grow(.001).has_point(plan)
			margin=maxf(margin,_distance(plan,map.spans))
			top=maxf(top,point.y)
		check(flush and margin<1.09 and top<.05,"Scale %d flush within footprint and lane, %.3f m"%[i+1,margin])
		check(not steel.colors.has(Service.LINEN),"No white stop bars at "+str(site))
		var along:=0.
		var nearest:=INF
		for j in map.road.size():
			var gap:=map.road[j].distance_to(site)
			if gap<nearest:
				nearest=gap
				along=map.distances[j]
		var tread:={"grade":0,"distance":along-6.,"length":1.55}
		check(not Auger.clear_run(map,tread),"Dig cannot end beneath scale "+str(i+1))
		tread.distance=along+1.99
		check(not Auger.clear_run(map,tread),"Rear tread must clear scale "+str(i+1))
		if i<2:
			tread.distance=along+3.1
			check(Auger.clear_run(map,tread),"No dig lock beyond scale "+str(i+1))
	check(absf(Service.CONCRETE.get_luminance()-Color("484340").get_luminance())<.055,"Approach concrete blends into the road")
	var office:=Service.new()
	office._weigh_office()
	var legible:=0
	var gap:=INF
	for i in office.verts.size():
		var at:=office.verts[i]
		var plan:=Vector2(at.x,at.z)
		gap=minf(gap,_distance(plan,map.spans))
		if office.colors[i]==Service.Shop.CHALK and at.y>1.3:legible+=1
	check(legible>40 and gap>1.56,"WEIGH stencil above the ticket window, clear of lane")
	check(not map.buildable(Service.HARD[0].get_center()),"Ticket office reserved")
	var terrain:=preload("res://src/terrain.gd").new()
	var service:=Service.new()
	service.paint(terrain)
	var scale_points:=[]
	for i in service.verts.size():
		if service.colors[i]==Service.CONCRETE:
			var p:=service.verts[i]
			scale_points.append(Vector2(p.x,p.z))
	for footprint:Rect2 in Service.WEIGHBRIDGES:
		var count:=scale_points.filter(func(p):return footprint.grow(.001).has_point(p)).size()
		check(count>8,"Concrete apron built at "+str(footprint.get_center()))
		scale_points=scale_points.filter(func(p):return not footprint.grow(.001).has_point(p))
	check(scale_points.is_empty(),"No extra slabs")
	terrain.free()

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

func _access(map:Map,points:PackedVector3Array):
	# The service routes are open tracks. Check the actual mesh along each
	# approach so a misplaced boom cannot silently return across its mouth.
	for path in Service.TRAILS:
		var clear:=true
		var start:Vector2=path[1]
		var end:Vector2=start.lerp(path[2],.4)
		for point in points:
			if point.y<.18 or point.y>.8:continue
			var q:=Vector2(point.x,point.z)
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q,start,end))<.17:
				clear=false
				break
		check(clear and not map.buildable(start),"Reserved and unobstructed service approach at "+str(start))

func _sleeves(map:Map):
	var terrain:=preload("res://src/terrain.gd").new()
	for pair in Service.ROAD_SLEEVES:
		var near:=[]
		for segment in map.spans:
			if segment[0].distance_squared_to(pair[0])<36.:near.append(segment)
		var start:=terrain.b.verts.size()
		terrain._road_sleeve(pair[0],pair[1])
		var margin:=INF
		for site:Vector2 in pair:
			var bottom:=INF
			var top:=-INF
			for v:Vector3 in terrain.b.verts.slice(start):
				var at:=Vector2(v.x,v.z)
				if at.distance_squared_to(site)>.25:continue
				bottom=minf(bottom,v.y)
				top=maxf(top,v.y)
				if v.y>0.:margin=minf(margin,_distance(at,near))
			check(bottom<-.21 and top>.58 and not map.buildable(site),"Valve and buried take-off at "+str(site))
		check(margin>1.45 and is_finite(margin),"Both valve collars stay off the shoulder, %.3f m"%margin)
	terrain.free()

func _grate_access(map:Map):
	var site:Vector2=map.SCENERY[12][1]
	var fence:=PassMeter.new()
	fence._grate_access(site)
	var jambs:=0
	var clear:=true
	for foot:Vector3 in fence._posts:
		if absf(foot.x-site.x)<.54:jambs+=1
	for i in range(0,fence.verts.size(),3):
		var low:=INF
		var high:=-INF
		for j in 3:
			var x:=fence.verts[i+j].x-site.x
			low=minf(low,x)
			high=maxf(high,x)
		if low<.45 and high>-.45:clear=false
	check(jambs==2 and clear,"No mesh or post intrudes into the 90 cm entrance to the pump grate")
	check(not map.buildable(site+Vector2(0,1.66)),"Grate access stays clear of crew platforms")

func _corner(map:Map):
	var field:=preload("res://src/terrain.gd").new()
	var steel:=PassMeter.new()
	steel.paint(field)
	_access(map,steel.verts)
	_grate_access(map)
	_sleeves(map)
	_pass_feeder(map,steel)
	_bays(map,steel.parked)
	var stock:=0
	for rail in Service.RAILS:stock+=rail[2]+1
	check(steel._posts.size()==stock-2+1,"Two shared yard corners and a split at the grate")
	var pad:Vector2=map.sites[9]
	var spacing:=INF
	for v:Vector3 in steel.verts:
		if v.y>.31 and v.y<1.6:spacing=minf(spacing,pad.distance_to(Vector2(v.x,v.z)))
	check(spacing>.96,"The eastern boiler fence leans away from the work pad, %.3f m"%spacing)
	field.free()

func _tank_link():
	for filters in [false,true]:
		var gauge:=TankMeter.new()
		gauge._tanks(filters)
		var roof:=1.97 if filters else 1.8
		var x:=1.22 if filters else 1.54
		check(gauge.terminals.size()==2 and gauge.low>roof-.052,"One gauge link clears the pump drive")
		for end in gauge.terminals:
			var foot:=false
			var socket:=false
			for p in gauge.verts:
				if Vector2(p.x-end.x,p.z-end.z).length()>.067:continue
				if p.y<roof and p.y>roof-.04:foot=true
				if p.y>end.y+.025:socket=true
			check(absf(absf(end.x)-x)<.13 and foot and socket,"Signal eye bedded on the tank lid")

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
	_tank_link()
	for i in 4:
		var map:=Map.new(i)
		_footings(map)
		if i==0:
			_scale(map)
			_reservoir(map)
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
