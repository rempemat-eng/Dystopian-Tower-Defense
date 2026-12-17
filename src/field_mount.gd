extends RefCounted
## The attachment is a child of its own joint. Nothing here moves an effect
## origin, alters a weapon's traverse or advances a simulation clock.
static var shapes:={}
static var finish:ShaderMaterial

static func part(post:Node3D,host:Node3D,b,key:String)->MeshInstance3D:
	var key_id:String=post.get_meta("fitting_id")+"_"+key
	if not shapes.has(key_id):
		var source:MeshInstance3D=b.finish("FieldPart")
		shapes[key_id]=source.mesh
		source.free()
	var joint:=MeshInstance3D.new()
	joint.name="FieldKit"
	joint.set_meta("component","Field_"+key_id)
	joint.mesh=shapes[key_id]
	if not finish:
		finish=ShaderMaterial.new()
		finish.shader=preload("res://src/workwear.gdshader")
		finish.set_shader_parameter("tooth",preload("res://art/surface.png"))
	joint.material_override=finish
	host.add_child(joint)
	if host==post:
		var bed:=post.get_node_or_null("Plinth") as Node3D
		if bed:joint.rotation.y=bed.rotation.y
	var parts:Array=post.get_meta("fittings")
	parts.append(joint)
	return joint
