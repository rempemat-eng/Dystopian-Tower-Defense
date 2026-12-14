extends MultiMeshInstance3D
## One draw call for windblown grit, highlights on the water and shed sparks.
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

func advance(time:float):
	for i in 64:
		var pos:Vector3
		var shape:Vector3
		var color:Color
		if i<14:
			var f := fmod(time*.48+i*.38,1.)
			pos = Vector3(-.7+2.14*cos(3.1*i+f*.51),.09,1.5+sin(1.34*i+f*.26))
			shape = Vector3(.09+sin(f*PI)*.33,.015,.049)
			color = Color(.49,1.,.89,.48*sin(f*PI))
		elif i<24:
			var f := fmod(time*.65+i*.276,1.)
			pos = Vector3(-.19+.27*cos(i*1.45)+f*f*1.07,1.31+f*1.46,-7.98+sin(i*3.5)*.26)
			shape = Vector3(.056,.082,.044)
			color = Color(1,.43,.09,1.-f)
		else:
			var f := fmod(time*.17+i*.21,1.)
			pos = Vector3(fmod(i*19.13,45.)-25+f*7,.18+.23*f,sin(i*2.27)*9+.19*sin(f*PI))
			shape = Vector3(.11+.42*f,.024,.016)
			color = Color(1,.63,.38,.42*sin(f*PI))
		multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(shape),pos))
		multimesh.set_instance_color(i,color)
