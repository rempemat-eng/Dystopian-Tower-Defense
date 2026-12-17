extends SceneTree
## Exercise the real painted meshes in headless mode. In particular the
## grades meet at one seam, and every interactive valve still projects
## inside the radius used to select it.
const Quarry := preload("res://src/quarry.gd")
const Signs := preload("res://src/soft_ground.gd")
const MapDef := preload("res://src/map.gd")
var checks := 0
var failed := 0

func _initialize():
	call_deferred("_run")

func _check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _paint(data:Array,p:Vector3,radius:float,c:Color) -> bool:
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var paint:=c.srgb_to_linear()
	for i in points.size():
		if p.distance_squared_to(points[i])>radius*radius: continue
		var delta:=colors[i]-paint
		if maxf(absf(delta.r),maxf(absf(delta.g),absf(delta.b)))<.005: return true
	return false

func _valid(mesh:Mesh) -> bool:
	var points:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for i in range(0,points.size(),3):
		var n:=(points[i+1]-points[i]).cross(points[i+2]-points[i])
		if not n.is_finite() or n.length_squared()<1e-15:
			return false
	return true

func _covers(mesh:Mesh,map:MapDef) -> bool:
	# Centreline vertices at asphalt height occur on both sides of
	# each lane segment. After the junction only one surface is drawn.
	var points:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var count:={}
	for p in points:
		if absf(p.y-.024)>.0001: continue
		var key:=Vector2i(roundi(p.x*1000.),roundi(p.z*1000.))
		count[key]=count.get(key,0)+1
	for lane in [map.road,map.lower]:
		for i in range(1,lane.size()-1):
			var key:=Vector2i(roundi(lane[i].x*1000.),roundi(lane[i].y*1000.))
			var seam:bool=map.road[i]==map.lower[i] and map.road[i-1]!=map.lower[i-1]
			if count.get(key,0)!=(9 if seam else 6):
				return false
	return true

func _apron_joins(data:Array,map:MapDef):
	var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var merge:=Quarry._at(map.road[map.distances.bsearch(map.merge)])
	var faces:=0
	var reversed:=0
	for i in range(0,verts.size(),3):
		var a:=verts[i]
		if a.distance_squared_to(merge)>4.:continue
		var b:=verts[i+1]
		var c:=verts[i+2]
		# The main carriageway and the two bands of dropped verge.
		if not (is_equal_approx(a.y,.024) or is_equal_approx(a.y,.012)):continue
		if not (is_equal_approx(b.y,.024) or is_equal_approx(b.y,.012)):continue
		if not (is_equal_approx(c.y,.024) or is_equal_approx(c.y,.012)):continue
		faces+=1
		if (c-a).cross(b-a).y<=0.:reversed+=1
	_check(faces>100 and reversed==0,"Scale approach has no folded road faces (%d reversed of %d)"%[reversed,faces])

func _guides(q:Quarry,map:MapDef):
	_check(map.warning_posts[0].y<map.road[46].y-1.5,"High-grade sign clears the LK 02 eave")
	_check(map.warning_posts[-1].distance_to(Vector2(2.22,7.23))>2., "Keep the soft-ground sign clear of the third firing pit, even in projection")
	_check(map.reason(map.warning_posts[-1])!="" and map.reason(Vector2(2.22,7.23))=="","Reserve the relocated footing and keep the crew site")
	var signs:Signs
	for child in q.get_children():
		if child is Signs: signs=child
	var data:=(signs.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)
	for zone in map.SOFT_ZONES:
		for grade in 2:
			if grade and map.road[zone.x]==map.lower[zone.x]: continue
			var lane:=map.route(grade)
			var post:=Signs.warning_anchor(zone,lane,map)
			_check(_paint(data,post+Vector3.UP*.67,.5,Signs.AMBER),"Soft-ground sign at grade %d, segment %d" % [grade,zone.x])
			var mid:int=(zone.x+zone.y)/2
			for side in [-1,1]:
				var edge:Vector3=Signs._point(mid,lane)+Signs.edge(mid,lane)*side
				_check(_paint(data,edge,.86,Signs.AMBER) and _paint(data,edge,.86,Signs.INK),"Striped kerb on both sides of the dive zone")
	for i in map.SPILL_SITES:
		var pipe:=Signs.spill_anchor(i,map)
		var valid:=true
		for p in data[Mesh.ARRAY_VERTEX]:
			if p.distance_squared_to(pipe)>.95*.95: continue
			if map.valve(MapDef.projected_foot(p))!=i:
				valid=false
		_check(_paint(data,pipe,.8,Signs.SLAT) and not _paint(data,pipe,.42,Signs.ENAMEL) and valid,"Water feed projects to a valid spill click")
		var upper:=Signs._point(i,map.road)
		_check(_paint(data,upper,.3,Signs.DROP) and _paint(data,upper,.51,Signs.DRAIN),"Stamped grate covers the actual spill site")
		if map.road[i]!=map.lower[i]:
			var lower:=Signs._point(i,map.lower)
			_check(not _paint(data,lower,.3,Signs.DROP) and not _paint(data,lower,.51,Signs.DRAIN),"No false grate on the lower grade")

func _western_yard(data:Array,map:MapDef,duct:Vector3):
	var overhang:=false
	for v:Vector3 in data[Mesh.ARRAY_VERTEX]:
		var d:=(v-duct).abs()
		if d.x<3.84 and d.z<1.41 and is_equal_approx(v.y,-.034):overhang=true
	_check(not overhang,"No rust-coloured scenery footprint around the clinker drums")
	for s:float in [-1.,1.]:
		_check(_paint(data,duct+Vector3(2.912*s,.01,1.017),.003,map.palette.slate),"Sill ends within the drums")
	# The last road pair belongs on the westbound centreline, one reach
	# before the tank. The associated recovery boards get stop keys.
	_check(map.airfield.piano_keys,"Reserve road chevrons for the carriageway")
	_check(_paint(data,Quarry._at(map.road[-1-MapDef.STEP],.053),.095,Color("d2b78c")),"Last arrows on the asphalt")
	var stop:=Quarry._at(map.sky.back())
	var t:=stop.direction_to(Quarry._at(map.sky[-4]))
	for s:float in [-1.,1.]:
		var n:=t.cross(Vector3.UP)*s
		_check(_paint(data,stop+t*1.714+n*.582+Vector3.UP*.079,.003,Quarry.TIN),"Bevel reaches the slat tops")
		_check(_paint(data,stop+t*2.249+n*.401,.035,Quarry.IVORY),"Glider wing before the landing keys")
		var key:=stop+t*2.674+n*.276
		_check(_paint(data,key,.06,Quarry.IVORY) and map.reason(Vector2(key.x,key.z))=="Glider strip","Landing keys on reserved ground")

func _weather(q:Quarry,map:MapDef):
	# Include the projected height of the tallest wisp. Quarry weather
	# belongs only above the rock faces and clear of traffic.
	var safe:=true
	for i in Quarry.RIMS.size():
		for j in Quarry.WISPS:
			for step in 17:
				var p:=Quarry._gust(i,j,step/16.)
				var z:=MapDef.projected_foot(p).y
				if z>=map.bounds.position.y-.65 and z<=map.bounds.end.y+.65: safe=false
	_check(safe,"Bench gusts stay outside the projected building area")
	for i in q.kilns.size():
		var start:=q._plume(i,0.)
		var end:=q._plume(i,1.)
		_check(start.distance_to(q.kilns[i])<.25 and end.y>start.y and end.x>start.x,"Each kiln vents from its mouth and drifts downwind")
	_check(q.haze.multimesh.instance_count==Quarry.RIMS.size()*Quarry.WISPS+q.kilns.size()*Quarry.PUFFS,"Weather shares one fixed-size instance buffer")

func _lighting(q:Quarry):
	var camera:=Camera3D.new()
	camera.environment=Environment.new()
	var sun:=DirectionalLight3D.new()
	q.add_child(camera)
	q.add_child(sun)
	q.light(sun,camera)
	var fill:=camera.environment.ambient_light_color
	_check(fill.b>fill.r and sun.light_color.r>sun.light_color.b and sun.position.x<0,"Cold quarry fill with a warm western key on the crew")
	_check((-sun.basis.z).is_equal_approx(-sun.position.normalized()),"Raking light points into the cut")
	camera.free()
	sun.free()

func _motion(q:Quarry):
	q.advance(3.25)
	var home:=[q.loads.front().position,q.carts.position,q.rollers.front().rotation,q.sparks.multimesh.get_instance_transform(0)]
	q.advance(4.75)
	_check(q.loads[0].position!=home[0] and q.carts.position!=home[1] and q.rollers[0].rotation!=home[2],"Belt, ore train and hopper move on the game clock")
	var axis:=q.belt_base.direction_to(q.belt_top)
	var normal:=axis.cross(Vector3.UP).normalized().cross(axis)
	for load in q.loads:
		var low:=INF
		for point:Vector3 in load.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			low=minf(low,(load.transform*point-q.belt_base).dot(normal))
		_check(absf(low-.06)<.0005,"Lowest rock edge rests on the belt face")
		var target:=Geometry3D.get_closest_point_to_segment(load.position-Vector3.UP*.18,q.belt_base,q.belt_top)
		_check(load.position.distance_to(target+Vector3.UP*.18)<.001,"Cargo stays on its inclined belt")
	q.advance(3.25)
	_check(home==[q.loads.front().position,q.carts.position,q.rollers.front().rotation,q.sparks.multimesh.get_instance_transform(0)],"Clock rewind restores the same machinery and particles")

func _haul_roads(map:MapDef):
	const Queue = preload("res://src/grade_traffic.gd")
	var bars:Array[Vector2]=[]
	for grade in 2:
		var lane:=map.route(grade)
		var lengths:=map.lengths(grade)
		var seam:=lengths.bsearch(map.merge)
		bars.append(lane[lengths.bsearch(map.merge-Queue.THROAT)])
		var radius:=INF
		var obstacle:=INF
		for i in range(1,lane.size()-1):
			# The unstriped apron is a junction, not an offset bend.
			if i!=seam:
				var u:=lane[i-1]-lane[i]
				var v:=lane[i+1]-lane[i]
				if absf(u.cross(v))>1.e-8:
					radius=minf(radius,u.length()*v.length()*(u-v).length()/(2.*absf(u.cross(v))))
			for item in map.SCENERY:
				if item[0]=="tow_bay":continue # Flat gravel widens the shoulder.
				var delta:Vector2=(lane[i]-item[1]).rotated(item[3]).abs()-item[2]
				obstacle=minf(obstacle,delta.max(Vector2.ZERO).length())
		_check(radius>1.65,"The gravel skirt can follow every bend without folding")
		_check(obstacle>1.65,"Through route avoids all solid service structures")
	_check(bars[0].distance_to(bars[1])>3.,"Opposite queues stop clear of each other")
	var first:=map.distances.bsearch(map.merge+Queue.SCALE_ENTRY)
	var last:=map.distances.bsearch(map.merge+Queue.SCALE_ENTRY+Queue.SCALE_LENGTH)
	var alignment:=true
	for i in range(first,last):
		var p:=map.road[i]
		alignment=alignment and Geometry2D.get_closest_point_to_segment(p,map.road[first],map.road[last]).distance_to(p)<.035
	_check(alignment,"Entire scale lies on one tangent beyond the merge")
	for p in [Vector2(16.2,3.),Vector2(20.2,11.95),Vector2(-22.49,9.65),Vector2(-3.47,3.32)]:
		_check(not map.buildable(p),"Keep water main, siding, filling and recovery access clear")

func _bench_and_bars(q:Quarry,data:Array):
	var map:=q.map
	var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var ledge:Vector3=q.origins.terrace
	var stone:=0
	var metal:=0
	for i in verts.size():
		var p:=verts[i]-ledge
		if p.y<.44 or absf(p.x)>2.65 or absf(p.z)>1.27:continue
		# Rock vertices carry the bedding material tag. Nothing needs
		# a post, rail or footing in the middle of this broken face.
		if colors[i].a<.5:stone+=1
		else:metal+=1
	_check(stone>100 and metal==0,"Abandoned bench has no stray posts (%d non-rock vertices)"%metal)
	for grade in 2:
		var lane:=map.route(grade)
		var i:=map.lengths(grade).bsearch(map.merge-Quarry.Scale.THROAT)
		var along:Vector3=Quarry._at(lane[i+1]-lane[i-1]).normalized()
		var across:=along.cross(Vector3.UP)
		var bar:=Quarry._at(lane[i],.052)
		var verge:=bar-along*.82+across*(1.46 if grade==0 else -1.46)
		var floating:=0
		for j in range(0,verts.size(),3):
			var p:=verts[j]
			if p.distance_squared_to(verge)>.25 or colors[j].a<.5 or p.y<.04 or p.y>.08:continue
			var a:=verts[j+1]
			var b:=verts[j+2]
			# The small raised guide lights on the upper approach have
			# supported 114 mm caps. A free-standing slat spans > 200 mm.
			if p.distance_squared_to(a)<.04 and p.distance_squared_to(b)<.04:continue
			if is_equal_approx(p.y,a.y) and is_equal_approx(p.y,b.y):floating+=1
		_check(floating==0,"Grade %d has no unsupported plates above the shoulder"%grade)
		_check(_paint(data,bar+across*.89,.067,Quarry.IVORY),"Real stop bar remains on grade %d"%grade)

func _scale(data:Array,map:MapDef):
	const Queue=Quarry.Scale
	var i:=map.distances.bsearch(map.merge)
	var d:=Quarry._at(map.road[i+26]-map.road[i]).normalized()
	var n:=d.cross(Vector3.UP)
	var at:=Quarry._at(map.road[i],.049)+d*Queue.SCALE_ENTRY
	for side:float in [-1.,1.]:
		var lip:=at+d*(Queue.SCALE_LENGTH if side>0 else 0.)
		var toe:=lip+d*side*Quarry.TAPER-Vector3.UP*(.016 if side>0 else .004)
		for rim:float in [-1.,1.]:
			_check(_paint(data,lip+n*rim*1.02,.001,Quarry.IRON),"Full surveyed length of the live plate")
			_check(_paint(data,toe+n*rim*1.105,.001,Quarry.PLATE),"Fixed flared apron reaches the road")
		_check(toe.y>=.024 and toe.y<=.045 and absf(toe.y-lip.y)/Quarry.TAPER<.04,"The loading lip meets the running surface")
	var shift:=preload("res://src/regulars.gd")._issue_book
	for job in 3:
		var body:Mesh=shift["tipper"+str(job)].body
		var box:=body.get_aabb()
		var reach:=maxf(absf(box.position.x),box.end.x)
		_check(reach<Queue.SCALE_LENGTH*.5+Quarry.TAPER,"Tipper %d on the flared bed"%job)
	_check(map.convoy.X.length<Queue.SCALE_LENGTH+2.*Quarry.TAPER,"The final machine has a supported approach")

func _loading_stands(data:Array,origin:Vector3):
	# A colour sample near the crossing also passes if the stripe is
	# entirely hidden by ballast. Check the actual height and both pipes.
	var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
	var teal:=Quarry.VERDIGRIS.srgb_to_linear()
	var n:=Vector2i.ZERO
	var spans:=0
	var joints:=0
	var black:=0
	for i in range(0,verts.size(),3):
		var a:=verts[i]
		var edge:=verts[i+2]-a
		if absf(a.z-13.72)<.19 and a.y<-.30 and absf(edge.x)>5.28:spans|=1
		if absf(a.x-16.157)<.19 and a.y<-.30 and absf(edge.z)>3.14:spans|=2
		if a.y>.011 and a.y<.04 and absf(colors[i].g-teal.g)<.004 and absf(colors[i].r-teal.r)<.004:
			if a.x>5.3 and a.x<10.8 and absf(a.z-13.72)<.07:n.x+=1
			if a.z>10.5 and a.z<13.8 and absf(a.x-16.157)<.07:n.y+=1
		if a.x<origin.x-.03 or absf(a.z-origin.z)>1.46 or a.x>origin.x+3.2:continue
		if absf(a.y)<.0001 and colors[i].g>.08:joints+=1
		if a.y<-.02 and colors[i].g<.03:black+=1
	_check(n.x>=24 and n.y>=14,"Teal inspection covers visible above ballast and under sleepers")
	_check(spans==3,"Closed buried pipe spans both crossings")
	_check(joints>=24 and not black,"Jointed loading apron replaces the black footing")
	for foot in [Vector3(5.39,.112,13.72),Vector3(10.69,.112,13.72),
			Vector3(16.157,.112,10.56),Vector3(16.157,.112,13.72)]:
		_check(_paint(data,foot,.216,Quarry.OCHRE),"Flanged riser at "+str(foot))

func _run():
	quit(1)
	var map:=MapDef.new(1)
	var q:=Quarry.new(map)
	root.add_child(q)
	var rock:=q.get_node("ChalkAndSteel") as MeshInstance3D
	var data:=rock.mesh.surface_get_arrays(0)
	_scale(data,map)
	_apron_joins(data,map)
	_bench_and_bars(q,data)
	for point in [Vector3(16.157,.006,12.14),Vector3(8.04,.006,13.72)]:
		_check(_paint(data,point,.28,Quarry.VERDIGRIS),"Inspection cover below the rail crossing at "+str(point))
	_check(_covers(rock.mesh,map),"A single unbroken lane on both grades and after the merge")
	for model in q.find_children("*","MeshInstance3D",true,false):
		_check(_valid(model.mesh),"%s has finite non-degenerate triangles" % model.name)
	for entry in map.SCENERY:
		var p:Vector3=q.origins[entry[0]]
		_check(not map.buildable(Vector2(p.x,p.z)),"Reserved space under "+entry[0])
	_haul_roads(map)
	_guides(q,map)
	_loading_stands(data,q.origins.stack)
	_motion(q)
	_lighting(q)
	_western_yard(data,map,q.origins.duct)
	_weather(q,map)
	print("Quarry art: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
