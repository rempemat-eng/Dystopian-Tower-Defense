extends Node3D
## Hand-built roadside miniatures, in metres. Batch the painted faces of each
## prop into one mesh and share it across all instances of that prop.

const INK := Color("242126")
const IRON := Color("423738")
const STEEL := Color("685f5a")
const SILVER := Color("a69d8a")
const CREAM := Color("d2c29e")
const RED := Color("b4442d")
const WINE := Color("723029")
const WOOD := Color("6c402f")
const RUST := Color("8e482d")
const COPPER := Color("b76c3e")
const GOLD := Color("d9a244")
const BLUE := Color("203740")
const TEAL := Color("316d6e")
const MINT := Color("5e988c")
const ICE := Color("acbfa3")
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
			"yard": _yard()
			"derrick": _derrick()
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
	# Soot over the paint below each chimney cap.
		for j in 4:
			var normal := Z.rotated(UP,(j-2)*TAU/10.)
			var start := base+UP*(h-.027)+normal*.174
			var tip := start+normal*.03-UP*(.11+.13*absf(sin(i+j*7.12)))
			_batch.set_color(INK.srgb_to_linear())
			_face(start,tip,start+UP.cross(normal)*.072)
	# Insulated vat, bolted lip and concentric orange-hot slag.
	var vat := Vector3(-0.18,0,0.28)
	_drum(INK, vat+UP*0.27,0.62,0.21,12)
	_drum(RUST, vat+UP*0.7,0.54,0.82,12,0.675)
	_drum(IRON, vat+UP*0.5,0.615,0.115,12)
	_drum(INK, vat+UP*1.09,0.724,0.145,12)
	_drum(COPPER, vat+UP*1.173,0.687,0.032,12)
	_drum(RED, vat+UP*1.196,0.594,0.023,12)
	_drum(Color("df722a"),vat+UP*1.213,0.505,0.019,12)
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

func _yard() -> void:
	# The ticket window is boarded up. Different lengths of roofing sheet
	# overlap its patched siding and a broken gutter hangs off the left edge.
	var booth := Vector3(-0.92, 0, -0.24)
	_box(IRON, booth + UP*0.11, Vector3(1.87,0.22,1.32), Vector3.ZERO, 0.11)
	_box(WOOD, booth + UP*0.8, Vector3(1.68,1.29,1.17))
	_box(BLUE, booth + UP*1.08 + Z*0.59, Vector3(1.45,0.57,0.07))
	for i in 12:
		var edge := Vector3(-1.697+i*0.14,0.504,0.374)
		var tone := TEAL if i < 4 else (RUST if i < 7 else STEEL)
		_box(tone,edge,Vector3(0.15,0.56,0.059))
		_box(tone.lightened(0.12),edge+Z*0.05,Vector3(0.055,0.56,0.06))
	for x in [-1.716,-1.107,-0.159]:
		_box(IRON,Vector3(x,0.842,0.395),Vector3(0.099,1.279,0.18))
		_box(RUST,Vector3(x,0.94,0.481),Vector3(0.059,0.67,0.055))
	_box(COPPER, Vector3(-0.92,0.79,0.466),Vector3(1.81,0.073,0.217))
	_box(SILVER, Vector3(-0.697,1.079,0.46),Vector3(0.962,0.144,0.06), Z*0.283)
	_box(WOOD,Vector3(-0.764,0.993,0.508),Vector3(0.825,0.108,0.062), -Z*0.141)
	_box(IRON,booth+UP*1.41,Vector3(1.87,0.093,1.298),X*0.108)
	for i in 13:
		var length := 1.21 if i in [0,1,9] else 1.36
		var pos := Vector3(-1.789+i*0.146,1.508,-0.219)
		var tone := RUST if i < 3 else (STEEL if i < 10 else SILVER)
		_box(tone,pos,Vector3(0.155,0.059,length),X*0.108)
		_box(tone.lightened(0.144),pos+UP*0.052,Vector3(0.055,0.06,length),X*0.108)
	# Pinholes and rust follow the folds of galvanised sheet down the roof pitch.
		var drip := pos+UP*.036-X*.053
		var length_down := length*(.14+.24*absf(sin(i*4.51)))
		var fall := Z.rotated(X,.108)
		_batch.set_color((WOOD if i%3 else IRON).srgb_to_linear())
		_face(drip,drip+fall*length_down,drip+X*.039)
	_pipe(IRON,Vector3(-1.839,1.29,0.437),Vector3(-1.18,1.406,0.417),0.064)
	_box(COPPER,Vector3(-1.506,1.661,-0.601),Vector3(0.462,0.035,0.321),Vector3(0.11,0.18,0))
	_box(WOOD,Vector3(-1.543,1.68,-0.559),Vector3(0.133,0.029,0.157),Vector3(0.11,-0.097,0))
	_yard_sign()
	# Two steel rails and exposed sleepers leave a lane beside the booth.
	for i in 5:
		_box(WOOD,Vector3(0.988,0.067,-0.748+i*0.373),Vector3(1.572,0.123,0.176),UP*(0.045 if i==1 else 0))
	for x in [0.518,1.453]:
		_box(IRON,Vector3(x,0.156,0),Vector3(0.17,0.084,1.836))
		_box(SILVER,Vector3(x,0.204,0),Vector3(0.084,0.062,1.835))
	_box(IRON,Vector3(0.991,0.156,0.051),Vector3(0.835,0.115,1.049))
	_box(STEEL,Vector3(0.991,0.221,0.051),Vector3(0.737,0.036,0.953))
	for i in 4:
		_box(IRON,Vector3(0.991,0.247,-0.286+i*0.174),Vector3(0.598,0.038,0.065))
	for i in 3:
		_box(GOLD,Vector3(0.749+i*0.224,0.252,0.418),Vector3(0.097,0.038,0.199),-UP*0.49)
	# Split lifting gate left at an angle. Each faded band wraps the timber.
	var hinge := Vector3(0.286,0.826,0.203)
	_box(IRON,Vector3(0.258,0.16,0.25),Vector3(0.367,0.324,0.419))
	_box(WOOD,Vector3(0.258,0.69,0.117),Vector3(0.21,1.017,0.201))
	_box(SILVER,Vector3(0.258,1.2,0.117),Vector3(0.25,0.073,0.236))
	var arm := X.rotated(Z,0.822)
	_box(WOOD,hinge+arm*0.804,Vector3(2.12,0.188,0.142),Z*0.822)
	for i in 6:
		_box(CREAM if i%2 else RED,hinge+arm*(0.197+0.261*i),Vector3(0.25,0.195,0.154),Z*0.822)
	_pipe(IRON,hinge,hinge+Z*0.138,0.166)
	_pipe(GOLD,hinge+Z*0.136,hinge+Z*0.18,0.086,6)
	_box(COPPER,hinge+arm*1.901,Vector3(0.264,0.076,0.122),Z*1.01)
	_box(WOOD,Vector3(1.762,0.378,0.208),Vector3(0.165,0.756,0.212),Z*0.117)
	_box(RED,Vector3(1.722,0.635,0.208),Vector3(0.18,0.142,0.216),Z*0.117)
	# Rags on the remains of a hoist rope.
	var knot := Vector3(1.544,2.16,0.227)
	_pipe(INK,knot,Vector3(1.762,1.802,0.226),0.017,5)
	for i in 3:
		var p := knot + Vector3(0.031+i*0.083,-0.066-i*0.116,0.036)
		var length := 0.411 if i==0 else (0.233 if i==1 else 0.342)
		_box([RED,WINE,Color("bf4836")][i],p+Z*0.07-UP*(length*0.45),Vector3(0.092,length,0.038),Vector3(-0.31,0.1,0.11))
		_box(RED,p+Z*0.15-UP*(length*0.93),Vector3(0.071,0.129,0.035),Vector3(-0.74,0.13,-0.23))
	_barrel(Vector3(-1.529,0,0.671),0.108)
	_drum(INK,Vector3(-0.978,0.104,0.657),0.267,0.208,12)
	_drum(IRON,Vector3(-0.978,0.214,0.657),0.179,0.029,12)
	_drum(INK,Vector3(-0.978,0.233,0.657),0.11,0.021,10)
	_box(RUST,Vector3(-0.482,0.083,0.666),Vector3(0.442,0.094,0.123),UP*0.364)

func _yard_sign() -> void:
	# The enamel plate has slipped down its right mounting bracket. Paint the
	# two numerals in local coordinates so they follow that tilt exactly.
	var center := Vector3(-0.777,1.975,0.092)
	var tilt := Vector3(-0.721,0,-0.102)
	var frame := Basis.from_euler(tilt)
	for x in [-1.358,-0.229]:
		_box(IRON,Vector3(x,1.72,-0.153),Vector3(0.084,0.667,0.086))
	_box(RUST,center,Vector3(1.627,0.856,0.141),tilt,0.061)
	_box(TEAL,center+frame.z*0.058,Vector3(1.55,0.795,0.064),tilt)
	_box(Color("f3ebcc"),center+frame.z*0.094,Vector3(1.394,0.681,0.023),tilt)
	# Stop 01, with the same square foot as the menu sign.
	for bar in [[-0.42,0,0.118,0.527],[-0.125,0,0.118,0.527],
			[-0.267,0.21,0.279,0.11],[-0.267,-0.21,0.279,0.11],
			[0.198,0.21,0.196,0.11],[0.297,0,0.118,0.527],
			[0.297,-0.21,0.386,0.11]]:
		_box(BLUE,center+frame*Vector3(bar[0],bar[1],0.114),Vector3(bar[2],bar[3],0.024),tilt)
	for chip in [[-0.714,-0.231,0.162,0.094],[-0.587,-0.297,0.191,0.118],
			[0.644,0.288,0.219,0.116],[0.586,0.203,0.064,0.09]]:
		_box(RUST,center+frame*Vector3(chip[0],chip[1],0.109),Vector3(chip[2],chip[3],0.026),tilt)
	for x in [-0.631,0.631]:
		var bolt := center+frame*Vector3(x,0.042,0.1)
		_pipe(IRON,bolt,bolt+frame.z*0.041,0.045,6)

func _derrick() -> void:
	# Remains of a wellhead. The middle main has torn forwards out of its
	# saddle. Weathered return pipes still sit in the steel trestle.
	var high := Vector3(-0.738,1.57,-0.333)
	var low := Vector3(0.854,0.324,0.408)
	var cross_rail := Vector3(-0.48,0,0.877).normalized()
	var sap := Color("679048")
	var lichen := Color("a4ba61")
	var dark_green := Color("344f3e")
	for side in [-1.0,1.0]:
		var top: Vector3 = high+cross_rail*(side*0.43) - UP*0.167
		var foot := Vector3(top.x-0.073,0.087,top.z)
		var toe: Vector3 = low+cross_rail*(side*0.414)-UP*0.179
		_box(IRON,foot,Vector3(0.296,0.174,0.245),UP*-0.41)
		_pipe(STEEL,foot,top,0.078,6)
		_pipe(IRON,top,toe,0.091,6)
		_pipe(RUST,foot,toe,0.073,6)
		var mid:Vector3 = top.lerp(toe,0.54)
		_pipe(STEEL,foot,mid,0.057,6)
		_pipe(RUST,top,foot.lerp(toe,0.43),0.051,6)
		_pipe(COPPER,foot.lerp(toe,0.43),mid,0.046,6)
	_pipe(IRON,high-cross_rail*0.483-UP*0.191,high+cross_rail*0.487-UP*0.191,0.103)
	_pipe(STEEL,low-cross_rail*0.426-UP*0.186,low+cross_rail*0.426-UP*0.186,0.103)
	_box(IRON,low-UP*0.233,Vector3(0.378,0.182,0.741),-UP*0.411)
	for i in 3:
		var radius := 0.219 if i==1 else 0.131
		var start := high + cross_rail*((i-1)*0.383)
		var finish := low + cross_rail*((i-1)*0.383)
		if i==0:
			finish = start.lerp(finish,0.751)
		elif i==2:
			finish = start.lerp(finish,0.505)
		var along := (finish-start).normalized()
		_pipe([dark_green,sap,lichen][i],start,finish,radius,10)
		for t in [0.094,0.517,0.911]:
			var p := start.lerp(finish,t)
			_pipe(IRON,p-along*0.065,p+along*0.065,radius+0.035,10)
			_pipe(RUST if i!=1 else SILVER,p-along*0.034,p+along*0.034,radius+0.046,10)
		# Rust blooms on the lit surface of each pipe, past the seam clamps.
		var crown := cross_rail.cross(along).normalized() * (0.938*radius)
		var scar := start.lerp(finish,[0.302,0.686,0.376][i])+crown
		_pipe(RUST,scar-along*0.085,scar+along*0.036,radius*0.446,7,radius*0.291)
		_pipe(COPPER,scar+cross_rail*0.035,scar+cross_rail*0.035+along*0.082,0.039,6)
		_pipe(RUST,finish-along*0.035,finish+along*0.036,radius+0.017,10)
		_pipe(INK,finish+along*0.034,finish+along*0.048,radius*0.78,10)
		if i==1:
			# Fractured elbow with the dark, open bore facing the player.
			var mouth := finish + Vector3(0.082,0.142,0.146)
			var normal := Vector3(0.376,0.69,0.618).normalized()
			_pipe(dark_green,finish-normal*0.084,mouth,radius,10)
			_pipe(RUST,mouth-normal*0.039,mouth+normal*0.021,0.228,10)
			_pipe(INK,mouth+normal*0.019,mouth+normal*0.042,0.167,10)
			for angle in [0.74,1.18,3.92]:
				var tooth := mouth+cross_rail.rotated(normal,angle)*0.197
				_pipe(COPPER,tooth,tooth+normal*0.092,0.039,5,0.014)
	# Shutoff valve on the squat auxiliary pump.
	var stem := Vector3(-0.662,0,0.453)
	_drum(IRON,stem+UP*0.079,0.339,0.158)
	_drum(dark_green,stem+UP*0.371,0.267,0.482)
	_drum(COPPER,stem+UP*0.578,0.316,0.084)
	_drum(STEEL,stem+UP*0.718,0.112,0.266)
	_pipe(RUST,stem+UP*0.401,Vector3(-0.575,0.406,-0.23),0.126)
	var wheel := stem+UP*0.889
	_drum(WINE,wheel,0.124,0.15)
	for i in 10:
		var a := X.rotated(UP,i*TAU/10)
		var b := X.rotated(UP,(i+1)*TAU/10)
		_pipe(RED,wheel+a*0.341,wheel+b*0.341,0.062,7)
		if i%2==0:
			_pipe(RED,wheel,wheel+a*0.328,0.044,6)
	_drum(GOLD,wheel+UP*0.084,0.059,0.068,6)
