extends SceneTree
## Numerical close-up checks for seams on inclined paint, spalls, oil and tar.
const Asphalt = preload("res://src/asphalt.gd")
var failures:=0
var checks:=0

func _check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func _paint(end:Vector3):
	var b:=Asphalt.Batch.new()
	Asphalt.stripe(b,Vector3.ZERO,end,.093,Color.WHEAT)
	_surface(b,"Inclined paint")
	var again:=Asphalt.Batch.new()
	Asphalt.stripe(again,Vector3.ZERO,end,.093,Color.WHEAT)
	_check(b.verts==again.verts and b.colors==again.colors,"Wear stays fixed on replay")
	var seen:={}
	var slices:={}
	var coherent:=true
	var valid:=true
	var blunt:=true
	var completed:=0
	var axis:=end.normalized()
	var normal:=axis.cross(Vector3.UP).normalized()
	for i in b.verts.size():
		var p:=b.verts[i]
		if seen.has(p):
			if not seen[p].is_equal_approx(b.colors[i]):coherent=false
			completed+=1
		seen[p]=b.colors[i]
		var t:=roundi(p.dot(axis)*100.)
		var offset:=normal.dot(p)
		if i%6==0:
			# At either end a flake still has at least 40 mm of this
			# 93 mm stripe. Narrower tips looked like triangular slits.
			if normal.dot(b.verts[i+4]-p)<.04 or normal.dot(b.verts[i+2]-b.verts[i+1])<.04:
				blunt=false
		# Fragments attached inside a stripe don't define the outside edge.
		if absf(offset)>.031:
			var key:=Vector2i(t,signi(signf(offset)))
			if slices.has(key) and absf(offset-slices[key])>.00001:coherent=false
			slices[key]=offset
		if b.normals[i].y<.92:valid=false
	_check(completed>130 and seen.size()>90 and slices.size()>90,"Long strip retains chipped edges and shared joins")
	_check(coherent,"Joined paint cuts share width and colour")
	_check(valid,"Only visible, correctly wound paint facets")
	_check(blunt,"Chipped dashes have readable width at both ends")

# Every wear facet must share an edge with another one. A bare three-point
# mark projects as a needle on the lower camera, even at native resolution.
func _surface(b:Asphalt.Batch,what:String,kerb:=false):
	var edge_count:={}
	var faces_up:=true
	for i in range(0,b.verts.size(),3):
		for j in 3:
			var a:=b.verts[i+j]
			var z:=b.verts[i+(j+1)%3]
			var edge:=[a,z] if a<z else [z,a]
			edge_count[edge]=edge_count.get(edge,0)+1
		if kerb and (b.verts[i].y>.07 or b.verts[i].y<.040):continue
		if b.normals[i].y<=0.:faces_up=false
	var loose:=0
	for i in range(0,b.verts.size(),3):
		var joined:=false
		for j in 3:
			var a:=b.verts[i+j]
			var z:=b.verts[i+(j+1)%3]
			if edge_count[[a,z] if a<z else [z,a]]>1:
				joined=true
				break
		if not joined:loose+=1
	_check(b.verts.size()>0 and loose==0,"%s has no loose triangles (%d)"%[what,loose])
	_check(faces_up,"%s has no inverted faces"%what)

func _roads():
	for id in 4:
		var map:=preload("res://src/map.gd").new(id)
		var signs:=preload("res://src/soft_ground.gd").new(map)
		for lane in [map.road,map.lower]:
			if lane.is_empty():continue
			var b:=Asphalt.Batch.new()
			var wear:=Asphalt.new()
			wear.lay(b,lane,.038,Color.SANDY_BROWN,Color.SILVER,418,[32,72,112,146,177,218,278,321])
			_surface(b,"Stop %d wear"%id)
			b=Asphalt.Batch.new()
			for zone in map.SOFT_ZONES:
				signs._wash(b,zone,lane)
			_surface(b,"Stop %d trench kerbs"%id,true)
		signs.free()
	var terrain:=preload("res://src/terrain.gd").new()
	terrain.rng.seed=944
	for size in [.066,.123]:
		terrain._debris(Vector2.ZERO,size,23)
	_surface(terrain.b,"Pass verge")
	var footings:=0
	for pos in terrain.b.verts:
		if pos.y<-.088:footings+=1
	_check(footings>=46*4,"Roadside chips have feet below the lowest sand")
	terrain.free()

func _oil():
	var wear:=Asphalt.new()
	wear.b=Asphalt.Batch.new()
	var clear:=PackedVector3Array()
	wear.rng.seed=218
	wear._oil(Vector2.ZERO,Vector2.DOWN,.042,.1,clear)
	var state:=wear.rng.state
	_check(wear.b.verts.size()>0,"Oil shows on clear asphalt")
	wear.b=Asphalt.Batch.new()
	wear.rng.seed=218
	wear._oil(Vector2.ZERO,Vector2.DOWN,.042,.1,PackedVector3Array([Vector3(-.1,.038,.17)]))
	_check(wear.b.verts.is_empty(),"No oil figure over a fresh pothole repair")
	_check(wear.rng.state==state,"Skipping covered oil preserves later wear")

# The same full-width section belongs to both faces of a tyre print or
# paint seam. Checking triangle winding alone misses the wedge between them.
func _join_geometry():
	var asphalt:=Asphalt.Batch.new()
	var a:=Vector3(1.,.034,.2)
	var mid:=Vector3(2.,.034,.72)
	var z:=Vector3(2.42,.034,1.51)
	var cut:=a.direction_to(z).cross(Vector3.UP)
	Asphalt.stripe(asphalt,a,mid,.059,Color.SANDY_BROWN,a.direction_to(mid).cross(Vector3.UP),cut)
	var seam:=asphalt.verts.size()
	Asphalt.stripe(asphalt,mid,z,.059,Color.SANDY_BROWN,cut,mid.direction_to(z).cross(Vector3.UP))
	_check(asphalt.verts[seam-5]==asphalt.verts[seam] and asphalt.verts[seam-4]==asphalt.verts[seam+4],"Turning paint shares both sides of the cut")
	var tyre:=Asphalt.Batch.new()
	Asphalt.new().tracks(tyre,[Vector2.ZERO,Vector2(2.6,1.1),Vector2(4.4,2.96)],.031,Color("#504942"),Color("#2d2925"),352,true)
	var mates:={}
	var ok:=true
	for i in tyre.verts.size():
		if tyre.normals[i].y<.999:ok=false
		var point:=tyre.verts[i]
		if mates.has(point) and mates[point]!=tyre.colors[i]:ok=false
		mates[point]=tyre.colors[i]
	_check(ok and tyre.verts.size()>70,"Skid cut retains tread shade through the bend")
	var terrain:=preload("res://src/terrain.gd").new()
	terrain.rng.seed=944
	terrain._road(terrain.Map.road,486,506)
	var paving:={}
	var matched:=0
	ok=true
	for i in terrain.b.verts.size():
		var p:=terrain.b.verts[i]
		if not (is_equal_approx(p.y,-.066) or is_equal_approx(p.y,-.01) or is_equal_approx(p.y,.018) or is_equal_approx(p.y,.027)):continue
		var material:=[terrain.b.colors[i],terrain.b.normals[i]]
		if paving.has(p):
			matched+=1
			if paving[p]!=material:ok=false
		paving[p]=material
	_check(matched>900 and ok,"Eastern cut uses common camber shading across the diagonal and adjoining surfaces")
	terrain.free()

func _kerb_mounts():
	const Signs:=preload("res://src/soft_ground.gd")
	for id in 4:
		var road:=preload("res://src/map.gd").new(id)
		var signs:=Signs.new(road)
		for lane in [road.road,road.lower]:
			if lane.is_empty():continue
			var edges:={}
			var wash:=Asphalt.Batch.new()
			for zone in road.SOFT_ZONES:signs._wash(wash,zone,lane)
			for i in range(0,wash.verts.size(),3):
				if minf(wash.verts[i].y,minf(wash.verts[i+1].y,wash.verts[i+2].y))>0.:continue
				for k in 3:
					var at:=wash.verts[i+k]
					if at.y>.024:edges[Vector2(at.x,at.z)]=true
			var secure:=true
			for zone in road.SOFT_ZONES:
				for i in range(zone.x,zone.y+1):
					var n:=Signs.edge(i,lane)
					for s:float in [-1.,1.]:
						var bed:=Signs._point(i,lane)+n*.9*s
						if not edges.has(Vector2(bed.x,bed.z)):secure=false
			_check(secure,road.title+" has a buried lip under both castings")
		signs.free()

func _survey():
	for reverse in [false,true]:
		var b:=Asphalt.Batch.new()
		var prev:=[]
		var row:=[]
		for x in [-1.4,-.54,0.,.54,1.4]:
			prev.append(Vector3(x,0.,0.))
			row.append(Vector3(x,.2,1.))
		for j in 4:Asphalt.panel(b,prev,row,j,Color.GRAY,reverse)
		var coherent:=true
		for i in b.verts.size():
			var d:float=(b.colors[i].a-.54)*4.
			if absf(d-absf(b.verts[i].x))>.001:coherent=false
		_check(coherent and b.verts.size()==24,"Wheel wear follows the surveyed centre on both sides and inclines")
		prev[0].y-=.14
		row[0].y-=.14
		Asphalt.panel(b,prev,row,0,Color.WHITE,reverse)
		_check(b.colors[-1].a==1. and b.colors[-2].a==1.,"Retaining walls remain outside the wheel mask")

func _flush_repairs():
	var wear:=Asphalt.new()
	wear.b=Asphalt.Batch.new()
	wear.rng.seed=418
	var p:=Vector3(1.,.038,2.)
	wear._patch(p,Vector3.RIGHT,Vector3.BACK)
	var edge:={}
	var level:=true
	for i in wear.b.verts.size():
		var v:=wear.b.verts[i]
		if v!=p:edge[v]=true
		if v.y!=p.y or wear.b.colors[i]==wear.tar:level=false
	_check(level and edge.size()>4,"One flush, broken-edged patch without a black frame")
	# A straight reference road makes the distance from the lane centre
	# unambiguous. The site shader reads this channel across the repair.
	var lane:=[]
	for i in 150:lane.append(Vector2(.25*i,0.))
	var b:=Asphalt.Batch.new()
	wear.lay(b,lane,.038,Color.SANDY_BROWN,Color.SILVER,418,[])
	var painted:=0
	var aligned:=true
	for i in b.verts.size():
		if b.colors[i].a==1.:continue
		painted+=1
		if absf(b.colors[i].a-.54-.25*absf(b.verts[i].z))>.001:aligned=false
	_check(painted>0 and aligned,"Repairs carry the lane's tyre and dust mask")

func _junction_wear():
	var wear:=Asphalt.new()
	var road:=preload("res://src/map.gd").new(0)
	var brakes:=[32,72,112,146,177,218,278,321]
	# Back project the round mark at (1568,760) in NW Play at 1920px.
	var p:=Vector3(-.269,.038,4.42)
	_check(wear._braking_zone(p,road.road,brakes),"No round pit touching the skid south of the box junction")
	_check(not wear._braking_zone(Vector3(24.,0.,-21.),road.road,brakes),"Remote damage is retained")
	wear.rng.seed=418
	wear.b=Asphalt.Batch.new()
	wear._pit(p,Vector3.RIGHT,Vector3.BACK,Color.GRAY,false)
	_check(wear.b.verts.is_empty(),"Omit pit, lip and chips together")
	var sequence:=wear.rng.state
	wear.rng.seed=418
	wear._pit(p,Vector3.RIGHT,Vector3.BACK,Color.GRAY)
	_check(wear.rng.state==sequence and not wear.b.verts.is_empty(),"Other road repairs keep their original positions")

func _initialize():
	_flush_repairs()
	_junction_wear()
	_survey()
	_join_geometry()
	_kerb_mounts()
	_roads()
	_oil()
	_paint(Vector3(12.11,.1,7.234))
	_paint(Vector3(-7.35,.92,-12.66))
	var wear:=Asphalt.new()
	wear.b=Asphalt.Batch.new()
	wear.rng.seed=1786
	wear._puddle(Vector3.ZERO,Vector3.RIGHT,Vector3.BACK*.62,Color.BLACK)
	var all_match:=true
	for i in 12:
		var at:=i*3
		if wear.b.colors[at]!=Color.BLACK or wear.b.colors[at+1]!=wear.b.colors[at-1]:all_match=false
	_check(all_match,"The centre and perimeter have no pie slices")
	wear.b=Asphalt.Batch.new()
	for flank:float in [-1.,1.]:
		wear._spall(Vector3.ZERO,Vector3.RIGHT*.056,Vector3.BACK*.029*flank,Color.SLATE_GRAY)
	var faces_up:=true
	var height:=0.
	for i in wear.b.verts.size():
		height=maxf(height,wear.b.verts[i].y)
		if wear.b.normals[i].y<=0.:faces_up=false
	_check(faces_up and height>.009 and height<.018,"Both shoulders have visible raised broken edges")
	wear.b=Asphalt.Batch.new()
	for i in 24:wear._crack(Vector3(i*3.,0,0),Vector3.RIGHT,Vector3.BACK)
	var clear:=true
	for n in wear.b.normals:
		if n.y<.999:clear=false
	_check(clear and wear.b.verts.size()>800,"Narrow sealant cuts never fold through their own corners")
	print("Asphalt: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
