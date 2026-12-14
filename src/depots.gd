extends RefCounted
## Waterworks kit. One cached surface for each moving part. The portrait and
## the placement ghost both use the same geometry as the working machine.
const Props = preload("res://src/props.gd")
const IRON := Color("39393a")
const SOOT := Color("212429")
const STEEL := Color("808886")
const EDGE := Color("b4b4a4")
const OXIDE := Color("8b3929")
const RED := Color("c55232")
const COPPER := Color("b46d42")
const BRASS := Color("dba458")
const PAINT := Color("e2d5b4")
const MAIN := Color("42847e")
const HEIGHT := {"repeater":.68}
var _parts := {}
var _surface := StandardMaterial3D.new()

func _init():
	_surface.vertex_color_use_as_albedo = true
	_surface.roughness = .91
	_surface.cull_mode = BaseMaterial3D.CULL_DISABLED

func spawn(key:String,container:Node,branch:int) -> Node3D:
	var type := key.left(-1)
	var level := int(key.right(1))
	var variant := key+str(branch) if level>1 else key
	var rise := 1.+.17*(level-1)
	if not _parts.has(variant):
		var base := Props.new()
		var top := Props.new()
		var extra := Props.new()
		match type:
			"repeater": _ratchet(base,top,extra,level,branch)
		var k := 1.+.085*(level-1)
		var radius := 0.
		for v in base.verts:
			radius = maxf(radius,Vector2(v.x,v.z).length())
		var width := .87*k/radius
		_parts[variant] = [_finish(base,Vector3(width,rise,width)),_finish(top,Vector3.ONE*k),
			_finish(extra,Vector3.ONE*k) if level>1 else null]
	var model := Node3D.new()
	model.name = key
	container.add_child(model)
	var parts:Array = _parts[variant]
	_mount(model,"Plinth",parts[0])
	var head := _mount(model,"Head",parts[1])
	head.position.y = HEIGHT[type]*rise
	if level>1:
		_mount(head,"Fittings",parts[2])
	return model

func _mount(parent:Node,label:String,mesh:Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = _surface
	parent.add_child(part)
	return part

static func _finish(p:Props,scale:Vector3) -> ArrayMesh:
	for i in p.colors.size():
		p.colors[i] = p.colors[i].srgb_to_linear()
		p.verts[i] *= scale
		p.normals[i] = (p.normals[i]/scale).normalized()
	var instance := p.mesh()
	var mesh := instance.mesh as ArrayMesh
	instance.free()
	return mesh

# Rings have a consistent winding, including on tilted hardware.
static func _rim(at:Vector3,normal:Vector3,r:float,n:int) -> PackedVector3Array:
	var x := normal.cross(Vector3.UP if absf(normal.y)<.95 else Vector3.LEFT).normalized()*r
	var ring := PackedVector3Array()
	for i in n:
		ring.append(at+x.rotated(normal,-TAU*i/n))
	return ring

static func _rod(p:Props,a:Vector3,b:Vector3,r:float,c:Color,n:=8,tip:=-1.):
	var dir := (b-a).normalized()
	var rim := _rim(b,dir,r if tip<0. else tip,n)
	p.band(_rim(a,dir,r,n),rim,c)
	p.cap(rim,c)

static func _bag(p:Props,a:float,y:float,cloth:Color):
	var pos := Vector3(.73*cos(a),y,.73*sin(a))
	var rings := []
	for i in 3:
		var ring := PackedVector3Array()
		var k := [.78,1.,.8][i] as float
		for u in 8:
			var angle := TAU*(u+.5)/8
			var corner := Vector3(.18*cos(angle)*k,i*.094,.29*sin(angle)*k)
			ring.append(pos+corner.rotated(Vector3.UP,-a))
		if i: p.band(rings.back(),ring,cloth.darkened(.21) if i==1 else cloth)
		rings.append(ring)
	p.cap(rings.back(),cloth)

static func _ratchet(p:Props,t:Props,f:Props,l:int,b:int):
	# Staggered rows of ballast sacks around a patched pump mounting.
	_rod(p,Vector3.ZERO,Vector3(0,.14,0),.78,IRON,10)
	for i in range(-3,5):
		_bag(p,i*.73,.035,Color("ae9672") if i%3 else Color("8e7759"))
	for i in range(-1,1+l):
		_bag(p,(i+.5)*.73,.21,Color("c0a987") if i%2 else Color("aa8968"))
	p.box(Vector3(0,.29,0),Vector3(.7,.35,.64),OXIDE)
	p.box(Vector3(0,.46,0),Vector3(.78,.09,.71),STEEL)
	for s in [-1.,1.]:
		p.box(Vector3(.03,.3,s*.34),Vector3(.115,.3,.08),RED)
	_rod(p,Vector3(0,.49,0),Vector3(0,.68,0),.33,SOOT)
	_rod(p,Vector3(0,.53,0),Vector3(0,.61,0),.35,RED)
	t.box(Vector3(0,.09,0),Vector3(.69,.18,.6),IRON)
	t.box(Vector3(-.12,.315,0),Vector3(.85,.3,.37),SOOT)
	t.box(Vector3(-.2,.365,0),Vector3(.63,.31,.43),RED)
	t.box(Vector3(-.48,.395,0),Vector3(.13,.29,.45),OXIDE)
	t.box(Vector3(-.38,.522,.01),Vector3(.1,.015,.4),PAINT)
	t.box(Vector3(-.1,.529,.17),Vector3(.22,.03,.049),EDGE)
	t.box(Vector3(-.09,.532,-.19),Vector3(.11,.031,.06),OXIDE)
	_rod(t,Vector3(-.12,.517,0),Vector3(-.12,.548,0),.131,MAIN)
	for angle in [0.,PI*.5]:
		t.box(Vector3(-.12,.56,0),Vector3(.19,.03,.042),PAINT,angle)
	t.box(Vector3(-.19,.17,.407),Vector3(.49,.3,.235),STEEL)
	t.box(Vector3(-.19,.304,.407),Vector3(.52,.057,.27),IRON)
	for i in 5:
		t.box(Vector3(-.18,.345+.083*sin(i*.73),.23+.062*i),Vector3(.226,.053,.048),BRASS)
	if l==1 or b==1:
		_rod(t,Vector3(.17,.34,0),Vector3(1.14,.34,0),.087,STEEL)
		_rod(t,Vector3(.88,.34,0),Vector3(1.17,.34,0),.119,IRON)
		_rod(t,Vector3(.17,.34,0),Vector3(.53,.34,0),.135,IRON)
	if l==1: return
	if b==0:
		# Redline's fluted industrial drum and Double clutch's paired side wheels.
		for i in 5:
			var offset := Vector3(0,.34+.149*cos(TAU*i/5),.149*sin(TAU*i/5))
			_rod(f,offset+Vector3.RIGHT*.25,offset+Vector3.RIGHT*1.17,.069,STEEL,6)
		_rod(f,Vector3(.12,.34,0),Vector3(.44,.34,0),.273,OXIDE,10)
		_rod(f,Vector3(.34,.34,0),Vector3(.47,.34,0),.282,RED,10)
		_rod(f,Vector3(.84,.34,0),Vector3(.99,.34,0),.234,SOOT,10)
		_rod(f,Vector3(.86,.34,0),Vector3(.9,.34,0),.24,EDGE,10)
		if l==3:
			f.box(Vector3(-.56,.35,0),Vector3(.37,.38,.6),RED)
			for s in [-1.,1.]:
				_rod(f,Vector3(-.46,.31,s*.17),Vector3(-.46,.31,s*.56),.307,IRON,10)
				_rod(f,Vector3(-.46,.31,s*.48),Vector3(-.46,.31,s*.61),.255,RED,10)
				_rod(f,Vector3(-.46,.31,s*.6),Vector3(-.46,.31,s*.64),.102,BRASS)
	else:
		# The sky watch salvaged these listening dishes from a weather station.
		for s in ([-1.,1.] if l==3 else [-1.]):
			var hub := Vector3(-.23,.64,.4*s)
			_rod(f,Vector3(-.24,.1,s*.24),hub,.068,STEEL)
			var axis := Vector3(.62,.8,0).normalized()
			var rim := _rim(hub+axis*.14,axis,.35,10)
			f.band(_rim(hub,axis,.086,10),rim,PAINT)
			f.band(rim,_rim(hub+axis*.19,axis,.355,10),COPPER)
			_rod(f,hub,hub+axis*.29,.039,IRON)
		if l==3:
			_rod(f,Vector3(.23,.34,0),Vector3(.77,.34,0),.16,RED)
			for i in 3:
				var center := Vector3(.31+.13*i,.34,0)
				_rod(f,center,center+Vector3.RIGHT*.047,.18,IRON)
