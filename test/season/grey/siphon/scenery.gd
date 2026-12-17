extends "res://src/regional/site.gd"
## The long siphon. The shed and gauge are outside the loading arc.
## The dark joints in the feed disappear underground before the flume.
const Site=preload("res://src/regional/siphon/register.gd")
const Header=preload("res://src/regional/siphon/header.gd")
const West=preload("res://src/regional/west_plant.gd")
const Lock=preload("res://src/regional/canal/scenery.gd")
const Batch=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const CAST=Color("473d35")
const RUST=Color("9b5938")
const MAIN=Color("396760")
const LIME=Color("d6bb8c")
const STEEL=Color("7c7c6b")
const CUT=[Color("543729"),Color("744632"),Color("a96b45"),Color("c29b68")]
const PIN:=Vector3(23.55,.04,8.21)
var glass:MeshInstance3D
var wash:MeshInstance3D
var surface:=ShaderMaterial.new()
var hulls:=PackedVector4Array()
var jets:=[]
var fleet:={}
var carts:={}
var links:=[]
var used:=0
var shade:MeshInstance3D
var grade:=2
var eye_hook:=Callable()

func light(sun,camera):
	sun.position=Vector3(-11.,10.,5.)
	sun.light_color=Color("ffddb6")
	sun.light_energy=1.15
	camera.environment.ambient_light_color=Color("c6cfd3")
	camera.environment.ambient_light_energy=.39

static func _v(p:Vector2,h:=0.)->Vector3:return Vector3(p.x,h,p.y)
func stock_pin()->Vector3:return PIN+Y*1.06

# Site lays the flume first. Wait for both strips so the opening follows
# the actual mouths of the two splines, including the curved inside kerb.
var _flume:Array
var _split:int
var _lift:float

func _fd_finish(batch,path:Array,layer:float):
	if layer>0.:
		_flume=path
		_split=batch.verts.size()
		_lift=layer
		return
	if _flume:
		var join:Vector2=_flume.back()
		var arms:=[path.slice(path.find(join)-36,path.find(join)+37),_flume.slice(-36)]
		# Only the asphalt panels and six-vertex paint quads exist until
		# the wear pass below. Drop a whole stroke segment at the join.
		for i in range(batch.verts.size()-6,-1,-6):
			var v:Vector3=batch.verts[i]
			if Vector2(v.x,v.z).distance_squared_to(join)>16.:continue
			var other:Array=arms[int(i>=_split)]
			var paint:bool=batch.colors[i].a>.95
			for k in (1 if paint else 6):
				v=batch.verts[i+k]
				var p:=Vector2(v.x,v.z)
				var gap:=1.16
				for n in range(1,other.size()):
					gap=minf(gap,p.distance_to(Geometry2D.get_closest_point_to_segment(p,other[n-1],other[n])))
				if paint and gap<1.16:
					for a in [batch.verts,batch.normals,batch.colors]:
						for j in 6:a[i+j]=a[a.size()-6+j]
						a.resize(a.size()-6)
				elif not paint and gap<.98:
					batch.colors[i+k]=_FDWear._tone(v,Color("403d3c"),gap)
		super._fd_finish(batch,_flume,_lift)
		_flume=[]
	super._fd_finish(batch,path,layer)

func build_site(map):
	var b:=Batch.new()
	b.fixed_upright=true
	var rock=preload("res://src/geology.gd").new(849)
	var r:=RandomNumberGenerator.new()
	r.seed=749
	var paint:=FastNoiseLite.new()
	paint.seed=964
	paint.frequency=.185
	# Keep the far faces behind the road, leaving both gate cuts clean.
	rock.escarpment(b,Vector3(7.5,-.06,-12.11),Vector3(-32.,-.06,-13.38),1.84,CUT)
	rock.escarpment(b,Vector3(-33.,-.06,12.91),Vector3(32.,-.06,13.24),1.87,CUT)
	for j in 50:
		for i in 80:
			var o:=Vector3(i*.8-32.,-.026,j*.8-20.)
			var n:=b.verts.size()
			b.quad(o,o+X*.8,o+X*.8+Z*.8,o+Z*.8,CAST)
			for k in range(n,b.verts.size()):
				var p:=b.verts[k]
				var v:=paint.get_noise_2d(p.x,p.z)+.15*paint.get_noise_2d(p.x*7.,p.z*7.)
				var pale:=clampf(.47+.52*v+.19*sin(p.x*.23+p.z*.32),.04,.93)
				b.colors[k]=Color("714833").lerp(Color("c3986c"),pale)
	for i in [6,7,8]:
		var datum:Array=Site.WORKS[i]
		var dir:=X.rotated(Y,datum[3])
		var depth:=Z.rotated(Y,datum[3])
		for k in 67:
			var delta:=Vector2(r.randf_range(-1.,1.),r.randf_range(-1.,1.))
			var at:Vector3=_v(datum[1],-.061)+dir*delta.x*datum[2].x+depth*delta.y*datum[2].y
			var size:=maxf(.24,1.14-.9*delta.length_squared())
			rock.stone(b,at,size*.76,size*.67,size*r.randf_range(1.04,1.65),
				r.randf_range(-.42,.41),CUT[0],CUT[1].lerp(CUT[2],r.randf()),CUT[3])
	# Freight yard access ends on a door or joins an open road.
	West.drive(b,Header.ACCESS[0],962,LIME,-.013,.7)
	West.drive(b,Header.ACCESS[1],172,LIME,-.013,.79)
	West.drive(b,Header.ACCESS[2],189,LIME,-.013,.56)
	_unloading_bay(b)
	for i in [1,2,4]:
		var entry:Array=Site.WORKS[i]
		_shed(b,_v(entry[1]),entry[2],1.12 if i!=4 else 1.31)
	for i in [0,3]:
		var entry:Array=Site.WORKS[i]
		_tank(b,_v(entry[1]),.99 if i==0 else 1.69,1.91 if i==0 else 2.44)
	glass=West.meter(b,PIN,Vector3(24.57,.0,8.03),Color("5aa49a"))
	fixed_surface.add_child(glass)
	# Pressurised line west of the flume, buried at the carriageway.
	for branch in Header.SUPPLY:
		for j in range(1,branch.size()):
			b.supply(_v(branch[j-1],.33),_v(branch[j],.33),.125,-.022,MAIN)
	for p in Header.SINKS:
		var q:=_v(p)
		b.pipe(q-Y*.05,q+Y*.345,.139,MAIN,13)
		b.pipe(q-Y*.04,q+Y*.066,.235,STEEL,15)
	var tip:=_v(Header.NOZZLE)
	b.pipe(tip-Y*.067,tip+Y*.53,.22,CAST,16)
	b.pipe(tip+Y*.45+Z*.11,tip+Y*.45-Z*.31,.168,MAIN,18)
	b.pipe(tip+Y*.45-Z*.32,tip+Y*.45-Z*.35,.15,CAST,18)
	b.pipe(tip+Y*.63,tip+Y*.69,.199,RUST,16)
	b.pipe(tip+Y*.46,tip+Y*.7,.061,STEEL,10)
	# A narrow wash across the road, with water streaming out of the
	# lip and a rough damp fringe at the two verges.
	var floor:=PackedVector3Array()
	var offsets:=PackedVector2Array()
	for edge:float in [-1.,1.]:
		for side:float in [-1.,1.]:
			var delta:=Vector2(3.23*edge,1.68*side).rotated(-.142)
			floor.append(_v(Header.FLOW+delta,.063))
			offsets.append(Vector2(1.68*side,1.))
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=floor
	data[Mesh.ARRAY_TEX_UV]=offsets
	data[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,2,1,3])
	var film:=ArrayMesh.new()
	film.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	wash=MeshInstance3D.new()
	wash.mesh=film
	wash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.shader=preload("res://src/flood.gdshader")
	surface.set_shader_parameter("hub",Header.FLOW)
	surface.set_shader_parameter("outlet",Header.NOZZLE-Vector2(0.,.73))
	surface.set_shader_parameter("radius",Header.RADIUS)
	hulls.resize(12)
	wash.material_override=surface
	wash.hide()
	add_child(wash)
	var spray:=Batch.new()
	spray.pipe(Vector3.ZERO,-Z,.039,Color("98b8a6"),8,.012)
	var foam:=StandardMaterial3D.new()
	foam.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	foam.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	foam.albedo_color=Color(.71,.83,.81,.49)
	for i in 6:
		var jet:=spray.finish("Header stream")
		jet.position=tip+Y*(.424+(i%2)*.061)-Z*.328+X*(i-2.5)*.031
		jet.material_override=foam
		jet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jet.hide()
		jets.append(jet)
		add_child(jet)
	fixed_surface.add_child(b.finish("Siphon works"))
	shade=preload("res://src/rigs.gd")._shadow_mesh()
	shade.hide()
	add_child(shade)

# The cab clears the gate before the nose crosses the apron. The
# manifold and hose stand beyond the longest intact tractor's front.
func _unloading_bay(b:Batch):
	for i in 3:
		for j in 2:
			var q:=Vector3(19.69+1.36*i,-.035,5.77+1.71*j)
			b.block(q,Vector3(1.357,.079,1.701),.013,Color("796957").lightened(.043*((i+j)%3)))
			for side:float in [-1.,1.]:
				var p:=q+Y*.041+Z*side*.386
				b.line(p-X*.553,p+X*.619,.033,Color("594f42"))
	for z:float in [5.13,8.04]:
		for i in 3:
			var p:=Vector3(20.19+.61*i,.049,z)
			b.block(p,Vector3(.598,.11,.172),.016,STEEL if i==1 else Color("957957"))
	var tap:=Vector3(22.36,.004,6.58)
	b.pipe(tap+Y*.59,X*.541+tap+Y*.59,.099,MAIN)
	b.pipe(tap-Y*.034,tap+Y*.721,.097,MAIN)
	b.pipe(tap,tap+Y*.09,.162,CAST)
	b.pipe(tap+Y*.65,tap+Y*.678,.141,RUST)
	b.pipe(tap+Y*.441,tap+Y*.441-X*.19,.064,STEEL)
	b.lead(tap+Y*.441-X*.169,tap+Y*.532-X*.021-Z*.534,.397,.029)
	var hook:=tap+Y*.532-X*.021-Z*.534
	b.pipe(hook,hook-Y*.562,.034,STEEL)
	b.pipe(hook,hook+Y*.098,.047,CAST)

func _tank(b:Batch,pos:Vector3,r:float,h:float):
	b.pipe(pos-Y*.071,pos+Y*.12,r+.107,STEEL,32)
	b.pipe(pos+Y*.12,pos+Y*h,r,MAIN,36)
	for j in range(3):
		var foot:=pos+Y*(.126+j*h*.34)
		b.pipe(foot,foot+Y*.087,r+.015,CAST,36)
	b.pipe(pos+Y*(h-.41),pos+Y*(h-.24),r+.014,LIME,36)
	b.pipe(pos+Y*(h-.031),pos+Y*(h+.021),r+.033,STEEL,36)
	for i in 18:
		var p:=X.rotated(Y,float(i)/18.*TAU)*r
		b.beam(pos+p+Y*.125,pos+p+Y*(h-.029),.02,.026,RUST if i%4==1 else STEEL)
	West.cap(b,pos,r,h,.43,"09",RUST)
	# The fixed ladder sits on the east face, away from the sight glass.
	for s:float in [-1.,1.]:
		var at:=pos+X*(r+.07)+Z*s*.14
		b.pipe(at+Y*.11,at+Y*(h+.19),.017,CAST)
		for y:float in [.19,h-.13]:b.pipe(at+Y*y-X*.102,at+Y*y,.017,STEEL)
	for i in int(h/.13):
		var at:=pos+X*(r+.07)+Y*(.136+.13*i)
		b.pipe(at-Z*.14,at+Z*.14,.014,STEEL)

func _shed(b:Batch,p:Vector3,r:Vector2,height:float):
	b.block(p+Y*.029,Vector3(2.*r.x,.16,2.*r.y),.061,STEEL)
	b.block(p+Y*(height*.5),Vector3(2.*r.x-.19,height,2.*r.y-.19),.07,Color("9a7757"))
	var ridge:=p+Y*(height+.31)
	for side:float in [-1.,1.]:
		b.roof(ridge,Z*side*r.y-Y*.31,r.x*2.,[CAST,STEEL,RUST,Color("845a41"),STEEL])
		var at:=p+Z*side*(r.y-.083)
		b.block(at+Y*.498,Vector3(.84,.891,.061),.017,CAST)
		for j in 12:
			var tab:=at+Y*(.14+j*.069)+Z*side*.043
			b.beam(tab-X*.35,tab+X*.35,.033,.061,STEEL if j!=5 else RUST)

func set_quality(tier:int):grade=tier
func _assemble(key:String)->Lock.Assembly:
	var a:=Lock.Assembly.new(key,shade)
	add_child(a)
	return a

# Sample both axles on the actual bends. The towbar joins the hitch,
# so a cab can turn before the second cart reaches the same tangent.
static func point(m,d:float)->Vector2:
	var i:=clampi(m.distances.bsearch(d)-1,0,m.road.size()-2)
	var p:Vector2=m.road[i]
	return p+p.direction_to(m.road[i+1])*(d-m.distances[i])

func _link(a:Vector3,b:Vector3):
	if a.distance_squared_to(b)<.0004:return
	if links.size()<=used:
		var wire:=Batch.new()
		wire.pipe(Vector3.ZERO,X,.024,CAST,6)
		var n:=wire.finish("Hitch")
		add_child(n)
		links.append(n)
	var side:=(b-a).cross(Y).normalized()
	if side==Vector3.ZERO:side=X
	links[used].transform=Transform3D(Basis(b-a,side.cross(b-a).normalized(),side),a)
	links[used].show()
	used+=1

func _train(g,e:Dictionary,t:float):
	if not fleet.has(e.id):
		fleet[e.id]=[_assemble("tractor"),_assemble("lead"),_assemble("rear")]
	var units:Array=fleet[e.id]
	for i in units.size():
		var van:Lock.Assembly=units[i]
		van.visible=i<=e.carts
		if not van.visible:continue
		var offset:=Header.Cart.CAB*.5 if i==0 else Header.Cart.CAB+Header.Cart.SPAN*(i-.5)
		var at:float=e.distance+e.length*.5-offset
		var half:float=Lock.SPANS[van.key]*.332
		var a:=point(g.map,at-half)
		var b:=point(g.map,at+half)
		van.transform=Transform3D(Basis(Y,-a.angle_to_point(b)),_v((a+b)*.5,.033))
		van.motion(e,at,t,grade)
		if i:
			var pin:Vector3=units[i-1].socket(Vector3(2.552,.97,0.) if i==1 else Vector3(1.94,1.014,0.))
			for side in [-.561,.561]:_link(van.socket(Vector3(-1.724,1.037,side)),pin)
	preload("res://src/haul_trim.gd").ride(units[0],e,t,"siphon")
	for body in units:
		if not body.has_meta("finish_district"):preload("res://src/district_finish.gd").dress(body,e.type,"siphon")

func _loose(w:Dictionary,t:float):
	if not carts.has(w.id):
		var unit:=_assemble("rear" if w.tail else "lead")
		unit.set_meta("freed",t)
		carts[w.id]=unit
	var cart:Lock.Assembly=carts[w.id]
	var u:=smoothstep(0.,.48,t-float(cart.get_meta("freed")))
	var side:=-1. if w.tail else 1.
	var slide:=Vector2.from_angle(w.angle).orthogonal()*side*.59*u
	cart.position=_v(Vector2(w.x,w.z)+slide,.039+.074*sin(PI*u))
	cart.rotation=Vector3(.17*side*sin(PI*u),-w.angle+.14*side*u,.107*sin(PI*u))
	cart.bed.finish(grade,0.,.36)

func wreck_view(w:Dictionary)->Dictionary:
	if not w.get("cart",false) or not carts.has(w.id):return w
	var c:Lock.Assembly=carts[w.id]
	return {"x":c.position.x,"z":c.position.z,"height":c.position.y,"angle":-c.rotation.y}

func sync_local(g,t:float):
	used=0
	glass.scale.y=maxf(.025,float(g.water)/20.)
	var live:={}
	for e in g.enemies:
		if e.type!="chain":continue
		_train(g,e,t)
		live[e.id]=true
	for key in fleet.keys():
		if not live.has(key):
			for shell in fleet[key]:shell.free()
			fleet.erase(key)
	live.clear()
	for w in g.wrecks:
		if not w.get("cart",false):continue
		_loose(w,t)
		live[w.id]=true
	for key in carts.keys():
		if not live.has(key):
			carts[key].free()
			carts.erase(key)
	for rope in g.rules.cart.ropes:
		if not carts.has(rope.load):continue
		var hand:Dictionary=g.tower_at(rope.post)
		if hand.is_empty():continue
		if not eye_hook.is_valid():continue
		var a:Vector3=eye_hook.call(rope.post)
		if not a.is_finite():continue
		var b:Vector3=carts[rope.load].position+Y*.26
		var c:Vector3=a.lerp(b,.5)-Y*(.082+rope.age*.29)
		_link(a,c)
		_link(c,b)
	for i in range(used,links.size()):links[i].hide()
	var remaining:float=g.rules.open
	wash.visible=remaining>0.
	if wash.visible:
		var count:=0
		for cab in g.enemies:
			if count>=hulls.size():break
			if not g.rules.in_wash(g,cab):continue
			var axis:Vector2=Vector2.from_angle(cab.angle)*cab.length*.5
			hulls[count]=Vector4(cab.x,cab.z,axis.x,axis.y)
			count+=1
		var age:=Header.RELEASE-remaining
		surface.set_shader_parameter("clock",age)
		surface.set_shader_parameter("drain",1.-smoothstep(.05,1.1,remaining))
		surface.set_shader_parameter("opacity",smoothstep(.0,.33,remaining)*smoothstep(.0,.057,age))
		surface.set_shader_parameter("boats",count)
		surface.set_shader_parameter("hulls",hulls)
	for i in jets.size():
		var jet:MeshInstance3D=jets[i]
		jet.visible=remaining>.18
		if jet.visible:
			var d:=float(i)-2.5
			var length:=1.67+.21*sin(d*1.93+t*7.25)
			jet.rotation=Vector3(-atan2(.36,length),d*.272,0.)
			jet.scale.z=length
