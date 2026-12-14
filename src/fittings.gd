extends RefCounted
## Shared lengths of pipe, structural steel and the Toll collector's breakaway doors.
const Props = preload("res://src/props.gd")
const IRON := Color("39393a")
const BRASS := Color("b26e42")
const GOLD := Color("d8a85d")

var _panel: ArrayMesh
var _surface := StandardMaterial3D.new()

func _init():
	_surface.vertex_color_use_as_albedo = true
	_surface.roughness = 1.
	_surface.cull_mode = BaseMaterial3D.CULL_DISABLED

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

# Four bolted doors ride on the rear rack of the Toll collector.
func plate() -> MeshInstance3D:
	if not _panel:
		var p := Props.new()
		p.box(Vector3.ZERO,Vector3(.441,.118,.573),IRON)
		p.box(Vector3.UP*.074,Vector3(.397,.118,.526),BRASS)
		p.box(Vector3.UP*.139,Vector3(.393,.026,.156),GOLD)
		for z in [-.166,.166]:
			_drum(p,Vector3(.088,.138,z),.028,.048,IRON,-1,6)
		for i in p.colors.size():
			p.colors[i] = p.colors[i].srgb_to_linear()
		var result := p.mesh(true)
		_panel = result.mesh
		result.free()
	var part := MeshInstance3D.new()
	part.mesh = _panel
	part.material_override = _surface
	return part
