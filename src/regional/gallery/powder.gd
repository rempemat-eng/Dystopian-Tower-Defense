extends MeshInstance3D
## One depth submission for a chained, sprung winter chassis. All visible
## vertices, materials, moving hinges and wheel poses remain on their rig.
const Parts=preload("res://src/regional/gallery/powder_casts.res")
const Ink=preload("res://src/regional/gallery/powder.gdshader")
const Key=&"winter_caster"
var pumps:Array
var rows:=PackedVector4Array()
var coating:=ShaderMaterial.new()

func fit(van:Node3D):
	var bed=van.bed
	pumps=[bed.paint]+bed.joints
	assert(pumps.size()<=15)
	rows.resize(45)
	mesh=Parts.get_meta(van.key)
	coating.shader=Ink
	var c:Vector3=bed.limits.get_center()
	coating.set_shader_parameter("shell",Vector4(c.x,c.y,c.z,1./maxf(.001,bed.limits.size[bed.limits.size.max_axis_index()])))
	material_override=coating
	custom_aabb=bed.limits.grow(.35/van.unit)
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for p in pumps:p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bed.add_child(self)
	van.set_meta(Key,self)

func update(bed:Node3D):
	for i in pumps.size():
		var p:MeshInstance3D=pumps[i]
		var t:=p.transform
		var j:=3*i
		if not p.visible:
			rows[j]=Vector4.ZERO
			rows[j+1]=Vector4.ZERO
			rows[j+2]=Vector4.ZERO
			continue
		var b:=t.basis
		rows[j]=Vector4(b.x.x,b.y.x,b.z.x,t.origin.x)
		rows[j+1]=Vector4(b.x.y,b.y.y,b.z.y,t.origin.y)
		rows[j+2]=Vector4(b.x.z,b.y.z,b.z.z,t.origin.z)
	coating.set_shader_parameter("axle",rows)
	coating.set_shader_parameter("crush",maxf(0.,bed.wear))

static func animate(van:Node3D):
	if not Parts.has_meta(van.key):return
	if not van.has_meta(Key):new().fit(van)
	van.get_meta(Key).update(van.bed)
