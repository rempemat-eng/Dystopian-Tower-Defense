extends SceneTree
## Ground dressing survey for one regional stop. Read every scenery triangle,
## find open ground and its height, classify it with the stop's own build
## rules, then place low dressing. Writes one JSON file for
## tools/dressing_pack.py. Run headless from the project root:
##   godot --headless -s tools/dressing_survey.gd -- SITE OUT.json
const CELL:=.25
const WATER:=["water","flood","wash","harbour","sea","liquid","pool","flow","ice","steam","rain","glow"]

func _initialize():
	var d:=Survey.new()
	root.add_child.call_deferred(d)
	d.go.call_deferred()

class Survey extends Node:
	var origin:Vector2
	var size:Vector2i
	var low:PackedFloat32Array
	var high:PackedFloat32Array
	var wall:PackedByteArray
	var wet:PackedByteArray
	var water_top:PackedFloat32Array
	var tint:PackedColorArray

	func cell(p:Vector2)->Vector2i:return Vector2i(floori((p.x-origin.x)/CELL),floori((p.y-origin.y)/CELL))
	func index(c:Vector2i)->int:return -1 if c.x<0 or c.y<0 or c.x>=size.x or c.y>=size.y else c.y*size.x+c.x
	func centre(c:Vector2i)->Vector2:return origin+(Vector2(c)+Vector2(.5,.5))*CELL

	func go():
		var tree=get_tree()
		var args:=OS.get_cmdline_user_args()
		var site:String=args[0]
		preload("res://src/regional/dressing.gd").enabled=false
		tree.set_script(load("res://src/regional/%s/play.gd"%site))
		tree.preset=1
		tree.prefs.auto_graphics=false
		tree._boot()
		await tree.process_frame
		var g=tree.g
		tree.rigs.sync(g,0.)
		var scenery:Node3D=tree.rigs.scenery
		var meshes:Array=scenery.find_children("*","MeshInstance3D",true,false)
		# Work in the stop's own coordinates. The site is stretched along Z
		# for the camera, while roads and plots use the survey plan.
		var local:=scenery.global_transform.affine_inverse()
		# Extent of the fixed ground.
		var box:=AABB()
		var first:=true
		for m:MeshInstance3D in meshes:
			if not m.mesh:continue
			var b:AABB=(local*m.global_transform)*m.get_aabb()
			if b.size.length()>200.:continue
			box=b if first else box.merge(b)
			first=false
		origin=Vector2(maxf(box.position.x,-40.),maxf(box.position.z,-30.))
		var far:=Vector2(minf(box.end.x,40.),minf(box.end.z,30.))
		size=Vector2i(ceili((far.x-origin.x)/CELL),ceili((far.y-origin.y)/CELL))
		var n:=size.x*size.y
		low.resize(n);low.fill(INF)
		high.resize(n);high.fill(-INF)
		wall.resize(n);wall.fill(0)
		wet.resize(n);wet.fill(0)
		water_top.resize(n);water_top.fill(-INF)
		tint.resize(n);tint.fill(Color(0,0,0,0))
		var triangles:=0
		for m:MeshInstance3D in meshes:
			if not m.mesh:continue
			var xf:=local*m.global_transform
			var water:=false
			var mat=m.material_override
			if mat is ShaderMaterial and mat.shader:
				var path:String=mat.shader.resource_path.to_lower()
				for w in WATER:if w in path:water=true
			for s in m.mesh.get_surface_count():
				var arrays:=m.mesh.surface_get_arrays(s)
				var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
				var cols=arrays[Mesh.ARRAY_COLOR]
				var idx=arrays[Mesh.ARRAY_INDEX]
				var count:int=idx.size() if idx else verts.size()
				for t in range(0,count-2,3):
					var ia:int=idx[t] if idx else t
					var ib:int=idx[t+1] if idx else t+1
					var ic:int=idx[t+2] if idx else t+2
					var shade:=Color(0,0,0,0)
					if cols and cols.size()==verts.size():
						shade=((cols[ia]+cols[ib]+cols[ic])/3.).linear_to_srgb()
						shade.a=1.
					_triangle(xf*verts[ia],xf*verts[ib],xf*verts[ic],water,shade)
					triangles+=1
		# Water counts where it is the visible surface, not where a sea
		# plane runs on under a quay deck.
		for i in n:
			if water_top[i]>-INF and (high[i]==-INF or water_top[i]>high[i]-.03):wet[i]=1
		# Classify open cells.
		var roads:=[g.map.road,g.map.lower,g.map.third]
		var open:=PackedByteArray()
		open.resize(n)
		for i in n:
			if wet[i] or wall[i] or low[i]==INF or high[i]-low[i]>.12:continue
			open[i]=1
		# Keep ground reachable from a road shoulder without a step. A flat
		# roof or a tank lid is open and level but never connected.
		var reach:=PackedByteArray()
		reach.resize(n)
		var queue:=PackedInt32Array()
		for path:Array in roads:
			if path.size()<2:continue
			for k in path.size():
				var at:Vector2=path[k]
				var dir:Vector2=path[maxi(k-1,0)].direction_to(path[mini(k+1,path.size()-1)])
				for side:float in [-1.,1.]:
					var j:=index(cell(at+dir.orthogonal()*side*1.8))
					if j>=0 and open[j] and not reach[j]:
						reach[j]=1
						queue.append(j)
		var head:=0
		while head<queue.size():
			var i:int=queue[head]
			head+=1
			var c:=Vector2i(i%size.x,i/size.x)
			for step:Vector2i in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				var j:=index(c+step)
				if j<0 or reach[j] or not open[j] or absf(low[j]-low[i])>.06:continue
				reach[j]=1
				queue.append(j)
		open=reach
		# Keep half a metre from any structure, water or step in the ground.
		var clear:=open.duplicate()
		for i in n:
			if open[i]:continue
			var c:=Vector2i(i%size.x,i/size.x)
			for dx in range(-2,3):
				for dy in range(-2,3):
					var j:=index(c+Vector2i(dx,dy))
					if j>=0:clear[j]=0
		# Distance to the nearest survey road, stamped segment by segment.
		var road_d:=PackedFloat32Array()
		road_d.resize(n)
		road_d.fill(INF)
		for path:Array in roads:
			if path.size()<2:continue
			for k in path.size()-1:
				var a:Vector2=path[k]
				var b:Vector2=path[k+1]
				var lo:=cell(Vector2(minf(a.x,b.x),minf(a.y,b.y))-Vector2(2.8,2.8))
				var hi:=cell(Vector2(maxf(a.x,b.x),maxf(a.y,b.y))+Vector2(2.8,2.8))
				for x in range(maxi(lo.x,0),mini(hi.x,size.x-1)+1):
					for y in range(maxi(lo.y,0),mini(hi.y,size.y-1)+1):
						var q:=centre(Vector2i(x,y))
						var j:=y*size.x+x
						road_d[j]=minf(road_d[j],q.distance_to(Geometry2D.get_closest_point_to_segment(q,a,b)))
		var rng:=RandomNumberGenerator.new()
		rng.seed=hash(site)
		var items:=[]
		var kinds:={}
		var reasons:={}
		for i in n:
			if not clear[i]:continue
			var c:=Vector2i(i%size.x,i/size.x)
			var p:=centre(c)
			var road:float=road_d[i]
			if road<1.62:continue
			var reason:String=g.map.reason(p)
			reasons[reason]=reasons.get(reason,0)+1
			var zone:="build" if reason=="" else ("verge" if road<g.map.clearance+.05 else "open")
			for site_point in g.map.sites:
				if p.distance_to(site_point)<1.15:zone="plot"
			if zone=="plot":continue
			kinds[zone]=kinds.get(zone,0)+1
			var t:Color=tint[i]
			items.append([zone,snappedf(p.x,.001),snappedf(high[i],.001),snappedf(p.y,.001),snappedf(road,.01),t.to_html(false),reason])
		var out:={"site":site,"cell":CELL,"origin":[origin.x,origin.y],"triangles":triangles,"zones":kinds,"reasons":reasons,"cells":items,"sites":g.map.sites.map(func(q):return [q.x,q.y]),"bounds":[g.map.bounds.position.x,g.map.bounds.position.y,g.map.bounds.end.x,g.map.bounds.end.y]}
		var f:=FileAccess.open(args[1],FileAccess.WRITE)
		f.store_string(JSON.stringify(out))
		f.close()
		print("SURVEY ",site," triangles ",triangles," open ",kinds," ",reasons)
		tree.quit()

	func _triangle(a:Vector3,b:Vector3,c:Vector3,water:bool,shade:Color):
		var normal:=(b-a).cross(c-a)
		if normal.length_squared()<1e-12:return
		normal=normal.normalized()
		var lo:=cell(Vector2(minf(a.x,minf(b.x,c.x)),minf(a.z,minf(b.z,c.z))))
		var hi:=cell(Vector2(maxf(a.x,maxf(b.x,c.x)),maxf(a.z,maxf(b.z,c.z))))
		var tall:=maxf(a.y,maxf(b.y,c.y))-minf(a.y,minf(b.y,c.y))
		var flat:=absf(normal.y)>.62
		if not flat and tall<.03:flat=true
		# Pebbles, kerbs and decals already on the ground are not obstacles.
		# Only something standing more than 12 cm proud blocks dressing.
		if not flat and maxf(a.y,maxf(b.y,c.y))<.12:return
		var pa:=Vector2(a.x,a.z)
		var pb:=Vector2(b.x,b.z)
		var pc:=Vector2(c.x,c.z)
		for x in range(maxi(lo.x,0),mini(hi.x,size.x-1)+1):
			for y in range(maxi(lo.y,0),mini(hi.y,size.y-1)+1):
				var i:=y*size.x+x
				var q:=centre(Vector2i(x,y))
				if not flat:
					# Mark only cells the wall actually passes through.
					if Geometry2D.is_point_in_polygon(q,PackedVector2Array([pa,pb,pc])) or _near_edge(q,pa,pb,pc):wall[i]=1
					continue
				if not Geometry2D.is_point_in_polygon(q,PackedVector2Array([pa,pb,pc])):continue
				if water:
					water_top[i]=maxf(water_top[i],_height(q,a,b,c))
					continue
				var h:=_height(q,a,b,c)
				# The top of a layered floor is what shows: road paint,
				# paving or sand over a base slab. Sample the highest flat
				# surface within a step of the floor for colour.
				if h>high[i] and shade.a>0.:tint[i]=shade
				low[i]=minf(low[i],h)
				high[i]=maxf(high[i],h)

	func _near_edge(q:Vector2,a:Vector2,b:Vector2,c:Vector2)->bool:
		for e in [[a,b],[b,c],[c,a]]:
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q,e[0],e[1]))<CELL*.71:return true
		return false

	func _height(q:Vector2,a:Vector3,b:Vector3,c:Vector3)->float:
		var v0:=Vector2(b.x-a.x,b.z-a.z)
		var v1:=Vector2(c.x-a.x,c.z-a.z)
		var v2:=Vector2(q.x-a.x,q.y-a.z)
		var den:=v0.x*v1.y-v1.x*v0.y
		if absf(den)<1e-9:return a.y
		var u:=(v2.x*v1.y-v1.x*v2.y)/den
		var v:=(v0.x*v2.y-v2.x*v0.y)/den
		return a.y+u*(b.y-a.y)+v*(c.y-a.y)
