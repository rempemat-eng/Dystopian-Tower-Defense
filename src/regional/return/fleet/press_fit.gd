extends "res://src/quarry_mesh.gd"
## An axle flange seated against a wider hub has no exposed inboard
## face. Keep the same side facets and the full outboard face. Mounts
## at the shared plane must completely cover the smaller opening.
func flange(a:Vector3,b:Vector3,r:float,c:Color,sides:int,end_radius:=-1.):
	var axis:=a.direction_to(b)
	var u:=axis.cross(Z if absf(axis.z)<.9 else X).normalized()
	var v:=u.cross(axis)
	var low:=PackedVector3Array()
	var high:=PackedVector3Array()
	for i in sides:
		var angle:=(i+.5)*TAU/sides
		var ray:=u*cos(angle)+v*sin(angle)
		low.append(a+ray*r)
		high.append(b+ray*(r if end_radius<0. else end_radius))
	band(low,high,c)
	cap(high,c)
