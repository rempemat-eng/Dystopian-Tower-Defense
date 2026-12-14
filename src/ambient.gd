extends MultiMeshInstance3D
const Pass := preload("res://src/maps/deadwater.gd")
## Two instanced meshes keep grain, low dust, boiler sparks and ripples on one clock.
func _ready():
	var cube := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cube.material = mat
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = cube
	multimesh.use_colors = true
	multimesh.instance_count = 64
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build_veils(mat)
	set_quality(2)

func advance(time:float):
	for i in multimesh.visible_instance_count:
		var pos:Vector3
		var shape:Vector3
		var color:Color
		if i<14:
			var f := fmod(time*.48+i*.38,1.)
			pos = Vector3(Pass.LAKE.x+3.05*cos(3.1*i+f*.51),.09,Pass.LAKE.y+1.64*sin(1.34*i+f*.26))
			shape = Vector3(.09+sin(f*PI)*.33,.015,.049)
			color = Color(.52,.84,.81,.41*sin(f*PI))
		elif i<24:
			var f := fmod(time*.65+i*.276,1.)
			var oven:Vector2 = Pass.SCENERY[4 if i%2 else 15][1]
			pos = Vector3(oven.x-.19+.27*cos(i*1.45)+f*f*1.07,1.31+f*1.46,oven.y+.25+sin(i*3.5)*.26)
			shape = Vector3(.056,.082,.044)
			color = Color(.91,.47,.18,1.-f)
		else:
			var f := fmod(time*.17+i*.21,1.)
			pos = Vector3(fmod(i*19.13,55.)-29+f*7,.18+.23*f,sin(i*2.27)*12+.19*sin(f*PI))
			shape = Vector3(.11+.42*f,.024,.016)
			color = Color(.91,.71,.53,.38*sin(f*PI))
		multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(shape),pos))
		multimesh.set_instance_color(i,color)
	_advance_veils(time)

# Let wind lift a thin sheet of dust in a few dry stretches. These are
# depth-tested, translucent planes only a handspan over the actual sand.
const WINDBEDS := [
	Vector2(-25,-6), Vector2(-16,-3.9), Vector2(-13,3.8), Vector2(-22,6.2),
	Vector2(-9.3,-8.1), Vector2(-8,8.3), Vector2(-3,-2.4), Vector2(1.3,-8),
	Vector2(1.2,5.7), Vector2(10.8,9.6), Vector2(13.2,-7.4), Vector2(18.9,3.7)
]
var veils := MultiMeshInstance3D.new()
var veil_count:=3

func set_quality(tier:int):
	veil_count=tier+1
	veils.multimesh.visible_instance_count=WINDBEDS.size()*veil_count
	multimesh.visible_instance_count=[28,44,64][tier]

func _build_veils(material:StandardMaterial3D):
	var sheet := preload("res://src/props.gd").new()
	var rim := PackedVector3Array([
		Vector3(-1,0,.33),Vector3(-.72,0,-.51),Vector3(-.24,0,-.69),
		Vector3(.11,0,-1),Vector3(.64,0,-.3), Vector3(1,0,.38),
		Vector3(.4,0,.35), Vector3(-.03,0,1), Vector3(-.52,0,.74)])
	for i in rim.size():
		sheet.triangle(Vector3(-.22,0,0),rim[i],rim[(i+1)%rim.size()],Color.WHITE)
		sheet.colors[-2] = Color(Color.WHITE,0)
		sheet.colors[-1] = Color(Color.WHITE,0)
	var plane := sheet.mesh()
	veils.multimesh = MultiMesh.new()
	veils.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	veils.multimesh.use_colors = true
	veils.multimesh.mesh = plane.mesh
	veils.material_override = material
	veils.multimesh.instance_count = WINDBEDS.size()*3
	veils.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(veils)
	plane.free()

static func _phase(i:int,time:float) -> float:
	return fmod(time*(.125+.016*(i%4))+.318*i,1.)

static func _drift(i:int,phase:float) -> Vector2:
	return WINDBEDS[i]+Vector2(phase*8.,.35*sin(2.5*i+phase*5.0))

func _advance_veils(time:float):
	for i in WINDBEDS.size():
		var phase := _phase(i,time)
		var alpha := .15*sin(phase*PI)
		var p := _drift(i,phase)
		for j in veil_count:
			var center := Vector3(p.x-j*.38,.19+.03*j,p.y+.31*sin(phase*3.+j*3.5+i))
			var shape := Vector3(1.45+.77*j+phase,1.,.16+.23*j+.22*phase)
			var yaw := .07*sin(i+phase*1.45 + float(j)*.22)
			var basis := Basis.from_scale(shape).rotated(Vector3.UP,yaw)
			var tint := Color(.85,.71,.51,alpha*(1.-.23*j))
			veils.multimesh.set_instance_transform(i*veil_count+j,Transform3D(basis,center))
			veils.multimesh.set_instance_color(i*veil_count+j,tint)
