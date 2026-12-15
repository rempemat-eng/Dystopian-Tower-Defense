extends SceneTree
## Inspect the actual triangles of the seaward plant, including the moving
## leaves at both ends of their stroke. A placement rectangle is too coarse.
const Layout:=preload("res://src/map.gd")
const Coast:=preload("res://src/coast.gd")
const Batch:=preload("res://src/fieldworks.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
var checks:=0
var failed:=0

class Survey extends "res://src/coast_works.gd":
	var rungs:=[]
	func _ladder(p:Vector3,rungs_count:int,stand:=.233,angle:=0.):
		# Compare the climbing face against the plant separately from
		# its mounting shoes, which must touch the wall.
		var ladder:=Batch.new()
		var h:=(rungs_count+1)*.207
		var across:=X.rotated(Y,angle)*.136
		var count:=ceili(h/.136)
		for j in count:
			var q:=p+Y*h*(j+.5)/count
			ladder.beam(q-across,q+across,.028,.028,HARD)
		rungs.append(ladder.verts)

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func _aabb(v:PackedVector3Array)->AABB:
	var box:=AABB(v[0],Vector3.ZERO)
	for p in v:box=box.expand(p)
	return box.grow(.0001)

func _near(v:PackedVector3Array,box:AABB)->PackedVector3Array:
	var result:=PackedVector3Array()
	for i in range(0,v.size(),3):
		var face:=AABB(v[i],Vector3.ZERO).expand(v[i+1]).expand(v[i+2])
		if box.intersects(face):
			result.append(v[i])
			result.append(v[i+1])
			result.append(v[i+2])
	return result

func _cuts(a:PackedVector3Array,i:int,b:PackedVector3Array,j:int)->bool:
	for k in 3:
		if Geometry3D.segment_intersects_triangle(a[i+k],a[i+(k+1)%3],b[j],b[j+1],b[j+2])!=null:return true
	return false

func _clear(skin:PackedVector3Array,part:PackedVector3Array,label:String):
	var subset:=_near(skin,_aabb(part))
	for i in range(0,part.size(),3):
		var box:=AABB(part[i],Vector3.ZERO).expand(part[i+1]).expand(part[i+2]).grow(.0001)
		for j in range(0,subset.size(),3):
			if not box.intersects(AABB(subset[j],Vector3.ZERO).expand(subset[j+1]).expand(subset[j+2])):continue
			if _cuts(part,i,subset,j) or _cuts(subset,j,part,i):
				check(false,label+" strikes "+str(subset[j])+" near "+str(part[i]))
				return
	check(not part.is_empty(),label)

func _moving(coast:Coast):
	var frame:=coast.fixed_surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var parts:Array=[coast.works.sluice,coast.works.impellers[0]]+coast.pumps+coast.outfall_gates
	for part:MeshInstance3D in parts:
		var v:PackedVector3Array=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var local:=_near(frame,AABB(part.position-Vector3.ONE*1.89,Vector3.ONE*3.78))
		for step:float in [0.,.5,1.]:
			coast.tide([step,step,step],1)
			coast.advance(1.7*step)
			_clear(local,part.transform*v,str(part.name)+" at "+str(step))
	for drum:MeshInstance3D in coast.works.drums:
		var hub:=drum.position
		var offset:=INF
		for point in _near(frame,AABB(hub-Vector3.ONE*.301,Vector3.ONE*.602)):
			var radius:=Vector2(point.x-hub.x,point.y-hub.y).length()
			if radius>.083 and radius<.248:offset=minf(offset,absf(point.z-hub.z))
		check(offset>.063,"Winding spokes clear lamps, ladders and beam")

func _crossings(coast:Coast):
	var guide:=Batch.new()
	preload("res://src/air_strip.gd").strip(guide,coast.map,false)
	coast.b=Batch.new()
	coast.glow=Batch.new()
	coast._viaduct()
	_clear(coast.b.verts,guide.verts,"Glider apron feet clear return fill, rail and ribs")
	var site:=Survey.new()
	site.b=Batch.new()
	site.glow=Batch.new()
	site.build(coast.b,coast.glow,coast.machine)
	coast._process_plant()
	check(site.rungs.size()==9,"All nine access ladders surveyed")
	for run in site.rungs:_clear(coast.b.verts,run,"Rungs clear of the plant")
	site.free()

func _yards(coast:Coast):
	coast.b=Batch.new()
	coast._service()
	var service:=coast.b.verts
	var plant:=Coast.Works.new()
	plant.b=Batch.new()
	plant.glow=Batch.new()
	plant._lock(coast.machine.penstock)
	_clear(service,plant.b.verts,"No stock in the hoist ladder or footings")
	plant.free()
	coast.b=Batch.new()
	coast._channel(2)
	var approach:=_near(service,AABB(Vector3(-23.5,-.1,.37),Vector3(3.2,1.3,1.96)))
	_clear(approach,coast.b.verts,"Keeper gate and turn clear the tide gauge")
	coast.b=Batch.new()
	var c:Vector3=coast.machine.basin
	coast._span(c-X*2.52+Y*.332,c+X*2.51+Y*.332)
	_clear(service,coast.b.verts,"Both submerged pipes clear the scraper bridge and steps")
	check(not coast._quay_light(Vector2(-9.964,-14.1)),"No light inside northern landing post")

func _initialize():
	call_deferred("_run")

func _run():
	quit(1)
	var coast:=Coast.new(Layout.new(3))
	root.add_child(coast)
	_moving(coast)
	_crossings(coast)
	_yards(coast)
	print("Harbour overlap: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
