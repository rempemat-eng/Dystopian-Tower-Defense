extends SceneTree
## Probe the built surfaces. The companion coast_overlap test checks the
## moving rotor and rungs against the fixed plant at three points in time.
const Layout:=preload("res://src/map.gd")
const Coast:=preload("res://src/coast.gd")
const Batch:=preload("res://src/fieldworks.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
var checks:=0
var failed:=0

class Survey extends "res://src/coast_works.gd":
	var rails:=[]
	func _ladder(p:Vector3,n:int,stand:=.233,angle:=0.):
		var start:=b.verts.size()
		super._ladder(p,n,stand,angle)
		rails.append([p,angle,b.verts.slice(start)])

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _initialize():
	call_deferred("_run")

# A shoe is a strut with vertices at both ends. Check both sides at
# each mounting level. A rung passing in front of the wall is not a shoe.
func _shoes(verts:PackedVector3Array,base:Vector3,normal:Vector3,gap:float,width:float,reach:float,levels:Array):
	var across:=Y.cross(normal)
	for h:float in levels:
		for side:float in [-1.,1.]:
			var ends:=0
			var p:=base+normal*gap+across*width*side+Y*h
			for v in verts:
				var rel:=v-p
				if absf(rel.y)>.029 or absf(rel.dot(across))>.031:continue
				if absf(rel.dot(normal))<.017:ends|=1
				if absf(rel.dot(normal)+reach)<.012:ends|=2
				if ends==3:break
			check(ends==3,"Missing shoe or anchor at %s"%p)

func _works():
	var plant:=Survey.new()
	plant.b=Batch.new()
	plant.glow=Batch.new()
	plant._accumulator(Vector3.ZERO)
	plant._depot(Vector3.ZERO)
	check(plant.rails.size()==3,"Three vessels with access ladders")
	for i in 3:
		var rail:Array=plant.rails[i]
		var pivot:Vector3=[-Z*1.115,Z*1.115,X*.404][i]
		var normal:=Z.rotated(Y,rail[1])
		var toe:Vector3=rail[0]-pivot
		var rise:float=[1.863,1.449,2.277][i]
		var reach:float=[.239,.233,.193][i]
		var gap:=toe.dot(normal)
		check(absf(toe.dot(Y.cross(normal)))<.003,"Both ladder feet tangent to the wall")
		check(gap>1.14 and gap<1.226 and gap-reach<1.03,"Feet stand off but stay attached")
		_shoes(rail[2],pivot,normal,gap,.142,reach,[toe.y+.103*rise,toe.y+.351*rise,toe.y+.599*rise])
	plant.free()

func _inland():
	var header:=preload("res://src/terrain.gd").new()
	header._header()
	var pad:=header.at(header.Map.SCENERY[12][1],0.)
	for side:float in [-1.,1.]:
		_shoes(header.b.verts,pad+X*1.54*side,Z,1.071,.149,.182,[.259,.73,1.351])
	header.free()
	var silo:=preload("res://src/quarry.gd").new(Layout.new(1))
	silo._depot(Vector3.ZERO)
	_shoes(silo.b.verts,-X*.89,(X*.50+Z*.866).normalized(),1.197,.146,.195,[1.348,2.635])
	silo.free()
	var exchange:=preload("res://src/salt.gd").new(Layout.new(2))
	exchange._depot(Vector3.ZERO)
	_shoes(exchange.b.verts,X*.467+Y*.116,X,1.147,.208,.183,[.472,1.723])
	exchange.free()

func _crossover(map:Layout):
	var pipe:=Survey.new()
	pipe.b=Batch.new()
	var anchors:={}
	for item in map.SCENERY:anchors[item[0]]=Coast._at(item[1])
	pipe._hall_feed(anchors.hall,anchors.intake)
	var road:Array=map.equipment.tracks[2]
	var clear:=true
	var below:=0
	for v:Vector3 in pipe.b.verts:
		for i in range(1,road.size()):
			var p:=Vector2(v.x,v.z)
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,road[i-1],road[i]))<.426:
				below+=1
				if v.y>-.149:clear=false
	check(below>0 and clear,"Buried main under P04 drive. No surface band, flange or cap in the drive")
	pipe.free()

func _fan():
	var rotor:=Batch.new()
	Coast.Works._blade(rotor,0.,Color.WHITE)
	var low:=1.
	var high:=-1.
	var widest:=0.
	for p:Vector3 in rotor.verts:
		low=minf(low,p.z)
		high=maxf(high,p.z)
		widest=maxf(widest,Vector2(p.x,p.y).length())
	check(high-low>.15 and low<0 and high>0,"Curved, pitched blade")
	check(high+.235<.38 and widest<.76,"Swept tips clear the forward guard and inner lip")

func _weather(map:Layout):
	var coast:=Coast.new(map)
	coast.rng.seed=932
	coast._squall()
	var rain:MeshInstance3D=coast.get_node("CrossRain")
	var streaks:PackedVector3Array=rain.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var safe:=true
	for p in streaks:
		if absf(p.z)<18.4 or p.y>.655:safe=false
	check(not streaks.is_empty() and safe,"Falling spray is offshore at every tilt")
	check(coast.splash_sites.size()==310,"Five distinct landings per ring")
	for site in coast.splash_sites:
		var nearest:=INF
		for point:Vector2 in map.road:nearest=minf(nearest,Vector2(site.x,site.z).distance_to(point))
		check(nearest<.671 and absf(site.z)>2.52 and site.y<.046,"Rain lands on exposed asphalt")
	for tier in 3:
		coast.set_quality(tier)
		coast._weather(73.4)
		check(coast.mist.multimesh.visible_instance_count==[16,36,62][tier],"Spatter follows preset")
	coast.free()

func _run():
	quit(1)
	var map:=Layout.new(3)
	_works()
	_inland()
	_crossover(map)
	_fan()
	_weather(map)
	print("Plant integrity: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
