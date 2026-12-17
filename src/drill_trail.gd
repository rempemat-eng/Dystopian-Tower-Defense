extends MeshInstance3D
## One road-space mesh for the torn macadam. Broken plates are anchored
## to stations along the lane. Their pitch changes as the cutter passes.
const Drill=preload("res://src/auger.gd")
const DIVE:=.44
const RISE:=.26
const SETTLE:=3.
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
	if e.get("cut_shield",false):
		# Tilt the working end into the asphalt while the cab stays
		# visible. Raise it without the full underground breach motion.
		if e.burrowed:return .14*smoothstep(0.,DIVE,Drill.SECONDS-e.dig_time)
		return 0. if joining else move_toward(last,0.,dt*.14/RISE)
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
	# Both banks face up. Reversing only the normal leaves the far bank
	# back-facing, which makes Godot light it like the underside of the road.
	var normal:=(c-a).cross(b-a).normalized()
	if normal.y<0.:
		var temp:=b
		b=c
		c=temp
		normal=-normal
	broken.surface_set_normal(normal)
	# Godot stores vertex albedo in linear space. Keep the sheared faces
	# close to the road value even under the quarry's cold white light.
	broken.surface_set_color(tint.srgb_to_linear())
	broken.surface_add_vertex(a)
	broken.surface_add_vertex(b)
	broken.surface_add_vertex(c)

# The fracture opens down the lane, with two staggered courses of loose
# surfacing. Keep a broken top plane, a vertical cut face and earth below it.
func _slab(base:Vector3,along:Vector3,out:Vector3,pressure:float,seed:float):
	var skew:=sin(seed*4.37)
	var grain:=sin(seed*8.13)
	var v:=out*(.39+.115*grain)*smoothstep(0.,.23,pressure)
	var u:=along
	var heel:=base+v*(.27+.13*skew)+u*(.12+.089*grain)
	var lift:=Vector3.UP*pressure
	var inner:=heel+lift*(.123+.036*skew)
	# Fractures are oblique to the cut. Clip a different corner on each
	# chunk instead of raising a row of identical pointed facets.
	var edge:=u*(.73-.086*grain)+v*(.14*skew)+lift*(.038*grain)
	var slope:=v*(.82+.11*skew)+u*(.18*skew)-lift*(.032+.024*skew)
	var top:=[inner+slope*.08,inner+edge*(.64+.18*grain),inner+edge+slope*(.36+.2*grain),
		inner+edge*(.69-.22*skew)+slope*.85,inner+edge*.23+slope,inner+slope*(.57+.23*skew)-edge*.075]
	var stone:=Color("636568").lightened(.054+.047*grain)
	var centre:=inner+edge*.44+slope*.45+lift*.008
	for j in top.size():
		var p:Vector3=top[j]
		var q:Vector3=top[(j+1)%top.size()]
		var chip:=(p+q)*.5+(centre-(p+q)*.5)*(.14+.17*cos(seed+4.3*j))
		_face(centre,p,chip,stone.darkened(.055))
		_face(centre,chip,q,stone)
		var b:=Vector3(p.x,base.y,p.z)
		var c:=Vector3(q.x,base.y,q.z)
		var tint:=Color("514439").lightened(.024+.021*sin(seed+j))
		_face(p,chip,b,tint)
		_face(b,chip,c,tint)
		_face(chip,q,c,tint)
	# Angular crumbs on the lifted earth, between the lips of the cut.
	var root:=base+u*(.45+.17*skew)+v*.11+lift*.041
	var tip:=root+lift*(.061+.024*grain)
	_face(root-u*.15,tip,root+v*.13,stone)
	_face(root-u*.15,root+u*.15,tip,Color("674d39"))
	_face(tip,root+u*.15,root+v*.13,stone.darkened(.24))

func _fault(m,cut:Dictionary,fade:float):
	var start:float=cut.start
	var tip:float=cut.tip
	for sign_dir:float in [-1.,1.]:
		var d:=start
		var seed:=start+sign_dir*1.83
		while d<tip+.48:
			seed+=1.72
			var end:=d+.389+.128*sin(seed*2.93)+.065*cos(seed*.63)
			var pressure:=fade*smoothstep(0.,.52,tip+.48-d)*(.6+.4*smoothstep(tip-2.,tip,d))
			if pressure<.01:break
			var a:=Drill.at(m,cut,d)
			var b:=Drill.at(m,cut,end)
			var side:=a.direction_to(b).orthogonal()*sign_dir
			var start_pt:=Vector3(a.x,cut.height+.046,a.y)
			var u:=Vector3(b.x-a.x,0.,b.y-a.y)
			var v:=Vector3(side.x,0.,side.y)
			# Leave uneven bands of loose dirt visible through the gaps.
			var lip:=v*(.42+.098*cos(seed*1.17))*smoothstep(0.,.29,pressure)
			var crest:=start_pt+Vector3.UP*.064*pressure
			var dirt:=Color("996b48").lightened(.06+.057*sin(seed*2.))
			_face(crest,crest+u,start_pt+lip,dirt)
			_face(crest+u,start_pt+u+lip*.8,start_pt+lip,dirt.darkened(.11))
			_slab(start_pt,u,v,pressure,seed)
			d=end
