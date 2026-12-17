extends RefCounted
## Keep the original hinge nodes for the pose, attachments and clearance
## tests. Draw identical opaque castings for a single post together. Never
## group across posts, since a distant gallery should still cull as a unit.
const WORKWEAR=preload("res://src/workwear.gdshader")

class Run:
	var parts:Array
	var holder:=MultiMeshInstance3D.new()
	var copies:=MultiMesh.new()
	var original_cast:int
	var mask:int

	func _init(owner:Node3D,identical:Array):
		parts=identical
		var sample:MeshInstance3D=parts[0]
		original_cast=sample.cast_shadow
		mask=sample.layers
		copies.transform_format=MultiMesh.TRANSFORM_3D
		copies.mesh=sample.mesh
		copies.instance_count=parts.size()
		holder.name="Castings_"+sample.name
		holder.layers=mask
		holder.cast_shadow=original_cast
		holder.material_override=sample.material_override
		holder.multimesh=copies
		owner.add_child(holder)
		for part:MeshInstance3D in parts:
			part.layers=0
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	func sync(frame:Transform3D):
		var count:=0
		for part:MeshInstance3D in parts:
			if not part.is_visible_in_tree():continue
			copies.set_instance_transform(count,frame*part.global_transform)
			count+=1
		if copies.visible_instance_count!=count:copies.visible_instance_count=count

	func release():
		for part in parts:
			if is_instance_valid(part):
				part.layers=mask
				part.cast_shadow=original_cast
		holder.free()

var stage:=-1
var runs:Array[Run]=[]

func release():
	for group in runs:group.release()
	runs.clear()
	stage=-1

func sync(post:Node3D,tier:int):
	if not post.is_inside_tree():return
	if tier!=stage:
		release()
		stage=tier
		var groups:={}
		for piece:MeshInstance3D in post.find_children("*","MeshInstance3D",true,false):
			var mat:=piece.material_override as ShaderMaterial
			if not mat or mat.shader!=WORKWEAR or not piece.visible or not piece.mesh:continue
			if piece.material_overlay or not piece.layers:continue
			var label:String=piece.get_meta("component","")
			# Preserve individual flashes and transient filings. Only opaque
			# inventory made in the same workshop belongs in these batches.
			if label.is_empty() or label=="Flash" or label.begins_with("CutFiling"):continue
			var key:=[piece.mesh,mat,piece.layers,piece.cast_shadow]
			if not groups.has(key):groups[key]=[]
			groups[key].append(piece)
		for parts:Array in groups.values():
			if parts.size()>=2:runs.append(Run.new(post,parts))
	if runs.is_empty():return
	var frame:=post.global_transform.affine_inverse()
	for group in runs:group.sync(frame)
