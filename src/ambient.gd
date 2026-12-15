extends MultiMeshInstance3D
const Pass := preload("res://src/maps/deadwater.gd")
## Steam, drift, boiler sparks and ripples share two instanced meshes.
var flues:=PackedVector3Array()
var vats:=PackedVector3Array()

func _ready():
	# Same mouth and tray centres as the two yawed boiler meshes.
	for prop in Pass.SCENERY:
		if prop[0]!="boiler":continue
		var p:=Vector3(prop[1].x,0,prop[1].y)
		flues.append(p+Vector3(-.99,2.705,-.51).rotated(Vector3.UP,prop[3]))
		vats.append(p+Vector3(-.18,1.26,.28).rotated(Vector3.UP,prop[3]))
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
			pos=vats[i%vats.size()]+Vector3(.19*cos(i*1.45)+f*f*.83,1.42*f,.16*sin(i*3.5))
			shape = Vector3(.056,.082,.044)
			color = Color(.91,.47,.18,smoothstep(0.,.07,f)*(1.-f))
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

# Use the first two drift slots for steam curling from the
# boiler stacks. Keep the same number of sheets at each quality setting.
func _steam(i:int,f:float,time:float)->Transform3D:
	var bend:=sin(time*1.71+i*2.34+f*2.1)
	var at:=flues[i]+Vector3(f*f*(.87+.16*bend),1.26*f,.08*bend*f)
	var radius:=.148+f*(.27+.043*bend)
	var shape:=Basis.from_scale(Vector3(radius,1.,radius*1.27)).rotated(Vector3.RIGHT,1.02)
	return Transform3D(shape,at)

func _advance_veils(time:float):
	for i in WINDBEDS.size():
		if i<flues.size():
			for j in veil_count:
				var f:=fmod(time*(.347+.051*i)+.438*i+float(j)/veil_count,1.)
				var id:=i*veil_count+j
				veils.multimesh.set_instance_transform(id,_steam(i,f,time))
				veils.multimesh.set_instance_color(id,Color(.68,.62,.55,.415*sin(f*PI)))
			continue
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
