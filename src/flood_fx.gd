extends RefCounted
## A cast clips a shallow reflective skin to the live road strips. Hull
## reflections, wet tyres and spray are driven by traffic, never a timer
## independent of the simulation. The layer depth-tests against the rig.
const Film=preload("res://src/flood.gdshader")
const Gear=preload("res://src/spells.gd")
const Shop=preload("res://src/fieldworks.gd")
const Map=preload("res://src/map.gd")
const UP:=Vector3.UP
const X:=Vector3.RIGHT
const HEIGHT:=.072
const KERB:=1.06
const BANK:=1.63
const LIFE:=1.45
var sheet:MeshInstance3D
var pipe:MeshInstance3D
var surface:ShaderMaterial
var rubber:MeshInstance3D
var trails:ImmediateMesh
var _pour:={}
var _outlet:=Vector3.ZERO
var _jet:=Vector3.ZERO
var _axles:=PackedVector4Array()
var _tyres:={}
var _dabs:=[]
var _stamp:=-1.
var _session:=-1
var _deck:=0.

func _piece(parent:Node,name_:String)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=name_
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func _setup(rigs):
	sheet=_piece(rigs.world,"Floodwater")
	surface=ShaderMaterial.new()
	surface.shader=Film
	sheet.material_override=surface
	_axles.resize(12)
	rubber=_piece(rigs.world,"TyreWater")
	trails=ImmediateMesh.new()
	rubber.mesh=trails
	var tar:=StandardMaterial3D.new()
	tar.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tar.cull_mode=BaseMaterial3D.CULL_DISABLED
	tar.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tar.vertex_color_use_as_albedo=true
	rubber.material_override=tar
	# A pressure coupling just visible in the verge during the release.
	var b:=Shop.new()
	b.pipe(-UP*.135,UP*.14,.091,Shop.CAST,10)
	b.pipe(UP*.14-X*.107,UP*.14+X*.15,.102,Shop.ENAMEL,12)
	b.pipe(UP*.14+X*.09,UP*.14+X*.127,.127,Shop.BRASS,12)
	b.pipe(UP*.14+X*.148,UP*.14+X*.155,.079,Shop.TAR,12)
	pipe=b.finish("PressureOutlet")
	rigs.world.add_child(pipe)
	pipe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _pool(g,centre:Vector2):
	var verts:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var indices:=PackedInt32Array()
	var reach:float=_pour.radius+BANK+.3
	_deck=g.spill_height(centre)
	for grade in (2 if g.map.lower else 1):
		var road:Array=g.map.route(grade)
		var ds:Array=g.map.lengths(grade)
		var linked:=false
		for i in road.size():
			if grade and ds[i]>g.map.merge:break
			var p:Vector2=road[i]
			if p.distance_squared_to(centre)>reach*reach:
				linked=false
				continue
			var h:float=g.rules.elevation(g.map,ds[i])
			if g.map.id=="dock" and grade==0:h=g.spill_height(p)
			if not g.spill_level({"x":p.x,"z":p.y,"height":h}):
				linked=false
				continue
			var n:Vector2=road[maxi(0,i-1)].direction_to(road[mini(road.size()-1,i+1)]).orthogonal()
			# Let water soak the verge, but keep the film inside the rails
			# on raised spans, the transfer table and the moving lift deck.
			var apron:bool=h<=.001
			if g.map.id=="canal" and ds[i]>=g.map.traffic.near-g.map.traffic.HALF_DECK and ds[i]<=g.map.traffic.far+g.map.traffic.HALF_DECK:apron=false
			if g.map.id=="dock" and grade==0 and ds[i]<=g.rules.MID+g.rules.EDGE:apron=false
			var width:=BANK if apron else KERB
			var j:=verts.size()
			for side:float in [-1.,1.]:
				var q:=p+n*side*width
				verts.append(Vector3(q.x,h+HEIGHT,q.y))
				uv.append(Vector2(side*width,float(apron)))
			if linked:indices.append_array([j-2,j-1,j,j,j-1,j+1])
			linked=true
	if indices.is_empty():
		sheet.mesh=null
		return
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	sheet.mesh=mesh
	var source:=Gear.site(g,centre,_pour.height)
	var point:=Vector2(source.get("x",centre.x),source.get("z",centre.y))
	var side:=Vector2.from_angle(source.get("angle",0.)).orthogonal()
	if side.y>0.:side=-side
	var pos:=point+side*1.01
	_outlet=Vector3(pos.x,_pour.height+HEIGHT,pos.y)
	_jet=-Vector3(side.x,0,side.y)
	pipe.transform=Transform3D(Basis(UP,-Vector2(_jet.x,_jet.z).angle()),_outlet)
	surface.set_shader_parameter("hub",centre)
	surface.set_shader_parameter("outlet",pos)
	surface.set_shader_parameter("radius",_pour.radius)

func _marks(e:Dictionary,t:float,wet:bool):
	var bike:bool=e.type=="bike"
	var dir:=Vector2.from_angle(e.angle)
	var p:Vector2=Map.anchor(e)-dir*e.length*.29
	var axle:=Vector3(p.x,e.height+HEIGHT+.003,p.y)
	var half:=0. if bike else clampf(e.length*.18,.18,.35)
	var crossbar:=Vector3(-dir.y,0,dir.x)
	var last:Dictionary=_tyres.get(e.id,{})
	if last:
		var age:float=t-last.time
		if age<.92 and last.at.distance_squared_to(axle)<1.96:
			for side:float in ([0.] if bike else [-1.,1.]):
				var a:Vector3=last.at+last.axis*half*side
				var b:=axle+crossbar*half*side
				if a.distance_squared_to(b)>.001:
					_dabs.append([a,b,crossbar*.053,t,1.-age])
		elif not wet:
			_tyres.erase(e.id)
			return
	_tyres[e.id]={"at":axle,"axis":crossbar,"time":t if wet or not last else last.time}

func _tracks(t:float):
	trails.clear_surfaces()
	while _dabs and t-_dabs[0][3]>LIFE:_dabs.pop_front()
	if not _dabs:return
	trails.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in _dabs:
		var a:Vector3=row[0]
		var b:Vector3=row[1]
		var d:Vector3=row[2]
		trails.surface_set_color(Color(.045,.09,.11,.58*row[4]*(1.-smoothstep(.06,LIFE,t-row[3]))))
		for v in [a+d,a-d,b+d,b+d,a-d,b-d]:trails.surface_add_vertex(v)
	trails.surface_end()

func sync(rigs,g):
	if not g.spill and not sheet:return
	if not sheet:_setup(rigs)
	var t:float=rigs._last_time
	if _session!=g.get_instance_id() or t<_stamp or g.phase!="wave":
		_session=g.get_instance_id()
		_stamp=-1.
		_tyres.clear()
		_dabs.clear()
		trails.clear_surfaces()
	var casting:bool=not g.spill.is_empty()
	sheet.visible=casting
	pipe.visible=casting
	if not casting and not _tyres and not _dabs:return
	if casting and (not is_same(_pour,g.spill) or (g.map.id=="dock" and not is_equal_approx(_deck,g.spill_height(Vector2(g.spill.x,g.spill.z))))):
		_pour=g.spill
		_pool(g,Vector2(_pour.x,_pour.z))
	var count:=0
	var sample:=t-_stamp>=.052
	if sample:
		for id in _tyres.keys():
			if t-_tyres[id].time>1.:_tyres.erase(id)
	for e in g.enemies:
		var wet:bool=casting and g._wet(e)
		if not wet and not _tyres.has(e.id):continue
		if sample:_marks(e,t,wet)
		if not wet or count==12:continue
		var facing:Vector2=Vector2.from_angle(e.angle)*e.length*.5
		var body:=Map.anchor(e)
		_axles[count]=Vector4(body.x,body.y,facing.x,facing.y)
		count+=1
	if sample:
		_stamp=t
		_tracks(t)
	if casting:
		var age:float=_pour.duration-_pour.time
		surface.set_shader_parameter("clock",age)
		surface.set_shader_parameter("drain",1.-smoothstep(.05,2.25,_pour.time))
		surface.set_shader_parameter("opacity",smoothstep(0.,.45,_pour.time)*smoothstep(0.,.07,age))
		surface.set_shader_parameter("boats",count)
		surface.set_shader_parameter("hulls",_axles)

func _point(v:Vector3)->Vector2:
	return Map.screen(Vector2(v.x,v.z))-Map.lift(v.y)

func spray(f,g):
	if not sheet or not g.spill:return
	var age:float=g.spill.duration-g.spill.time
	var alpha:=smoothstep(0.,.35,g.spill.time)
	var force:=1.-smoothstep(.19,.73,age)
	var mouth:=_outlet+_jet*.12+UP*.14
	var side:=_jet.cross(UP)
	var length:=.73+.72*force
	var jet_on_screen:=(Vector2(_jet.x,_jet.z)*Map.plane()).normalized()
	for i in 24:
		var u:=fposmod(age*3.64+i*.343,1.)
		var q:=mouth+(_jet*length+side*.32*sin(i*2.49))*u
		q+=UP*(u*(1.-u)*(.58+force+.21*sin(i*7.1))-.13*u)
		var tip:=_point(q)
		var color:=Color(f.STEAM if i%3 else f.SKY,alpha*(.76-.25*u))
		f._streak(tip,tip+jet_on_screen*(2.+force*1.8),1.37,color)
		if u>.65:f._puff(tip,1.8+force*2.,Color(f.FOAM,.28*alpha))
	for e in g.enemies:
		if not g._wet(e) or e.get("velocity",0.)<.25:continue
		var dir:=Vector2.from_angle(e.angle)
		var out:=dir.orthogonal()
		var center:Vector2=Map.anchor(e)-dir*e.length*.21
		var speed:=clampf(e.velocity*.37,.34,1.24)
		for flank:float in [-1.,1.]:
			var width:=.105 if e.type=="bike" else clampf(e.length*.2,.2,.42)
			var start:=center+out*width*flank
			for j in 6:
				var u:=fposmod(age*3.6+j*.291+e.id*.153+flank*.15,1.)
				var lateral:=flank*u*(.22+.11*sin(j*5.8))
				var at:=start+(out*lateral-dir*u*.43)*speed
				var h:float=e.height+HEIGHT+u*(1.-u)*speed*(.53+.21*sin(j))
				var drop:=Map.screen(at)-Map.lift(h)
				f._streak(drop,drop+(out*flank-dir)*Map.pixels()*.045,1.35,Color(f.STEAM,.91*alpha*(1.-u*.71)))

func soaked(e:Dictionary)->bool:
	return not _tyres.is_empty() and _tyres.has(e.id)
