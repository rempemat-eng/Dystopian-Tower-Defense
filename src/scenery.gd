extends Node3D
## Hand-built roadside miniatures, in metres. Batch the painted faces of each
## prop into one mesh and share it across all instances of that prop.

const INK := Color("241d2b")
const IRON := Color("41353d")
const STEEL := Color("716568")
const SILVER := Color("c4b397")
const CREAM := Color("ffe2ad")
const RED := Color("df3824")
const WINE := Color("822424")
const WOOD := Color("773c28")
const RUST := Color("a54b28")
const COPPER := Color("df7838")
const GOLD := Color("ffb32a")
const BLUE := Color("173444")
const TEAL := Color("25868b")
const MINT := Color("57c3b6")
const ICE := Color("b5fbde")
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK

static var _library := {}
static var _paint: StandardMaterial3D
var _batch: SurfaceTool

func make(kind: String) -> void:
	if not _library.has(kind):
		_batch = SurfaceTool.new()
		_batch.begin(Mesh.PRIMITIVE_TRIANGLES)
		match kind:
			"wreck": _wreck()
			"boiler": _boiler()
			"pole": _pole()
			"valve": _valve()
			"buoy": _buoy()
			_:
				push_error("Unknown scenery prop: " + kind)
				return
		if not _paint:
			_paint = StandardMaterial3D.new()
			_paint.vertex_color_use_as_albedo = true
			_paint.vertex_color_is_srgb = false
			_paint.roughness = 0.86
		_batch.index()
		_batch.set_material(_paint)
		_library[kind] = _batch.commit()
		_batch = null
	var part := MeshInstance3D.new()
	part.mesh = _library[kind]
	part.name = kind
	add_child(part)

# Flat normals and clockwise triangles. Colour is constant per painted part.
func _face(a: Vector3, b: Vector3, c: Vector3, d = null) -> void:
	_batch.set_normal((b-a).cross(c-a).normalized())
	_batch.add_vertex(a)
	_batch.add_vertex(c)
	_batch.add_vertex(b)
	if d != null:
		_batch.add_vertex(a)
		_batch.add_vertex(d)
		_batch.add_vertex(c)

func _loft(color: Color, bottom: PackedVector3Array, top: PackedVector3Array) -> void:
	_batch.set_color(color.srgb_to_linear())
	for i in bottom.size():
		var j := (i + 1) % bottom.size()
		_face(bottom[i], top[i], top[j], bottom[j])
	for i in range(1, bottom.size()-1):
		_face(bottom[0], bottom[i], bottom[i+1])
		_face(top[0], top[i+1], top[i])

func _rim(center: Vector3, w: float, d: float, cut: float, basis: Basis) -> PackedVector3Array:
	var x := w * 0.5
	var z := d * 0.5
	var edge := PackedVector3Array()
	for p in [Vector3(-x+cut,0,-z), Vector3(x-cut,0,-z),
			Vector3(x,0,-z+cut), Vector3(x,0,z-cut),
			Vector3(x-cut,0,z), Vector3(-x+cut,0,z),
			Vector3(-x,0,z-cut), Vector3(-x,0,-z+cut)]:
		edge.push_back(center + basis * p)
	return edge

func _box(c: Color, pos: Vector3, size: Vector3, turn := Vector3.ZERO, bevel := 0.04) -> void:
	var basis := Basis.from_euler(turn)
	var rise := basis.y * size.y * 0.5
	var cut := minf(bevel, 0.22 * minf(size.x,size.z))
	_loft(c, _rim(pos-rise,size.x,size.z,cut,basis), _rim(pos+rise,size.x,size.z,cut,basis))

func _pipe(color: Color, a: Vector3, b: Vector3, radius: float, sides := 8, end_radius := -1.0) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(X if absf(axis.z)>0.99 else Z).normalized()
	var v := u.cross(axis)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i in sides:
		var angle := (i+0.5) * TAU / sides
		var ray := u * cos(angle) + v * sin(angle)
		bottom.push_back(a + ray * radius)
		top.push_back(b + ray * (end_radius if end_radius > 0 else radius))
	_loft(color, bottom, top)

func _drum(c: Color, p: Vector3, radius: float, h: float, sides := 10, taper := -1.0) -> void:
	_pipe(c, p - UP*h*0.5, p + UP*h*0.5, radius, sides, taper)

func _barrel(base: Vector3, tilt: float) -> void:
	var y := UP.rotated(Z, tilt)
	_pipe(RED, base, base+y*0.65, 0.225, 10)
	for t in [0.04,0.22,0.45,0.64]:
		_pipe(IRON, base+y*(t-0.024), base+y*(t+0.024), 0.238, 10)
	_pipe(COPPER, base+y*0.66, base+y*0.67, 0.19, 10)
	_pipe(INK, base+y*0.66+Z*0.09, base+y*0.69+Z*0.09, 0.049, 6)

func _wreck() -> void:
	# Missing wheel and the slumped end of a faded two-door sedan.
	_box(INK, Vector3(-0.31,0.25,-0.07), Vector3(2.18,0.33,1.04), -Z*0.065, 0.14)
	_box(TEAL, Vector3(-0.32,0.48,-0.07), Vector3(2.21,0.35,1.04), -Z*0.065, 0.12)
	_box(MINT, Vector3(-1.06,0.715,-0.07), Vector3(0.65,0.055,0.97), -Z*0.065, 0.09)
	_loft(BLUE, _rim(Vector3(-0.16,0.59,-0.075),1.48,0.99,0.09,Basis.IDENTITY),
		_rim(Vector3(-0.08,1.02,-0.075),0.88,0.82,0.065,Basis.IDENTITY))
	_box(MINT, Vector3(-0.08,1.035,-0.075), Vector3(0.98,0.09,0.89), -Z*0.035, 0.11)
	_box(RUST, Vector3(0.18,1.082,-0.21), Vector3(0.28,0.035,0.41), UP * 0.17)
	_box(COPPER, Vector3(0.25,1.083,0.04), Vector3(0.11,0.03,0.18), UP * -0.42)
	for s in [-1,1]:
		var edge := Vector3(0,0,-0.07+s*0.46)
		_pipe(TEAL, edge+Vector3(-0.86,0.63,0), edge+Vector3(-0.49,1.04,-s*0.05), 0.055)
		_pipe(TEAL, edge+Vector3(0.53,0.6,0), edge+Vector3(0.32,1.04,-s*0.06), 0.074)
		_pipe(IRON, edge+Vector3(0.07,0.6,0), edge+Vector3(0.03,1.03,-s*0.05), 0.043)
		_box(CREAM, Vector3(-1.416,0.56,-0.07+s*0.32), Vector3(0.06,0.135,0.18))
		_box(IRON, Vector3(-1.12,0.75,-0.07+s*0.16), Vector3(0.2,0.03,0.11))
	_box(STEEL, Vector3(-1.43,0.35,-0.07), Vector3(0.13,0.12,1.04), X*0.09)
	_box(SILVER, Vector3(-0.08,0.53,0.465), Vector3(0.16,0.045,0.04))
	_box(RUST, Vector3(0.17,0.43,0.455), Vector3(0.27,0.19,0.05), Z*0.2)
	for x in [-0.94,0.4]:
		var center := Vector3(x,0.26 if x<0 else 0.18,0.43)
		_pipe(INK, center-Z*0.11, center+Z*0.09, 0.265, 12)
		if x<0:
			_pipe(IRON, center, center+Z*0.17, 0.25, 10)
			_pipe(STEEL, center, center+Z*0.18, 0.15, 10)
		_pipe(RUST, center, center+Z*0.19, 0.095, 6)
	_barrel(Vector3(1.08,0,-0.36), -0.17)
	_barrel(Vector3(1.13,0,0.19), 0.09)
	_drum(INK, Vector3(0.86,0.11,0.55), 0.26, 0.22)
	_drum(IRON, Vector3(0.86,0.225,0.55), 0.17, 0.026)
	_drum(INK, Vector3(0.86,0.246,0.55), 0.11, 0.023)
	_box(WOOD, Vector3(-0.29,0.06,0.61), Vector3(0.52,0.08,0.11), UP * -0.15)
	_box(STEEL, Vector3(-0.37,0.105,0.67), Vector3(0.25,0.1,0.09), UP * 0.3)

func _boiler() -> void:
	_box(IRON, Vector3(0,0.09,0), Vector3(2.86,0.18,1.86), Vector3.ZERO, 0.24)
	_box(WOOD, Vector3(0,0.47,-0.46), Vector3(2.58,0.74,0.87), Vector3.ZERO, 0.17)
	_box(STEEL, Vector3(0,0.86,-0.46), Vector3(2.69,0.11,0.94), Vector3.ZERO, 0.135)
	for i in 2:
		var base := Vector3(-0.99+i*1.98,0,-0.51)
		var h := 2.67-i*0.57
		_drum(IRON, base+UP*1.02, 0.32, 0.36, 10, 0.25)
		_pipe(WINE, base+UP*1.15,base+UP*h,0.227,10,0.17)
		for j in 2:
			_drum(CREAM,base+UP*(h-0.25-j*0.37),0.205+j*0.015,0.16)
		_drum(IRON,base+UP*h,0.212,0.06)
		_drum(INK,base+UP*(h+0.031),0.165,0.008)
		_drum(COPPER,base+UP*1.2,0.255,0.08)
	# Insulated vat, bolted lip and concentric orange-hot slag.
	var vat := Vector3(-0.18,0,0.28)
	_drum(INK, vat+UP*0.27,0.62,0.21,12)
	_drum(RUST, vat+UP*0.7,0.54,0.82,12,0.675)
	_drum(IRON, vat+UP*0.5,0.615,0.115,12)
	_drum(INK, vat+UP*1.09,0.724,0.145,12)
	_drum(COPPER, vat+UP*1.173,0.687,0.032,12)
	_drum(RED, vat+UP*1.196,0.594,0.023,12)
	_drum(Color("ff6914"),vat+UP*1.213,0.505,0.019,12)
	_drum(GOLD,vat+UP*1.226-X*0.054,0.389,0.015,10)
	_drum(CREAM,vat+UP*1.237-X*0.13,0.222,0.014,9)
	for i in 8:
		var angle := i * TAU/8
		var dir := Vector3(cos(angle),0,sin(angle))
		_drum(STEEL,vat+UP*1.2+dir*0.636,0.044,0.047,6)
		if i % 2 == 0:
			_pipe(IRON,vat+UP*0.41+dir*0.57,vat+UP*1.065+dir*0.65,0.06,6)
	# Exposed feed pipes and vented fan case.
	for x in [-1.18,-0.96]:
		_pipe(COPPER,Vector3(x,0.22,0.52),Vector3(x,0.98,0.52),0.085)
		_pipe(COPPER,Vector3(x,0.98,0.58),Vector3(x,0.98,-0.48),0.085)
		_drum(IRON,Vector3(x,0.5,0.52),0.115,0.1)
		_pipe(IRON,Vector3(x,0.98,0.21),Vector3(x,0.98,0.32),0.11)
	_box(INK,Vector3(0.93,0.48,0.39),Vector3(0.78,0.66,0.76))
	_box(RUST,Vector3(0.93,0.83,0.39),Vector3(0.77,0.07,0.76))
	for j in 4:
		_box(IRON,Vector3(0.93,0.88,0.18+j*0.136),Vector3(0.55,0.054,0.071))
		_box(COPPER,Vector3(0.93,0.33+j*0.11,0.779),Vector3(0.52,0.05,0.04))

func _pole() -> void:
	_drum(WOOD, UP*1.49, 0.127, 2.98, 8, 0.078)
	_drum(IRON, UP*0.22, 0.2, 0.44, 8, 0.145)
	for y in [0.48,1.46,1.91,2.87]:
		_drum(STEEL, UP*y, 0.132,0.08)
	for y in [2.24,2.72]:
		_box(WOOD,Vector3(0,y,0.02),Vector3(1.4,0.117,0.147))
		_box(COPPER,Vector3(0,y+0.058,0.02),Vector3(1.39,0.026,0.136))
		for s in [-1,1]:
			_pipe(IRON,Vector3(0,y-0.34,0),Vector3(0.48*s,y,0),0.039,6)
			var b := Vector3(0.564*s,y,0.024)
			_drum(TEAL,b+UP*0.136,0.066,0.15,8)
			_drum(ICE,b+UP*0.194,0.094,0.054,8)
			_drum(INK,b+UP*0.247,0.058,0.068,6)
			_drum(MINT,b+UP*0.106,0.087,0.037,8)
	_box(IRON,Vector3(0,1.45,0.04),Vector3(0.985,0.106,0.25))
	for s in [-1,1]:
		var p := Vector3(s*0.306,1.72,0.085)
		_drum(STEEL,p,0.18,0.49)
		_drum(IRON,p-UP*0.18,0.193,0.062)
		_drum(SILVER,p+UP*0.222,0.197,0.062)
		_drum(INK,p+UP*0.293,0.055,0.101)
		_pipe(INK, p+UP*0.324, Vector3(s*0.555,2.238,0.05),0.022)
		_box(GOLD,p+Z*0.17,Vector3(0.131,0.157,0.024))

func _valve() -> void:
	_box(IRON, Vector3(0,0.092,0),Vector3(2.37,0.184,1.63), Vector3.ZERO,0.214)
	var tube := Vector3(0,0.53,0.34)
	_pipe(RUST,tube-X*1.25,tube+X*1.25,0.26,12)
	for x in [-1.15,-0.91,0.045,0.92,1.16]:
		_pipe(IRON,tube+X*(x-0.06),tube+X*(x+0.06),0.305,12)
		_pipe(COPPER,tube+X*(x-0.025),tube+X*(x+0.025),0.319,12)
	var valve := Vector3(-0.43,0,0.28)
	_drum(IRON,valve+UP*0.55,0.36,0.49)
	_drum(STEEL,valve+UP*0.82,0.289,0.119)
	_drum(COPPER,valve+UP*1.02,0.144,0.332)
	_drum(WINE,valve+UP*1.14,0.232,0.139)
	var axis := UP.rotated(X,0.28)
	var wheel := valve+UP*1.29
	_pipe(RED,wheel-axis*0.17,wheel+axis*0.084,0.151)
	_pipe(SILVER,wheel+axis*0.08,wheel+axis*0.134,0.077,6)
	for i in 16:
		var a := X.rotated(axis,i*TAU/16)
		var b := X.rotated(axis,(i+1)*TAU/16)
		_pipe(RED,wheel+a*0.513-(b-a)*0.023,wheel+b*0.513+(b-a)*0.023,0.081)
		if i%4==0:
			_pipe(RED,wheel,wheel+a*0.5,0.053,6)
	_pipe(WINE,wheel+X*0.5,wheel+X*0.5+axis*0.238,0.087)
	# Pump motor behind the handwheel.
	var motor := Vector3(0.62,0,-0.319)
	_drum(BLUE,motor+UP*0.52,0.448,0.77,12)
	_drum(TEAL,motor+UP*0.881,0.405,0.64,12)
	_drum(MINT,motor+UP*1.24,0.432,0.1,12)
	_drum(BLUE,motor+UP*1.32,0.335,0.067,12)
	for i in 5:
		_box(STEEL,motor+Vector3(0,1.371,(i-2)*0.103),Vector3(0.51-abs(i-2)*0.074,0.046,0.044))
	for x in [0.406,0.817]:
		_drum(TEAL,Vector3(x,0.785,0.33),0.115,0.311)
		_pipe(TEAL,Vector3(x,0.93,0.39),Vector3(x,0.93,-0.142),0.115)
		_drum(SILVER,Vector3(x,0.773,0.33),0.134,0.063)
	_pipe(COPPER,Vector3(-1.06,0.464,-0.45),Vector3(0.31,0.464,-0.45),0.186)
	_pipe(COPPER,Vector3(-0.94,0.465,-0.592),Vector3(-0.94,0.465,0.29),0.194)

func _buoy() -> void:
	for s in [-1,1]:
		var b: Vector3 = X*s*0.401
		_pipe(RUST,b-Z*0.57,b+Z*0.57,0.215,10)
		for z in [-0.37,0.37]:
			_pipe(IRON,b+Z*(z-0.052),b+Z*(z+0.052),0.234,10)
	for i in 5:
		_box(COPPER if i%2 else WOOD,Vector3(0,0.22,(i-2)*0.195),Vector3(1.094+0.042*(i%3),0.107,0.179))
	_drum(IRON,UP*0.342,0.295,0.154,8)
	_drum(RED,UP*0.572,0.243,0.337,8,0.14)
	_drum(CREAM,UP*0.573,0.216,0.096,8,0.186)
	_drum(INK,UP*0.784,0.182,0.097,8)
	_drum(GOLD,UP*0.911,0.105,0.159,8)
	_drum(IRON,UP*1.016,0.14,0.079,8)
