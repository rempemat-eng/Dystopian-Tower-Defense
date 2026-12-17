extends MeshInstance3D
## One road-space mesh for the torn macadam. Broken plates are anchored
## to stations along the lane. Their pitch changes as the cutter passes.
const Drill=preload("res://src/auger.gd")
const DIVE:=.44
const RISE:=.26
const SETTLE:=.9
var broken:=ImmediateMesh.new()
var runs:={}
var frame:=-1.

func _init():
	name="Auger spoil"
	var gravel:=StandardMaterial3D.new()
	gravel.vertex_color_use_as_albedo=true
	gravel.cull_mode=BaseMaterial3D.CULL_DISABLED
	gravel.roughness=.96
	material_override=gravel
	mesh=broken

# Reconstruct the entry angle on paused joins too. The cutter bites
# before the tail drops, then noses up first through the split surface.
static func depth(e:Dictionary,last:float,dt:float,joining:bool)->float:
	if e.burrowed and e.has("dig_time"):
		return clampf((Drill.SECONDS-e.dig_time)/DIVE,0.,1.)
	if joining:return float(e.burrowed)
	return move_toward(last,float(e.burrowed),dt/(RISE if e.has("dig_time") else .2))

static func angle(d:float,down:bool)->float:
	return sin(d*PI)*(-.49 if down else .58)

static func forecast(e:Dictionary)->float:
	return minf(e.dig_end,e.distance+maxf(0.,e.dig_time)*Drill.RUN/Drill.SECONDS)

func sync(game,time:float,joining:bool):
	if joining:runs.clear()
	elif frame==time:return
	frame=time
	for e in game.enemies:
		if e.get("burrowed",false) and e.has("dig_start"):
			runs[e.id]={"grade":e.grade,"start":e.dig_start,"tip":e.distance,
				"at":time,"height":e.get("height",0.)}
	if not runs and not visible:return
	broken.clear_surfaces()
	visible=false
	for id in runs.keys():
		var cut:Dictionary=runs[id]
		var age:float=time-cut.at
		if age>=SETTLE:
			runs.erase(id)
			continue
		_fault(game.map,cut,1.-smoothstep(.12,SETTLE,age))
	if visible:broken.surface_end()

func _face(a:Vector3,b:Vector3,c:Vector3,tint:Color):
	# At the last fraction of the fade a run can have no raised plates.
	# ImmediateMesh rejects closing a batch with no vertices.
	if not visible:
		broken.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		visible=true
	var normal:=(b-a).cross(c-a).normalized()
	if normal.y<0.:normal=-normal
	broken.surface_set_normal(normal)
	# Godot stores vertex albedo in linear space. Keep the sheared faces
	# close to the road value even under the quarry's cold white light.
	broken.surface_set_color(tint.srgb_to_linear())
	broken.surface_add_vertex(a)
	broken.surface_add_vertex(b)
	broken.surface_add_vertex(c)

func _fault(m,cut:Dictionary,fade:float):
	var start:float=cut.start
	var tip:float=cut.tip
	var a:=Drill.at(m,cut,start)
	for i in range(ceili((tip-start+.57)*5.)):
		var grain:=sin(14.43*i+start)
		var d:=start+(i+1.+.18*grain)*.2
		var b:=Drill.at(m,cut,d)
		var side:=a.direction_to(b).orthogonal()
		var pressure:=fade*smoothstep(.0,.61,tip+.60-d)*(.43+.57*smoothstep(tip-2.,tip,d))
		if pressure<.01:break
		var left:=Vector3(a.x,cut.height+.046,a.y)
		var right:=Vector3(b.x,left.y,b.y)
		var wing:=Vector3(side.x,0.,side.y)
		# A dark open joint between both faces, looser orange subgrade,
		# sheared stone kerfs and the original road surface tipping up.
		for sign_dir:float in [-1.,1.]:
			var n:=sin(11.27*i+sign_dir*4.63+start)
			var w:=wing*sign_dir*(.47+.116*n)*pressure
			var rise:=Vector3.UP*pressure*(.213+.064*grain+.048*n)
			var p:=left+w*.17+rise
			var q:=right+w*.24+rise*(1.-.29*n)
			var r:=right+w*1.14
			var s:=left+w*.88
			var grit:=Color("bf8553").darkened(.17+.16*n)
			_face(left,right,p,Color("241e18"))
			_face(p,right,q,grit)
			_face(p,q,s,grit.lightened(.24))
			_face(q,r,s,grit)
			_face(left,s,p,Color("51372c"))
			_face(right,r,q,Color("604231"))
			var edge:=p.lerp(s,.18)+Vector3.UP*.048*pressure
			var far:=q.lerp(r,.3+.13*grain)+Vector3.UP*.029*pressure
			var slab:=Color("584e44").lightened(.07+.13*n)
			_face(edge,far,s,slab)
			_face(far,r.lerp(s,.1),s,slab.darkened(.12))
			_face(edge,far,p.lerp(s,.17),Color("393431"))
			_face(far,q.lerp(r,.24),p.lerp(s,.17),Color("3d3531"))
		a=b
