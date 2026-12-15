extends SceneTree
## Inspect final vertex positions before the exchange yard batches are merged.
const Salt=preload("res://src/salt.gd")
const Strip=preload("res://src/air_strip.gd")
const MapDef=preload("res://src/map.gd")
class Survey extends Salt:
	var piles:Array[AABB]=[]
	var eighth:AABB
	var drains:Array[AABB]=[]
	var returned:AABB
	var pump:AABB
	var spur:PackedVector3Array
	var ramp:PackedVector3Array
	var ladders:=0

	func bounds(first:int)->AABB:
		var result:=AABB(b.verts[first],Vector3.ZERO)
		for j in range(first+1,b.verts.size()):
			result=result.expand(b.verts[j])
		return result

	func _foundation(i:int,p:Vector3):
		var first:=b.verts.size()
		super._foundation(i,p)
		if i==7:eighth=bounds(first)

	func _heap(p:Vector3,width:float,h:float):
		var first:=b.verts.size()
		super._heap(p,width,h)
		piles.append(bounds(first))

	func _sluice(p:Vector3,yaw:float):
		var first:=b.verts.size()
		super._sluice(p,yaw)
		drains.append(bounds(first))

	func _return_bay():
		var first:=b.verts.size()
		super._return_bay()
		returned=bounds(first)

	func _shed(p:Vector3,job:String):
		var first:=b.verts.size()
		super._shed(p,job)
		if job=="pump":pump=bounds(first)

	func _trackway(points:Array,width:float):
		var first:=b.verts.size()
		super._trackway(points,width)
		if points==SOUTH_DRIVE:ramp=b.verts.slice(first)
		elif is_equal_approx(width,1.108):spur=b.verts.slice(first)

	func _stack(p:Vector3):
		super._stack(p)
		# The eight final beams are the rungs. Each must stand clear
		# of the corrugated face, including the uppermost foot hold.
		var sample:=Batch.new()
		sample.beam(Vector3.ZERO,X,.036,.035,CAST)
		var rungs:=b.verts.slice(-8*sample.verts.size())
		for pt in rungs:
			if pt.z-p.z<1.225:return
		ladders+=1

var checks:=0
var failed:=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(msg)

func _initialize():
	call_deferred("_run")

static func clear_of(points:PackedVector3Array,box:AABB)->bool:
	for p in points:
		if box.has_point(p):return false
	return not points.is_empty()

func _run():
	var y:=Survey.new(MapDef.new(2))
	root.add_child(y)
	for launch in [true,false]:
		var deck:=Salt.Batch.new()
		Strip.strip(deck,y.map,launch)
		if launch:
			check(clear_of(deck.verts,y.eighth),"Launch posts and braces clear pad 8")
			check(clear_of(deck.verts,y.plaques[7].get_aabb()),"Commissioning pad 8 leaves the apron clear")
		for heap in y.piles:
			check(clear_of(deck.verts,heap),"No mound beneath a strip or its fittings")
	check(clear_of(y.spur,y.returned.grow(.03)),"Return slide leaves a service lane")
	check(clear_of(y.ramp,y.pump.grow(.03)),"Rising service drive clears pump shed")
	check(y.ladders==2,"Climbing rungs stand off both container faces")
	for i in y.map.SPILL_SITES:
		var key:=Salt.Signs.spill_anchor(i,y.map)
		for box in y.drains:
			check(not box.grow(.36).has_point(key),"Sluice cannot emerge through inspection panel")
	_hoist(y)
	y.free()
	print("Salt overlap: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)

func _hoist(y:Survey):
	var c:=y.crane
	var foot:=c.get_node("ScrapHopper") as MeshInstance3D
	check(foot.get_aabb().position.y<Salt.BED,"Crane plinth reaches the salt")
	var cab_clear:=true
	var coupled:=true
	var stays:=true
	var pin:=true
	var body:=c.wreck.get_node("Paint") as MeshInstance3D
	var hull:PackedVector3Array=body.mesh.surface_get_arrays(0)[0]
	var jib:PackedVector3Array=c.arm.mesh.surface_get_arrays(0)[0]
	for k in 41:
		y.hoist(Vector2.ZERO,k/40.)
		var vertices:=body.global_transform*hull
		var bottom:=INF
		var top:=-INF
		for point in vertices:
			bottom=minf(bottom,point.y)
			top=maxf(top,point.y)
		if k==0:check(absf(bottom-(Salt.BED+.069+.193*.5))<.015,"Cargo stands on transfer bench")
		if k==40:check(bottom>=-.01 and bottom<=.082,"Cargo lands inside skip on scrap")
		if k>=4 and k<=36:
			var magnet_base:=c.magnet.global_position.y+c.magnet.get_aabb().position.y
			if absf(magnet_base-top)>.065:coupled=false
		var relative:=c.carriage.transform.affine_inverse()*c.arm.transform
		for point in relative*jib:
			if point.x<.295 and point.y>.3:cab_clear=false
		if not (relative*c.HEEL).is_equal_approx(c.HEEL):pin=false
		for i in 2:
			var side:=Vector3.BACK*(.399 if i else -.399)
			var line:=c.stays[i].transform
			if not line.origin.is_equal_approx(c.carriage.transform*(c.HEAD+side)):stays=false
			if not (line*Vector3.RIGHT).is_equal_approx(c.arm.transform*(c.TIP+c.CHORD+side*.84)):stays=false
	check(cab_clear,"Arm clears the cab visor throughout lift")
	check(pin,"Moving boom turns around a stationary heel pin")
	check(stays,"Both stays join the fixed mast to the moving jib")
	check(coupled,"Magnet meets the visible vehicle while lifting")
