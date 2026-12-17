extends Node3D
## Glider aprons and the common surface normals for quay and causeway.
const Strip=preload("res://src/air_strip.gd")
const FACE:=preload("res://src/map.gd").EYE
const RISE:=Vector3(0,FACE.z,-FACE.y)

# Shared normals at each joint keep the outer rim continuous around bends.
static func edge(i:int,path:Array)->Vector3:
	var a:Vector2=path[maxi(0,i-1)]
	var b:Vector2=path[mini(i+1,path.size()-1)]
	return Vector3(b.x-a.x,0,b.y-a.y).normalized().cross(Vector3.UP)

func _init(layout):
	name="GliderAprons"
	var b:=Strip.Batch.new()
	Strip.strip(b,layout,true)
	Strip.strip(b,layout,false)
	for i in b.colors.size():
		b.colors[i]=b.colors[i].srgb_to_linear()
	add_child(b.mesh())
