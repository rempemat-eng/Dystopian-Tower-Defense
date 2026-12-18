extends RefCounted
## Where survey roads share pavement, lay one surface. A road's tyre bands,
## shoulder grit and paint stop at the edge of the road it meets, and the
## corners between arms are paved round instead of meeting in a hard V.
## Only the survey centrelines are read. Traffic lanes and widths are unchanged.
const ASPHALT:=1.07
const SHOULDER:=1.42
const CELL:=2.
# Worn junction surface and the dust at a fillet's outer edge.
const SURFACE:=Color("433f3d")
const DUST:=Color("6f6253")
var roads:Array=[]
var _cells:Array=[]
var fillets:Array[PackedVector2Array]=[]
var _boxes:Array[Rect2]=[]
var _corners:Array=[]

static func survey(map)->Array:
	var paths:=[map.road]
	if map.lower.size()>1:paths.append(map.lower.slice(0,map.lower_distances.bsearch(map.merge)+1))
	if map.third.size()>1:paths.append(map.third.slice(0,map.third_distances.bsearch(map.merge)+1))
	return paths

func _init(paths:Array):
	for path:Array in paths:
		if path.size()<2:continue
		roads.append(path)
		var cells:={}
		for i in path.size()-1:
			var a:Vector2=path[i]
			var b:Vector2=path[i+1]
			for x in range(floori(minf(a.x,b.x)/CELL),floori(maxf(a.x,b.x)/CELL)+1):
				for y in range(floori(minf(a.y,b.y)/CELL),floori(maxf(a.y,b.y)/CELL)+1):
					var key:=Vector2i(x,y)
					if not cells.has(key):cells[key]=PackedInt32Array()
					cells[key].append(i)
		_cells.append(cells)
	_find_corners()

# Distance to a road's centreline. Beyond one cell the answer is INF.
func distance(road:int,p:Vector2)->float:
	var best:=INF
	var path:Array=roads[road]
	var home:=Vector2i(floori(p.x/CELL),floori(p.y/CELL))
	for dx in range(-1,2):
		for dy in range(-1,2):
			var list=_cells[road].get(home+Vector2i(dx,dy))
			if list==null:continue
			for i:int in list:
				var q:=Geometry2D.get_closest_point_to_segment(p,path[i],path[i+1])
				best=minf(best,p.distance_squared_to(q))
	return sqrt(best)

func closest(road:int,p:Vector2)->Vector2:
	var best:=INF
	var at:=Vector2.INF
	var path:Array=roads[road]
	var home:=Vector2i(floori(p.x/CELL),floori(p.y/CELL))
	for dx in range(-1,2):
		for dy in range(-1,2):
			var list=_cells[road].get(home+Vector2i(dx,dy))
			if list==null:continue
			for i:int in list:
				var q:=Geometry2D.get_closest_point_to_segment(p,path[i],path[i+1])
				var d:=p.distance_squared_to(q)
				if d<best:
					best=d
					at=q
	return at

# Distance to another road, or INF where it runs on this road's own
# centreline. Two manifests sharing one entrance are one carriageway.
func apart(road:int,own:int,p:Vector2)->float:
	var d:=distance(road,p)
	if own<0 or d==INF:return d
	var centre:=closest(own,p)
	if centre.is_finite() and distance(road,centre)<.35:return INF
	return d

# The survey road a paved strip belongs to. Stops slice and extend their
# strips, so match on the middle of the strip rather than the array.
func owner(path:Array)->int:
	if path.is_empty():return -1
	var mid:Vector2=path[path.size()/2]
	var best:=-1
	var near:=INF
	for r in roads.size():
		var d:=distance(r,mid)
		if d<near:
			near=d
			best=r
	return best if near<.5 else -1

# 1 inside another road's carriageway or a paved corner, 0 clear of its shoulder.
func weight(p:Vector2,own:int)->float:
	var w:=0.
	for r in roads.size():
		if r==own:continue
		w=maxf(w,1.-smoothstep(ASPHALT-.05,SHOULDER,apart(r,own,p)))
	if w<1.:
		for i in fillets.size():
			if _boxes[i].has_point(p) and Geometry2D.is_point_in_polygon(p,fillets[i]):return 1.
	return w

# Paint ends short of the shoulder of the road it meets.
func clear(p:Vector2,own:int)->bool:
	for r in roads.size():
		if r!=own and apart(r,own,p)<SHOULDER+.24:return false
	return true

static func tone(at:Vector3)->Color:
	var t:=preload("res://src/asphalt.gd")._tone(at,SURFACE,.3)
	return t

# Fade the last quad of a strip into the shared surface where it overlaps
# another road. The lane channel becomes the distance to the nearest
# centreline, which is continuous across the junction, so the site shader
# runs each road's tyre polish up to the other one and lays no shoulder
# grit on the shared pavement.
func blend(batch,count:int,own:int):
	var n:int=batch.verts.size()
	for k in range(n-count,n):
		var v:Vector3=batch.verts[k]
		var p:=Vector2(v.x,v.z)
		var near:=INF
		for r in roads.size():
			if r!=own:near=minf(near,apart(r,own,p))
		var w:=1.-smoothstep(ASPHALT-.05,SHOULDER,near)
		if w<1.:
			for i in fillets.size():
				if _boxes[i].has_point(p) and Geometry2D.is_point_in_polygon(p,fillets[i]):
					w=1.
					near=minf(near,1.)
		if w<=0.:continue
		var c:Color=batch.colors[k]
		var mixed:=c.lerp(tone(v),w)
		if c.a>.51 and c.a<.96:
			mixed.a=.54+.25*minf(1.6,minf((c.a-.54)*4.,near))
		else:
			mixed.a=c.a
		batch.colors[k]=mixed

func _arm_point(path:Array,from:int,step:int,reach:float)->Vector2:
	var at:Vector2=path[from]
	var walked:=0.
	var i:=from
	while i+step>=0 and i+step<path.size():
		var next:Vector2=path[i+step]
		walked+=at.distance_to(next)
		at=next
		i+=step
		if walked>=reach:return at
	return Vector2.INF if walked<reach*.5 else at

func _closest_index(path:Array,p:Vector2)->int:
	var best:=0
	var near:=INF
	for i in path.size():
		var d:=p.distance_squared_to(path[i])
		if d<near:
			near=d
			best=i
	return best

func _find_corners():
	# Crossings of two centrelines and the ends of a road on another.
	var meets:Array[Vector2]=[]
	for a in roads.size():
		for b in range(a+1,roads.size()):
			var pa:Array=roads[a]
			var pb:Array=roads[b]
			for i in pa.size()-1:
				for j in pb.size()-1:
					var hit=Geometry2D.segment_intersects_segment(pa[i],pa[i+1],pb[j],pb[j+1])
					if hit!=null:meets.append(hit)
			for pair in [[pa,b],[pb,a]]:
				for end:Vector2 in [pair[0].front(),pair[0].back()]:
					if distance(pair[1],end)<SHOULDER:meets.append(end)
	var centres:Array[Vector2]=[]
	for m in meets:
		var fresh:=true
		for c in centres:
			if c.distance_to(m)<2.4:
				fresh=false
				break
		if fresh:centres.append(m)
	for c in centres:_corner_fillets(c)

func _corner_fillets(c:Vector2):
	var arms:Array=[]
	for path:Array in roads:
		if distance(roads.find(path),c)>SHOULDER:continue
		var at:=_closest_index(path,c)
		for step in [-1,1]:
			var tip:=_arm_point(path,at,step,2.6)
			if tip==Vector2.INF or tip.distance_to(c)<1.3:continue
			var d:=c.direction_to(tip)
			var duplicate:=false
			for arm in arms:
				if absf(angle_difference(arm,d.angle()))<.14:duplicate=true
			if not duplicate:arms.append(d.angle())
	if arms.size()<2:return
	arms.sort()
	for i in arms.size():
		var a1:float=arms[i]
		var a2:float=arms[(i+1)%arms.size()]
		var gap:=fposmod(a2-a1,TAU)
		if gap<.21 or gap>2.88:continue
		var d1:=Vector2.from_angle(a1)
		var d2:=Vector2.from_angle(a2)
		# Left edge of the first arm meets the right edge of the next one.
		var e1:=c+d1.orthogonal()*-ASPHALT
		var e2:=c-d2.orthogonal()*-ASPHALT
		var k=Geometry2D.line_intersects_line(e1,d1,e2,d2)
		if k==null:continue
		var reach:=minf(2.2,.8/tan(gap*.5))
		if reach<.12:continue
		var p1:Vector2=k+d1*reach
		var p2:Vector2=k+d2*reach
		var curve:=PackedVector2Array([k])
		for s in 9:
			var t:=s/8.
			curve.append(p1*(1.-t)*(1.-t)+k*2.*t*(1.-t)+p2*t*t)
		fillets.append(curve)
		var box:=Rect2(curve[0],Vector2.ZERO)
		for q in curve:box=box.expand(q)
		_boxes.append(box.grow(.05))
		_corners.append([k,curve.slice(1)])

# Pave each corner between the carriageway edges and a rounded outline.
func lay_fillets(batch,height:=.013):
	const Wear=preload("res://src/asphalt.gd")
	for corner in _corners:
		var k:Vector2=corner[0]
		var outer:PackedVector2Array=corner[1]
		var tip:=Vector3(k.x,height,k.y)
		for s in outer.size()-1:
			var o1:=Vector3(outer[s].x,height,outer[s].y)
			var o2:=Vector3(outer[s+1].x,height,outer[s+1].y)
			var i1:=tip.lerp(o1,.55)
			var i2:=tip.lerp(o2,.55)
			_up(batch,[tip,i1,i2],[_paved(tip),_paved(i1),_paved(i2)])
			_up(batch,[i1,o1,o2],[_paved(i1),_edge(o1),_edge(o2)])
			_up(batch,[i1,o2,i2],[_paved(i1),_edge(o2),_paved(i2)])

func _nearest(v:Vector3)->float:
	var near:=INF
	for r in roads.size():near=minf(near,distance(r,Vector2(v.x,v.z)))
	return near

func _paved(v:Vector3)->Color:
	var c:=tone(v)
	c.a=.54+.25*minf(1.,_nearest(v))
	return c

func _edge(v:Vector3)->Color:
	var c:=preload("res://src/asphalt.gd")._tone(v,DUST,1.15)
	return c

# One upward-facing triangle with its own vertex colours.
static func _up(batch,p:Array,c:Array):
	if (p[2]-p[0]).cross(p[1]-p[0]).y<0.:
		p=[p[0],p[2],p[1]]
		c=[c[0],c[2],c[1]]
	batch.triangle(p[0],p[1],p[2],c[0])
	batch.colors[-2]=c[1]
	batch.colors[-1]=c[2]
