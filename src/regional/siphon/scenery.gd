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
var bypass:MeshInstance3D
var drive:MeshInstance3D
var outboard:MeshInstance3D
var pump_rod:MeshInstance3D
var pump_piston:MeshInstance3D
const SHAFT:=Vector3(2.365,.69,-.912)
const WASHED=Color("a38160")
const PALE=Color("c4b494")
const SILT=Color("755639")
const VIN=preload("res://src/yard_steel.gd")
var fleet:={}
var carts:={}
var links:=[]
var used:=0
var shade:MeshInstance3D
var grade:=2
var eye_hook:=Callable()

func light(sun,camera):
	sun.position=Vector3(-10.,13.,4.)
	sun.light_color=Color("ffe4c3")
	sun.light_energy=1.052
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
		# Bleached flume topping wears out at the heavy wheel tracks.
		# Preserve the shader's shoulder-distance channel and all paint.
		for i in _split:
			var surface_col:Color=batch.colors[i]
			if surface_col.a>.95:continue
			var exposed:=1.-smoothstep(2.55,6.3,float(batch.verts[i].z))
			batch.colors[i]=surface_col.lerp(Color(.603,.538,.456,surface_col.a),exposed*.205)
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
	# Give-way teeth are on the final straight of the inspection shelf.
	# Restore the through-line where the carriageway passes the mouth.
	var hub:=_v(Site.FLUME[-3],.041)
	for side:float in [-.64,-.32,.32,.64]:
		var start:=hub+X*side
		batch.triangle(start-X*.106,start+X*.106,start-Z*.235,Color("ad9c82"))
	var p:Vector2=Site.DELIVERY[0]
	var run:Vector2=Site.BRAKE[-2].direction_to(p)
	_FDWear.stripe(batch,_v(p-run*1.48,.038),_v(p-run*.88,.038),.067,Color("ba945a"))

# Record the timbers while fitting the supply line. Their positions
# include the small individual bends and offsets chosen by the fitter.
class PipeYard extends Batch:
	var supports:Array[Vector3]=[]
	var fitting:=false
	func beam(a:Vector3,b:Vector3,w:float,d:float,c:Color):
		if fitting and a.y<0. and b.y>0.:supports.append(a)
		super(a,b,w,d,c)

func build_site(map):
	var b:=PipeYard.new()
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
	# The former swale is a colour variation of the ground itself; there
	# is no second hard-edged surface over the desert.
	var swales:=[
		[Vector2(-17.73,-8.09),Vector2(-16.42,-6.58),Vector2(-14.19,-6.09),Vector2(-12.11,-5.32),Vector2(-11.78,-2.58)],
		[Vector2(-11.59,.13),Vector2(-10.69,1.96),Vector2(-8.16,2.88),Vector2(-3.22,3.63),Vector2(-.46,5.69),Vector2(2.37,6.17)],
		[Vector2(24.66,-5.57),Vector2(18.52,-5.37),Vector2(15.93,-3.16),Vector2(14.24,1.33),Vector2(15.13,4.02),Vector2(18.87,5.44)]]
	var soil_start:=b.verts.size()
	var sampled:={}
	for j in 50:
		for i in 80:
			var o:=Vector3(i*.8-32.,-.026,j*.8-20.)
			var n:=b.verts.size()
			b.quad(o,o+X*.8,o+X*.8+Z*.8,o+Z*.8,CAST)
			for k in range(n,b.verts.size()):
				var p:=b.verts[k]
				if sampled.has(p):
					b.colors[k]=sampled[p]
					continue
				var v:=paint.get_noise_2d(p.x,p.z)+.15*paint.get_noise_2d(p.x*7.,p.z*7.)
				var pale:=clampf(.47+.52*v+.19*sin(p.x*.23+p.z*.32),.04,.93)
				var nearest:=2.
				var point:=Vector2(p.x,p.z)
				for bed in swales:
					for m in range(1,bed.size()):
						nearest=minf(nearest,point.distance_to(Geometry2D.get_closest_point_to_segment(point,bed[m-1],bed[m])))
				var silt:=1.-smoothstep(.08,1.366,nearest+.4*v)
				b.colors[k]=Color("714833").lerp(Color("c3986c"),pale-.24*silt)
				sampled[p]=b.colors[k]
	var soil_end:=b.verts.size()
	for i in [6,7,8]:
		var datum:Array=Site.WORKS[i]
		var dir:=X.rotated(Y,datum[3])
		var depth:=Z.rotated(Y,datum[3])
		for k in 67:
			var delta:=Vector2(r.randf_range(-1.,1.),r.randf_range(-1.,1.))
			var at:Vector3=_v(datum[1],-.061)+dir*delta.x*datum[2].x+depth*delta.y*datum[2].y
			var size:=maxf(.24,1.14-.9*delta.length_squared())
			if i==6 and at.z+size*.83> -2.11:continue
			if _near_pipe(Vector2(at.x,at.z),size*.84+.28):continue
			rock.stone(b,at,size*.76,size*.67,size*r.randf_range(1.04,1.65),
				r.randf_range(-.42,.41),CUT[0],CUT[1].lerp(CUT[2],r.randf()),CUT[3])
	# Freight yard access ends on a door or joins an open road.
	_sediment(b,map,r)
	West.drive(b,Header.ACCESS[0],962,WASHED,-.013,.7)
	West.drive(b,Header.ACCESS[1],172,WASHED,-.013,.79)
	West.drive(b,Header.ACCESS[2],189,WASHED,-.013,.56)
	_unloading_bay(b)
	for i in [1,2,4]:
		var entry:Array=Site.WORKS[i]
		var center:=_v(entry[1])+Z*(.08 if i==1 else 0.)
		var extent:Vector2=entry[2]
		if i==1:extent.y=.709
		var height:float={1:.95,2:1.19,4:1.34}[i]
		_shed(b,center,extent,height)
		_building(b,center,extent,i,height)
	# The header is a low horizontal receiver on stub saddles so the
	# pressure vessel and the feed stay in frame below the header strip.
	_receiver(b)
	_tank(b,_v(Site.WORKS[3][1]),1.69,2.44)
	_yard_stock(b,_stocks)
	glass=West.meter(b,PIN,Vector3(24.57,.0,8.03),Color("5aa49a"))
	add_child(glass)
	# Pressurised line west of the flume, buried at the carriageway.
	b.fitting=true
	for branch in Header.SUPPLY.slice(1):
		var feed:Array=branch.duplicate()
		if feed.front()==Header.SUPPLY[2].front():
			feed[0]=Vector2(14.18,-11.49)
			feed.insert(1,Vector2(15.46,-11.81))
		if feed.back()==Header.SUPPLY[1].back():
			feed[0]=Vector2(9.493,-11.71)
			feed[-1]=Header.NOZZLE+Vector2(.16,.017)
		for j in range(1,feed.size()):
			b.supply(_v(feed[j-1],.33),_v(feed[j],.33),.125,-.022,MAIN)
	b.fitting=false
	_footings(b,soil_start,soil_end)
	_buffers(b)
	_recirc(b)
	var tip:=_v(Header.NOZZLE)
	_escape(b,tip)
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
	# Parabolic streams cast no hard shadows. The outlet face stays
	# connected even as the head drops at the end of the cycle.
	var foam:=StandardMaterial3D.new()
	foam.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	foam.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	foam.albedo_color=Color(.59,.76,.71,.51)
	for i in 7:
		var spray:=Batch.new()
		var previous:=Vector3.ZERO
		for k in range(1,10):
			var d:=k/9.
			var next:=-Z*d+Y*(.19*d-.57*d*d)
			spray.pipe(previous,next,.031-.014*d,STEEL,6,.026-.014*d)
			previous=next
			if k>6:
				var drop:=next+X*r.randf_range(-.062,.062)+Y*r.randf_range(-.026,.063)
				spray.triangle(drop,drop+X*.019,drop+Y*.032-Z*.024,STEEL)
		var jet:=spray.finish("Header stream")
		jet.position=tip+Y*(.424+(i%2)*.031)-Z*.328+X*(i-3)*.029
		jet.material_override=foam
		jet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jet.hide()
		jets.append(jet)
		add_child(jet)
	fixed_surface.add_child(b.finish("Siphon works"))
	shade=preload("res://src/rigs.gd")._shadow_mesh()
	shade.hide()
	add_child(shade)

# Darken the original ground vertices under fixed plant. No transparent
# decal, extra material or extra shadow pass. A repaired rack leaves a
# faint stain where the spare lengths rested even after it moves away.
func _footings(b:PipeYard,start:int,end:int):
	var pads:Array[Rect2]=[]
	for i in [1,2,4]:
		var entry:Array=Site.WORKS[i]
		var reach:Vector2=entry[2]
		if i==1:reach.y=.709
		pads.append(Rect2(entry[1]-reach,reach*2.))
	var sole:=Vector2(SHAFT.x+.328,SHAFT.z-.229)
	pads.append(Rect2(sole-Vector2(1.195,.515),Vector2(2.39,1.03)))
	for pos in [Vector2(-24.16,.584),Vector2(-4.398,2.927),Vector2(21.42,3.36),Vector2(-1.951,3.111)]:
		pads.append(Rect2(pos-Vector2(.72,.36),Vector2(1.44,.72)))
	var shades:={}
	for i in range(start,end):
		var v:=b.verts[i]
		if not shades.has(v):
			var at:=Vector2(v.x,v.z)
			var gap:=maxf(0.,at.distance_to(Site.WORKS[3][1])-1.79)
			for pad in pads:
				gap=minf(gap,at.distance_to(at.clamp(pad.position,pad.end)))
			shades[v]=b.colors[i].darkened(.38*(1.-smoothstep(.0,.88,gap)))
		b.colors[i]=shades[v]
	# Little iron-oxide fans at the actual trestle feet. The ground is
	# at -0.026 and the service drives above this lip take precedence.
	for foot in b.supports:
		var p:=Vector3(foot.x,-.021,foot.z)
		var width:=.198+.027*sin(p.x*2.39)
		var reach:=.214+.032*cos(p.z*3.31)
		for i in 8:
			var a:=i*TAU/8.
			var q:=p+Vector3(width*cos(a),0.,reach*sin(a))
			var z:=p+Vector3(width*cos(a+PI/4),0.,reach*sin(a+PI/4))
			b.triangle(p,q,z,Color("3f2d24"))
			b.colors[-1]=Color("876045")
			b.colors[-2]=Color("876045")
		b.triangle(p+Y*.001+Z*.102-X*.054,p+Y*.001+Z*.122+X*.089,
			p+Y*.001+Z*(reach+.141)+X*.113,Color("945336"))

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
	_clear_stock(g.towers)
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
	var stroke:=smoothstep(0.,.28,remaining)*smoothstep(-.02,.24,Header.RELEASE-remaining)
	bypass.position=_v(Header.NOZZLE,.59+.152*stroke)
	# Crank acceleration is tied to simulated pressure, independent of FPS.
	# Integrate the phase analytically so seeks, pauses and retries agree.
	var phase:float=g.rules.clock
	var dt:=maxf(0.,phase-Header.START)
	var periods:=floorf(dt/Header.PERIOD)
	var surge:=periods*Header.RELEASE+minf(Header.RELEASE,fmod(dt,Header.PERIOD))
	var angle:=phase*3.08+surge*4.34
	drive.rotation.z=angle
	outboard.rotation.z=angle*2.
	var journal:=SHAFT+Z*.092+X.rotated(Z,angle)*.207
	var foot:=Vector3(journal.x+sqrt(.86*.86-pow(journal.y-SHAFT.y,2)),SHAFT.y,journal.z)
	pump_rod.position=journal
	pump_rod.rotation.z=atan2(foot.y-journal.y,foot.x-journal.x)
	pump_piston.position=foot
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
			var d:=float(i)-3.
			var length:=1.67+.21*sin(d*1.93+t*7.25)
			jet.rotation=Vector3(0.,d*.219+.032*sin(t*8.1+d),0.)
			jet.scale.z=length*(.44+.56*stroke)

# A return booster sits in the cut-out at the foot of the abutment.
# The cylinder taps the standing main. Both belt wheels have the same
# peripheral speed, with a .414 stroke from a .207 crank throw.
func _wheel(at:Vector3,r:float,keyed:bool)->MeshInstance3D:
	var wheel:=Batch.new()
	wheel.pipe(-Z*.076,Z*.047,.077,CAST,14)
	wheel.pipe(Z*.037,Z*.067,.058,STEEL,8)
	for i in 24:
		var a:=X.rotated(Z,i*TAU/24.)
		var end:=X.rotated(Z,(i+1)*TAU/24.)
		wheel.beam(a*r,end*r,.074,.049,CAST)
		wheel.beam(a*(r-.022)+Z*.029,end*(r-.022)+Z*.029,.044,.032,RUST if i>2 else PALE)
		if i%4==0:wheel.beam(a*.062,a*(r-.017),.044,.04,RUST)
	if keyed:
		wheel.beam(Z*.04,X*.21+Z*.04,.064,.049,STEEL)
		wheel.pipe(X*.207+Z*.031,X*.207+Z*.105,.037,STEEL,10)
	var part:=wheel.finish("Return crank" if keyed else "Drive pulley")
	part.position=at
	add_child(part)
	return part

func _recirc(b:Batch):
	var hub:=SHAFT-X*.702
	var sole:=SHAFT+Vector3(.328,-.636,-.229)
	b.block(sole,Vector3(2.39,.178,1.03),.05,Color("887362"))
	for offset:float in [-.702,0.]:
		var at:=SHAFT+Vector3(offset,-.54,-.303)
		b.block(at,Vector3(.39,.104,.643),.027,STEEL)
		for side:float in [-1.,1.]:
			b.beam(at+X*.161*side,at+Y*.54,.08,.103,CAST)
		b.pipe(at+Y*.54-Z*.131,at+Y*.54+Z*.313,.057,STEEL)
	b.pipe(hub-Z*.639,hub-Z*.149,.215,MAIN,14)
	for i in 6:
		var at:=hub-Z*(.22+i*.073)
		b.pipe(at-Z*.035,at,.242,Color("4e7770"),12)
	b.block(hub+Y*.243-Z*.42,Vector3(.25,.106,.27),.017,CAST)
	drive=_wheel(SHAFT,.328,true)
	outboard=_wheel(hub,.164,false)
	for s:float in [-1.,1.]:
		var tangent:=Vector3(-.164/.702,s*.972,0.)
		b.beam(hub+tangent*.181-Z*.013,SHAFT+tangent*.345-Z*.013,.041,.015,Color("292822"))
	var cylinder:=SHAFT+X*1.347+Z*.092
	b.pipe(cylinder-X*.185,cylinder+X*.197,.171,MAIN,18)
	for side:float in [-1.,1.]:
		var joint:=cylinder+X*side*.189
		b.pipe(joint-X*.026,joint+X*.026,.19,CAST,16)
		b.pipe(joint-Y*.492,joint-Y*.141,.053,STEEL)
	b.block(Vector3(cylinder.x,.181,cylinder.z),Vector3(.568,.124,.334),.028,CAST)
	var tap:=cylinder+X*.078-Z*.496
	b.pipe(tap,cylinder+X*.078,.076,RUST)
	b.pipe(tap-Y*.366,tap+Y*.108,.082,MAIN,10)
	b.pipe(tap+Y*.067,tap+Y*.14,.114,STEEL,12)
	var arm:=Batch.new()
	arm.beam(Vector3.ZERO,X*.86,.053,.074,Color("a79f88"))
	for end:float in [0.,.86]:
		arm.pipe(X*end-Z*.036,X*end+Z*.04,.061,STEEL,11)
		arm.pipe(X*end+Z*.04,X*end+Z*.059,.036,CAST,6)
	pump_rod=arm.finish("Big end")
	add_child(pump_rod)
	var piston:=Batch.new()
	piston.pipe(Vector3.ZERO,X*.549,.031,Color("ccbd9a"))
	pump_piston=piston.finish("Plunger")
	add_child(pump_piston)

func _escape(b:Batch,tip:Vector3):
	b.block(tip,Vector3(.79,.158,.72),.054,Color("827563"))
	b.pipe(tip+Y*.059,tip+Y*.53,.212,MAIN,18)
	for h:float in [.094,.493]:
		b.pipe(tip+Y*h,tip+Y*(h+.048),.232,CAST,18)
		for i in 6:
			var bolt:=tip+Y*(h+.044)+X.rotated(Y,i*PI/3.)*.208
			b.pipe(bolt,bolt+Y*.033,.019,STEEL,6)
	var lip:=tip+Y*.436
	b.pipe(lip-Z*.104,lip-Z*.302,.133,MAIN,16,.151)
	b.pipe(lip-Z*.302,lip-Z*.327,.169,STEEL,16)
	b.pipe(lip-Z*.327,lip-Z*.333,.133,CAST,16)
	var cap:=Batch.new()
	cap.pipe(-Y*.327,Vector3.ZERO,.048,STEEL,10)
	cap.pipe(-Y*.048,Y*.037,.171,RUST,16)
	cap.pipe(Y*.033,Y*.06,.094,STEEL,12)
	bypass=cap.finish("Lift valve")
	bypass.position=tip+Y*.59
	add_child(bypass)

func _buffers(b:Batch):
	for end in Header.SINKS:
		var p:=_v(end)
		b.block(p,Vector3(.54,.164,.54),.06,Color("95856b"))
		b.pipe(p+Y*.07,p+Y*.382,.139,MAIN,13)
		b.pipe(p+Y*.084,p+Y*.127,.215,STEEL,15)
		b.pipe(p+Y*.376,p+Y*.459,.151,CAST,12)
		b.pipe(p+Y*.446,p+Y*.484,.109,RUST,10)

func _receiver(b:Batch):
	var hub:=Vector3(13.226,.512,-11.491)
	for s:float in [-1.,1.]:
		var stand:=hub+X*s*.639
		b.block(stand-Y*.43,Vector3(.159,.32,.656),.027,Color("8e7e6b"))
	b.pipe(hub-X*.831,hub+X*.831,.398,MAIN,24)
	for s:float in [-1.,1.]:
		var cheek:=hub+X*s*.831
		b.pipe(cheek,cheek+X*s*.16,.396,MAIN,24,.21)
		var feed:=cheek+X*s*.151
		b.pipe(feed,feed-Y*.187,.103,MAIN)
		if s<0.:b.pipe(feed-Y*.181,Vector3(11.38,.33,feed.z),.116,MAIN)
		for offset:float in [.639,.823]:
			var hoop:=hub+X*s*offset
			b.pipe(hoop-X*.037,hoop+X*.037,.41,STEEL if offset<.8 else CAST,24)
	b.pipe(hub+Y*.361,hub+Y*.44,.154,CAST,12)
	b.pipe(hub+Y*.431,hub+Y*.472,.179,RUST,16)
	VIN._stamp(b,hub+Z*.405,X*.232,Y*.075,"09")

static func _near_pipe(p:Vector2,limit:float)->bool:
	for span in Header.SUPPLY:
		for j in range(1,span.size()):
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,span[j-1],span[j]))<limit*limit:return true
	return false

# Alkali and windblown silt along the old overflow and the rock toes,
# rather than all-over grit. Keep the tyre lanes and walk-up clear.
func _sediment(b:Batch,map,r:RandomNumberGenerator):
	var scatter:=preload("res://src/geology.gd").new(976)
	var stain:=FastNoiseLite.new()
	stain.frequency=.49
	stain.seed=371
	var ochre:=Color("906242")
	var rules:=Header.new()
	for i in 427:
		var c:=Vector2(r.randf_range(-28.,28.),r.randf_range(-12.,12.43))
		if map.distance_to_road(c)<1.66 or c.x>17. and c.y>4.45:continue
		if stain.get_noise_2dv(c)< -.106:continue
		for j in r.randi_range(2,10):
			var q:=c+Vector2(r.randfn(0.,.349),r.randfn(0.,.196))
			if c.distance_to(q)>.57:continue
			var z:=r.randf_range(.036,.139)
			scatter.stone(b,_v(q,-.032),z,z*.73,z*r.randf_range(.22,.64),r.randf_range(-.6,.28),SILT,ochre.lerp(WASHED,r.randf()),WASHED)
		if r.randf()<.49 or _near_pipe(c,.42) or rules.build_reason(map,c)!="":continue
		var foot:=_v(c,-.031)
		for j in r.randi_range(9,22):
			var stem:=X.rotated(Y,r.randf()*TAU)
			var tip:=foot+stem*r.randf_range(.07,.165)+Y*r.randf_range(.078,.123)-X*.042
			b.triangle(foot,foot+stem*.087,tip,Color("6c5934").lerp(Color("b29354"),r.randf()))
			b.triangle(foot,foot+Z.rotated(Y,j)*.043,tip,Color("9e7e4f"))

func _building(b:Batch,center:Vector3,r:Vector2,id:int,high:float):
	var front:=center+Z*(r.y-.078)
	var beam:=front+Y*high
	var fascia:=Color("614b3c")
	b.beam(beam-X*(r.x-.04),beam+X*(r.x-.04),.092,.081,fascia)
	for s:float in [-1.,1.]:
		var edge:=front+s*X*(r.x-.142)
		b.beam(edge+Y*.09,edge+Y*high,.079,.101,CAST)
		var roof_end:=center+X*(r.x-.09)*s
		b.triangle(roof_end+Z*(r.y-.096)+Y*high,roof_end-Z*(r.y-.096)+Y*high,roof_end+Y*(high+.309),fascia)
		if id!=1 or s>0.:
			var jamb:=front+X*(r.x*.52+.193)*s+Y*.563
			b.block(jamb,Vector3(.41,.357,.059),.023,CAST)
			for k in [-1,1]:
				b.box(jamb+X*(.093*k)+Z*.032,Vector3(.158,.283,.028),Color("506166"))
			b.block(jamb-Y*.177+Z*.042,Vector3(.47,.053,.189),.012,STEEL)
	if id!=1:
		var hood:=beam-Y*.08+Z*.18
		for s:float in [-1.,1.]:
			var pin:=hood+X*.498*s
			b.beam(pin-Z*.174-Y*.27,pin+Z*.114-Y*.081,.039,.043,CAST)
		b.roof(hood-Z*.141,Z*.34-Y*.084,1.179,[MAIN,Color("647267"),RUST,MAIN],false)
		var sign:=beam+X*(r.x*.537)+Y*.025+Z*.07
		b.block(sign,Vector3(.771,.228,.052),.013,MAIN)
		VIN._stamp(b,sign+Z*.028,X*.304,Y*.062,"PUMP" if id==4 else "SHED")
		# Ridge monitor set on the truss, not loose on top of the tin.
		var crown:=center+Y*(high+.264)-X*r.x*.218
		var half:=.266*r.x
		b.block(crown,Vector3(half*2.,.276,.442),.034,CAST)
		for j in 3:
			var edge:=crown+Y*(j*.066-.027)+Z*.236
			b.beam(edge-X*half,edge+X*half,.055,.034,STEEL)
		b.roof(crown+Y*.21-Z*.288,Z*.572-Y*.076,half*2.+.106,[RUST,STEEL,Color("6c6956")])
	if id==4:
		for offset:float in [1.31,1.71]:
			var foot:=center+X*offset+Y*(high+.169)+Z*.211
			b.pipe(foot,foot+Y*.46,.066,CAST,12)
			b.pipe(foot,foot+Y*.072,.122,STEEL)
			b.pipe(foot+Y*.448,foot+Y*.513,.118,RUST,12,.032)
			b.pipe(foot+Y*.37,foot+Y*.405,.074,STEEL,12)
	if id==2:
		var lead:=front-X*(r.x-.154)-Y*.03+Z*.101
		b.pipe(lead,lead+Y*high,.031,RUST)
		b.pipe(lead+Y*.07,lead+Y*.018+Z*.213,.034,STEEL)
		b.lead(lead+Y*.88,beam-X*.39,.198,.011)

# Empty pipe crates, stands, repair truck and lifting chain all fit on
# movable flats. A player can requisition the same strip for any crew.
func _pipe_rack(b:Batch,p:Vector3,yaw:float,rows:int):
	var axis:=X.rotated(Y,yaw)
	var side:=axis.cross(Y)
	for s:float in [-1.,1.]:
		var seat:=p+axis*.587*s
		b.block(seat+Y*.027,Vector3(.194,.126,1.043),.017,CAST,yaw)
		for t:float in [-1.,1.]:
			var foot:=seat+side*.471*t
			b.beam(foot+Y*.044,foot+Y*(.375 if rows==1 else .571),.052,.035,RUST)
	for tier in rows:
		for j in 3-tier:
			var hub:=p+side*(.299*(j-1.+.5*tier))+Y*(.233+tier*.25)+axis*(.047*sin(j+tier*4.))
			b.pipe(hub-axis*.931,hub+axis*.931,.144,MAIN if j!=2 else Color("855039"),12)
			for s:float in [-1.,1.]:
				var lip:=hub+axis*s*.907
				b.pipe(lip-axis*.052,lip+axis*.052,.153,STEEL,12)
				b.pipe(lip+axis*.05*s,lip+axis*.061*s,.117,CAST,12)

func _stocks(b:Batch,store:Callable):
	# Branch tracks run to the keeper's parts truck, the abutment service
	# pad and the dismantled east bypass. Keep the freight lanes untouched.
	West.drive(b,[Vector2(-22.6,2.23),Vector2(-22.03,1.51),Vector2(-21.88,-.55)],51,Color("9e7658"),-.008,.536)
	West.drive(b,[Vector2(.66,7.76),Vector2(.69,5.6),Vector2(-.52,4.23),Vector2(-1.65,3.11)],27,Color("a77f5c"),-.011,.674)
	West.drive(b,[Vector2(13.59,7.06),Vector2(13.71,5.72),Vector2(14.07,3.25),Vector2(15.95,2.18),Vector2(20.47,2.01)],73,Color("aa8764"),-.01,.581)
	_pipe_rack(store.call(),Vector3(-24.16,0.,.584),-.194,2)
	_pipe_rack(store.call(),Vector3(-4.398,0.,2.927),-.061,1)
	_pipe_rack(store.call(),Vector3(21.42,0.,3.36),.294,2)
	var truck:Batch=store.call()
	truck.park(Vector3(-21.84,-.023,-.494),-1.422,1,Color("667264"))
	var fitter:Batch=store.call()
	fitter.park(Vector3(20.76,-.022,1.92),.229,2,Color("89644c"))
	var pump:Batch=store.call()
	pump.pump_motor(Vector3(-1.951,0.,3.111))
	# Travelling chain hoist, with a free hook over the repair skid.
	var p:=Vector3(-1.993,0.,3.019)
	for s:float in [-1.,1.]:
		var mast:=p+s*X*.943
		var saddle:=mast+Y*1.327
		for t:float in [-1.,1.]:
			var base:=mast+Z*t*.497
			pump.beam(base,saddle,.057,.073,Color("886044"))
			pump.block(base,Vector3(.228,.138,.202),.021,CAST)
		pump.beam(mast-Z*.54+Y*.079,mast+Z*.54+Y*.079,.082,.062,STEEL)
	pump.beam(p-X*1.096+Y*1.337,p+X*1.096+Y*1.337,.134,.108,Color("956138"))
	var hoist:=p+Y*1.247+X*.192
	pump.block(hoist,Vector3(.203,.164,.201),.028,CAST)
	pump.pipe(hoist,hoist-Y*.35,.019,STEEL)
	pump.pipe(hoist-Y*.35,hoist-Y*.403+X*.097,.018,STEEL)
	pump.pipe(hoist-Y*.403+X*.097,hoist-Y*.316+X*.113,.018,STEEL)
