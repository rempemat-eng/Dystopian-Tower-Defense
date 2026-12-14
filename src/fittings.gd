extends RefCounted
## A fixed chassis, rotating salvage head and specialist attachment. Geometry
## is built once per variant and shared by the atlas, ghost and battlefield.
const Props = preload("res://src/props.gd")
const IRON := Color("302b32")
const STEEL := Color("867975")
const RED := Color("f1492d")
const OXIDE := Color("92261d")
const COPPER := Color("dd7238")
const BRASS := Color("e29b43")
const GOLD := Color("ffb726")
const MINT := Color("55ddd2")
const ICE := Color("c6fff4")
const WHITE := Color("fff5d2")
const BONE := Color("f4e1b5")
const PETROL := Color("125054")
const IRIS := Color("b48bff")
const PLUM := Color("512a6c")
const SUN := Color("fff898")
const HEIGHT := {"repeater":.68, "arc":1.13, "mortar":.76, "winch":.83, "flare":1.04}

var _stock := {}
var _bases := {}
var _tools := {}
var _surface := StandardMaterial3D.new()

func _init():
	_surface.vertex_color_use_as_albedo = true
	_surface.roughness = .94
	_surface.cull_mode = BaseMaterial3D.CULL_DISABLED

func fit(model: Node3D, type: String, branch: int, level: int) -> void:
	var base := model.find_child("Plinth",true,false) as MeshInstance3D
	var head := model.find_child("Head",true,false) as MeshInstance3D
	var key := type+str(level)
	if not _stock.has(key):
		_stock[key] = _enamel(head.mesh,type,level)
		var p := Props.new()
		match type:
			"repeater": _tracks(p,level)
			"arc": _insulator(p,level)
			"mortar": _outriggers(p,level)
			"winch": _gantry(p,level)
			"flare": _sun_stand(p,level)
		_bases[key] = _finish(p,level,false)
	base.mesh = _bases[key]
	base.material_override = _surface
	head.mesh = _stock[key]
	head.position.y = HEIGHT[type] * _height(level)
	if branch < 0 or level < 2:
		return
	key += str(branch)
	if not _tools.has(key):
		var p := Props.new()
		match type:
			"repeater": _repeater(p,branch,level==3)
			"arc": _arc(p,branch,level==3)
			"mortar": _mortar(p,branch,level==3)
			"winch": _winch(p,branch,level==3)
			"flare": _flare(p,branch,level==3)
		_tools[key] = _finish(p,level,true)
	var parts := MeshInstance3D.new()
	parts.name = "Fittings"
	parts.mesh = _tools[key]
	parts.material_override = _surface
	head.add_child(parts)

static func _height(level:int) -> float:
	return 1.0 + .17*(level-1)

static func _size(level:int) -> float:
	return 1.0 + .085*(level-1)

static func _finish(p:Props,level:int,head:bool) -> ArrayMesh:
	var k := _size(level)
	# Plinths fit within the 2.05 m minimum spacing even at full height.
	var scale := Vector3.ONE*k
	if not head:
		var radius := 0.0
		for v in p.verts:
			radius = maxf(radius,Vector2(v.x,v.z).length())
		var ground := .87*k/radius
		scale = Vector3(ground,_height(level),ground)
	for i in p.colors.size():
		p.colors[i] = p.colors[i].srgb_to_linear()
		p.verts[i] *= scale
		p.normals[i] = (p.normals[i]/scale).normalized()
	var instance := p.mesh()
	var mesh := instance.mesh as ArrayMesh
	instance.free()
	return mesh

# Remap the cool paint on the old heads, leaving steel, rubber and small
# markings intact. Match ranges in linear vertex space to tolerate import
# quantization. Never write to a shared GLB mesh.
static func _enamel(mesh:Mesh,type:String,level:int) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var palette := {
		"repeater":[OXIDE,RED,RED], "arc":[PETROL,MINT,MINT],
		"mortar":[IRON,BONE,BONE], "winch":[IRON,GOLD,GOLD],
		"flare":[PLUM,IRIS,IRIS]
	}[type] as Array
	var paints := {}
	for i in colors.size():
		vertices[i] *= _size(level)
		var c := colors[i]
		if not paints.has(c):
			var mapped := c
			if c.b>c.r*2.0 and c.g>c.r*2.0:
				if c.g < .65:
					mapped = palette[0 if c.g<.15 else (1 if c.g<.34 else 2)].srgb_to_linear()
			elif c.r>.95 and c.g<.55:
				if type=="flare" and c.g>.28: mapped = IRIS.srgb_to_linear()
				if type=="winch": mapped = GOLD.srgb_to_linear()
				if type=="mortar": mapped = BONE.srgb_to_linear()
			paints[c] = mapped
		colors[i] = paints[c]
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	result.surface_set_material(0,mesh.surface_get_material(0))
	return result

# Tapered round or square sections in arbitrary orientations.
static func _loop(center: Vector3, axis: Vector3, radius: float, count: int) -> PackedVector3Array:
	var u := Vector3.BACK if absf(axis.z) < .9 else Vector3.UP
	var a := axis.cross(u).normalized() * radius
	var b := a.cross(axis)
	var points := PackedVector3Array()
	for i in count:
		var angle := (i + .5) * TAU / count
		points.append(center + a * cos(angle) + b * sin(angle))
	return points

static func _shaft(p: Props, a: Vector3, b: Vector3, r: float, paint: Color, tip := -1.0, sides := 8) -> void:
	var axis := a.direction_to(b)
	var bottom := _loop(a, axis, r, sides)
	var top := _loop(b, axis, r if tip < 0.0 else tip, sides)
	p.band(bottom, top, paint)
	p.cap(top, paint)
	bottom.reverse()
	p.cap(bottom, paint)

static func _brace(p: Props, a: Vector3, b: Vector3, width: float, paint: Color) -> void:
	_shaft(p, a, b, width * .7071, paint, -1, 4)

static func _rim(p: Props, center: Vector3, axis: Vector3, radius: float, thickness: float, paint: Color) -> void:
	var points := _loop(center, axis, radius, 12)
	for i in points.size():
		_brace(p, points[i-1], points[i], thickness, paint)

static func _drum(p:Props,at:Vector3,height:float,radius:float,c:Color,tip:=-1.0,sides:=8):
	_shaft(p,at,at+Vector3.UP*height,radius,c,tip,sides)

# Low crawler tracks, pressed steel fenders and a paired white racing stripe.
static func _tracks(p:Props,level:int):
	for s in [-1,1]:
		var z:float = .486*s
		p.box(Vector3(0,.143,z),Vector3(1.38,.37,.352),IRON)
		p.box(Vector3(0,.328,z),Vector3(1.29,.158,.387),OXIDE)
		p.box(Vector3(0,.434,z),Vector3(1.38,.096,.401),RED)
		for j in 5:
			var x := -.542+.274*j
			_shaft(p,Vector3(x,.164,z),Vector3(x,.164,z+.199*s),.117,STEEL if j%2==0 else OXIDE)
			p.box(Vector3(x,.487,z),Vector3(.105,.042,.345),BONE if j<2 else OXIDE)
		if level>1:
			p.box(Vector3(.48,.52,z),Vector3(.422,.15,.32),RED)
			for j in 3:
				p.box(Vector3(.36+.12*j,.60,z),Vector3(.056,.038,.27),IRON)
	p.box(Vector3(0,.302,0),Vector3(1.02,.34,.97),IRON)
	_drum(p,Vector3.UP*.46,.147,.543,RED)
	_drum(p,Vector3.UP*.6,.12,.472,IRON)
	if level==3:
		for x in [-.58,.58]:
			p.box(Vector3(x,.401,0),Vector3(.162,.313,.70),OXIDE)
			p.box(Vector3(x,.558,0),Vector3(.171,.021,.636),RED)

# Triangular feet converge on a tall stack of alternating porcelain skirts.
static func _insulator(p:Props,level:int):
	for i in 3:
		var d := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3+.42)
		var pad := d*.641
		_drum(p,pad-Vector3.UP*.057,.249,.224,IRON,.208,6)
		_drum(p,pad+Vector3.UP*.19,.087,.203,MINT,.161,6)
		_brace(p,pad+Vector3.UP*.214,Vector3.UP*.824,.21,PETROL)
		_brace(p,pad+Vector3.UP*.263,d*.22+Vector3.UP*.845,.078,COPPER)
		if level>=2:
			var pin := pad+Vector3.UP*.211
			_drum(p,pin,.438,.094,COPPER)
			for j in level:
				_drum(p,pin+Vector3.UP*(.102+j*.119),.086,.157,ICE,.12)
	_drum(p,Vector3.UP*-.061,1.172,.232,PETROL)
	for j in 4:
		_drum(p,Vector3.UP*(j*.204+.27),.127,.358,MINT if j%2 else ICE,.246)
		_drum(p,Vector3.UP*(j*.204+.387),.053,.248,COPPER)
	_drum(p,Vector3.UP*1.015,.123,.407,PETROL)
	if level==3:
		_rim(p,Vector3.UP*.69,Vector3.UP,.63,.116,COPPER)

# Four splayed recoil outriggers with a low counterweight.
static func _outriggers(p:Props,level:int):
	_drum(p,Vector3.UP*-.06,.573,.523,IRON,.43,6)
	for i in 4:
		var yaw := TAU*(i+.5)/4
		var d := Vector3.RIGHT.rotated(Vector3.UP,yaw)
		var toe := d*.669
		p.box(toe+Vector3.UP*.11,Vector3(.368,.326,.419),IRON,yaw)
		p.box(toe+Vector3.UP*.26,Vector3(.358,.127,.386),BONE,yaw)
		_brace(p,toe+Vector3.UP*.315,d*.284+Vector3.UP*.623,.251,BONE)
		_drum(p,toe+Vector3.UP*.326,.038,.082,STEEL,-1,6)
		if level>=2:
			_brace(p,toe+Vector3.UP*.32,d*.423+Vector3.UP*.69,.123,OXIDE)
		if level==3:
			var skirt := Vector3.RIGHT.rotated(Vector3.UP,i*PI*.5)
			p.box(skirt*.51+Vector3.UP*.419,Vector3(.368,.541,.45),BONE,i*PI*.5)
			p.box(skirt*.521+Vector3.UP*.695,Vector3(.151,.052,.44),RED,i*PI*.5)
	_drum(p,Vector3.UP*.462,.164,.581,BONE,-1,10)
	_drum(p,Vector3.UP*.619,.169,.479,IRON)

# A striped yellow hoist on two parallel rails. Wide when viewed along the road.
static func _gantry(p:Props,level:int):
	for s in [-1,1]:
		var x:float = .399*s
		p.box(Vector3(x,.076,0),Vector3(.338,.246,1.44),IRON)
		p.box(Vector3(x,.22,0),Vector3(.299,.14,1.401),GOLD)
		for z in [-.59,.59]:
			var anchor := Vector3(x,.28,z)
			_brace(p,anchor,Vector3(x*.59,.737,z*.44),.16,GOLD)
			_drum(p,anchor,.08,.101,IRON)
			if level>1:
				_brace(p,Vector3(x,.23,-z*.77),Vector3(x,.702,z*.64),.094,BRASS)
		if level==3:
			p.box(Vector3(x,.547,0),Vector3(.274,.173,1.32),IRON)
			p.box(Vector3(x,.62,0),Vector3(.285,.174,1.171),GOLD)
	for s in [-1,1]:
		p.box(Vector3(0,.647,.44*s),Vector3(1.062,.237,.241),GOLD)
		for j in 4:
			p.box(Vector3(-.382+j*.254,.656,.562*s),Vector3(.109,.227,.031),IRON)
	p.box(Vector3(0,.737,0),Vector3(.937,.199,.725),IRON)

# Six low amethyst wedges and a fluted brass mast echo the facets of the lens.
static func _sun_stand(p:Props,level:int):
	for i in 6:
		var d := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6)
		var pad := d*.633-Vector3.UP*.009
		_shaft(p,pad,Vector3.UP*.336,.214,PLUM,.345,5)
		_shaft(p,pad+Vector3.UP*.062,Vector3.UP*.463,.157,IRIS,.114,5)
		if level>1:
			_shaft(p,d*.687+Vector3.UP*.068,d*.497+Vector3.UP*.589,.104,BRASS,.057,5)
	_drum(p,Vector3.UP*-.06,.376,.538,PLUM)
	_drum(p,Vector3.UP*.298,.70,.281,PLUM,.117,6)
	_drum(p,Vector3.UP*.35,.082,.372,BRASS)
	for i in 3:
		_drum(p,Vector3.UP*(.44+i*.155),.115,.237,IRIS,.272,6)
	_drum(p,Vector3.UP*.86,.194,.215,BRASS,.492,6)
	if level==3:
		_rim(p,Vector3.UP*.676,Vector3.UP,.525,.116,IRIS)
		_rim(p,Vector3.UP*.762,Vector3.UP,.524,.043,BONE)

static func _repeater(p:Props,branch:int,capped:bool):
	if branch==0:
		# Redline's side coolers. Double clutch adds twin, geared flywheels.
		for side in [-1.0,1.0]:
			var z:float = .701*side
			p.box(Vector3(-.08,.42,z),Vector3(.88,.5,.34),OXIDE)
			p.box(Vector3(-.08,.64,z),Vector3(.92,.129,.36),RED)
			for i in 4:
				p.box(Vector3(-.36+i*.185,.705,z),Vector3(.083,.09,.30),IRON)
			p.box(Vector3(.01,.756,.16*side),Vector3(.82,.067,.136),BONE)
			var stack := Vector3(-.479,.472,z)
			var lip := stack+Vector3(-.136,.619,0)
			_shaft(p,stack,lip,.129,IRON,.149)
			_shaft(p,lip,lip+Vector3.UP*.089,.15,BONE)
			_shaft(p,lip+Vector3.UP*.082,lip+Vector3.UP*.101,.082,IRON)
			if capped:
				var disk := Vector3(-.353,.771,.325*side)
				_drum(p,disk,.29,.324,RED,-1,10)
				_drum(p,disk+Vector3.UP*.287,.056,.254,IRON)
				_drum(p,disk+Vector3.UP*.336,.086,.114,BRASS,-1,6)
				for j in 8:
					p.box(disk+Vector3.RIGHT.rotated(Vector3.UP,j*PI*.25)*.297+Vector3.UP*.202,
						Vector3(.105,.207,.114),BONE if j==2 else OXIDE,j*PI*.25)
	else:
		# Sky dish. Downwash adds a pair of red, white-tipped winglets.
		var hub := Vector3(-.28,.927,0)
		var aim := Vector3(.51,.86,0).normalized()
		_brace(p,Vector3(-.34,.61,0),hub,.18,RED)
		_shaft(p,hub,hub+aim*.15,.21,RED,.51,12)
		_shaft(p,hub+aim*.15,hub+aim*.177,.50,WHITE,.46,12)
		_shaft(p,hub+aim*.176,hub+aim*.19,.37,OXIDE,.37,12)
		_shaft(p,hub+aim*.18,hub+aim*.42,.055,WHITE)
		_shaft(p,hub+aim*.395,hub+aim*.51,.127,RED)
		if capped:
			for side in [-1,1]:
				var tip := Vector3(-.346,.953,.968*side)
				_brace(p,Vector3(.18,.49,.48*side),tip,.308,RED)
				_brace(p,tip-Vector3.UP*.083,tip+Vector3.UP*.28,.209,WHITE)
				_brace(p,tip+Vector3.UP*.249,tip+Vector3.UP*.349,.219,RED)

static func _arc(p:Props,branch:int,capped:bool):
	if branch==0:
		for side in [-1.0,1.0]:
			var offset := Vector3(.611*side,0,.134*side)
			_brace(p,Vector3(0,.16,0),offset+Vector3.UP*.51,.18,COPPER)
			var base := offset+Vector3.UP*.42
			_drum(p,base,.46,.117,IRON)
			for i in 2:
				_drum(p,base+Vector3.UP*i*.174,.102,.205,COPPER)
			_drum(p,base+Vector3.UP*.39,.21,.231,PETROL,.26)
			_drum(p,base+Vector3.UP*.59,.129,.26,MINT,.105)
		if capped:
			# A copper bridge linking the posts, with a central third terminal.
			for s in [-1,1]:
				_brace(p,Vector3(.611*s,.902,.134*s),Vector3(.619*s,1.557,.126*s),.174,COPPER)
				_drum(p,Vector3(.619*s,1.46,.126*s),.163,.197,ICE)
			_brace(p,Vector3(.648,1.509,.144),Vector3(-.648,1.509,-.144),.211,BRASS)
			_drum(p,Vector3.UP*1.406,.251,.286,PETROL)
			_drum(p,Vector3.UP*1.623,.212,.285,ICE,.107)
	else:
		# Cold start. Black ice surrounds the crystal crown with cooling fins.
		for i in 6:
			var angle := TAU*i/6
			var h := .84 if i%2 else 1.13
			var d := Vector3(cos(angle),0,sin(angle))
			var base := d*.38+Vector3.UP*.16
			var edge := d*.683+Vector3.UP*(h-.28)
			_shaft(p,base,edge,.116,MINT,.18,5)
			_shaft(p,edge,d*.80+Vector3.UP*h,.18,ICE,.012,5)
			if capped:
				_shaft(p,d*.479+Vector3.UP*.22,d*.826+Vector3.UP*.521,.178,IRON,.23,5)
				_shaft(p,d*.826+Vector3.UP*.521,d*.85+Vector3.UP*.735,.23,PETROL,.135,5)
				_shaft(p,d*.85+Vector3.UP*.735,d*.89+Vector3.UP*.919,.135,ICE,.023,5)
		if capped:
			_rim(p,Vector3.UP*.561,Vector3.UP,.941,.101,MINT)

static func _mortar(p:Props,branch:int,capped:bool):
	var aim := Vector3(.505,.863,0).normalized()
	var lip := Vector3(-.15,.31,0)+aim*.96
	if branch==0:
		_rim(p,lip-aim*.214,aim,.612,.193,IRON)
		_rim(p,lip-aim*.10,aim,.736,.146,BONE)
		for i in 4:
			var dir := Vector3.BACK.rotated(aim,i*PI*.5)
			_brace(p,lip+dir*.51,lip+dir*.82,.125,IRON)
		if capped:
			# Rumble strip's toothed outer ring.
			_rim(p,lip+aim*.062,aim,.887,.153,IRON)
			for j in 12:
				var d := Vector3.BACK.rotated(aim,TAU*j/12)
				_brace(p,lip+d*.649-aim*.171,lip+d*.914+aim*.126,.203,BONE if j%2 else RED)
	else:
		var center := Vector3(-.479,1.28,0)
		_brace(p,Vector3(-.49,.265,0),center,.175,IRON)
		_rim(p,center,aim,.362,.112,BONE)
		for i in 4:
			var dir := Vector3.BACK.rotated(aim,i*PI*.5)
			_brace(p,center+dir*.09,center+dir*.45,.084,RED)
		for side in [-1.0,1.0]:
			_brace(p,Vector3(-.38,.35,.56*side),lip+Vector3(0,-.17,.58*side),.14,BONE)
			if capped:
				# Matched tapered, fluted teeth either side of the core.
				var pin := lip+Vector3(0,0,.647*side)
				_shaft(p,pin-aim*.536,pin,.192,IRON,.237,7)
				for i in 4:
					_shaft(p,pin+aim*i*.103,pin+aim*(i+1)*.103,.235-.044*i,
						BONE if i%2 else RED,.152-.042*i,7)
		if capped:
			_rim(p,lip-aim*.23,aim,.628,.141,RED)

static func _winch(p:Props,branch:int,capped:bool):
	if branch==0:
		# Parts bin. Sorting tray separates valuable scrap into two side chutes.
		p.box(Vector3(-.701,.382,0),Vector3(.574,.467,1.15),BRASS)
		p.box(Vector3(-.701,.61,0),Vector3(.61,.088,1.19),GOLD)
		p.box(Vector3(-.701,.653,0),Vector3(.47,.047,1.01),IRON)
		for i in 3:
			p.box(Vector3(-.704,.736,-.34+.327*i),Vector3(.313,.211,.202),
				STEEL if i!=1 else WHITE,.65*i-.4)
			p.box(Vector3(-.992,.429,-.387+i*.38),Vector3(.046,.31,.155),IRON)
		if capped:
			for s in [-1,1]:
				var tray := Vector3(-.092,.51,.688*s)
				p.box(tray,Vector3(.924,.439,.491),GOLD)
				p.box(tray+Vector3.UP*.219,Vector3(.811,.035,.383),IRON)
				for i in 4:
					p.box(tray+Vector3(-.294+i*.201,.273,0),Vector3(.109,.099,.339),BRASS if i%2 else BONE)
	else:
		# Vice grip's two pincers flank the hook. Cable shear adds crossed blades.
		for side in [-1.0,1.0]:
			var knuckle := Vector3(.647,1.045,.659*side)
			_brace(p,Vector3(.949,1.27,0),knuckle,.23,GOLD)
			_brace(p,Vector3(-.018,.594,.31*side),knuckle,.202,GOLD)
			_brace(p,knuckle,Vector3(1.016,.432,.417*side),.254,WHITE)
			_shaft(p,knuckle-Vector3.RIGHT*.11,knuckle+Vector3.RIGHT*.16,.221,IRON)
			_drum(p,knuckle+Vector3.UP*.141,.119,.141,RED)
			_brace(p,Vector3(1.016,.43,.417*side),Vector3(1.077,.31,.144*side),.158,GOLD)
			if capped:
				var a := Vector3(-.471,.723,side*.689)
				_brace(p,Vector3(-.31,.481,side*.28),a,.267,GOLD)
				var tip := Vector3(.753,1.94,-side*.713)
				_brace(p,a,a.lerp(tip,.53),.227,RED)
				_shaft(p,a.lerp(tip,.49),tip,.233,WHITE,.047,5)
		if capped:
			_drum(p,Vector3(.16,1.276,0),.235,.253,IRON)
			_drum(p,Vector3(.16,1.492,0),.084,.141,RED)

static func _flare(p:Props,branch:int,capped:bool):
	var axis := Vector3(.548,.836,0).normalized()
	var center := Vector3(-.056,.55,0)+axis*.289
	if branch==0:
		for i in 8:
			var dir := Vector3.BACK.rotated(axis,TAU*i/8)
			var root := center+dir*.539-axis*.12
			var outer := center+dir*.78+axis*.069
			_shaft(p,root,outer,.13,PLUM,.164,5)
			_shaft(p,outer,outer+dir*.103+axis*.11,.164,IRIS,.082,5)
		if capped:
			for s in [-1,1]:
				var seat:Vector3 = center+Vector3.BACK*s*.679+axis*.177
				_shaft(p,seat,seat+axis*.219,.133,PLUM,.341,10)
				_shaft(p,seat+axis*.21,seat+axis*.311,.311,IRIS,.241,10)
				_shaft(p,seat+axis*.31,seat+axis*.412,.18,SUN,.096)
	else:
		# Folding photovoltaic wings. Flashbulb adds a large faceted lamp.
		for side in [-1.0,1.0]:
			var z:float = .725*side
			p.box(Vector3(-.214,.558,z),Vector3(.818,.132,.481),IRIS)
			p.box(Vector3(-.214,.635,z),Vector3(.746,.056,.42),PLUM)
			for i in 3:
				p.box(Vector3(-.434+i*.222,.68,z),Vector3(.062,.05,.388),IRIS)
			p.box(Vector3(-.214,.693,z),Vector3(.754,.034,.056),WHITE)
		if capped:
			var lamp := center+axis*.425
			_shaft(p,center,lamp,.23,BRASS,.307)
			_shaft(p,lamp,lamp+axis*.272,.312,WHITE,.468,10)
			_shaft(p,lamp+axis*.267,lamp+axis*.47,.468,SUN,.203,10)
			_rim(p,lamp+axis*.116,axis,.525,.094,IRIS)

# Four bolted doors ride on the rear rack of the Toll collector.
func plate() -> MeshInstance3D:
	var key := "armor"
	if not _tools.has(key):
		var p := Props.new()
		p.box(Vector3.ZERO,Vector3(.441,.118,.573),IRON)
		p.box(Vector3.UP*.074,Vector3(.397,.118,.526),BRASS)
		p.box(Vector3.UP*.139,Vector3(.393,.026,.156),GOLD)
		for z in [-.166,.166]:
			_drum(p,Vector3(.088,.138,z),.028,.048,IRON,-1,6)
		_tools[key] = _finish(p,1,true)
	var part := MeshInstance3D.new()
	part.mesh = _tools[key]
	part.material_override = _surface
	return part
