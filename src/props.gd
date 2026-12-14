extends RefCounted
## Flat-shaded geometry builder. All of the fixed terrain shares one batch.
var verts := PackedVector3Array()
var colors := PackedColorArray()
var normals := PackedVector3Array()

func triangle(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var n := (c-a).cross(b-a).normalized()
	for v in [a,b,c]:
		verts.append(v)
		colors.append(color)
		normals.append(n)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,color:Color):
	triangle(a,b,c,color)
	triangle(c,d,a,color)

func box(p:Vector3,size:Vector3,c:Color,yaw:=0.0):
	var a := Vector3.RIGHT.rotated(Vector3.UP,yaw)*size.x*.5
	var b := Vector3.BACK.rotated(Vector3.UP,yaw)*size.z*.5
	var h := Vector3.UP*size.y
	var q := p+h*.5
	var corners := [q-a-b,q+a-b,q+a+b,q-a+b]
	quad(corners[0],corners[1],corners[2],corners[3],c)
	for i in 4:
		var x:Vector3 = corners[i]
		var y:Vector3 = corners[(i+1)%4]
		quad(x-h,y-h,y,x,c)

func line(a:Vector3,b:Vector3,w:float,c:Color):
	var d := b-a
	var t := d.normalized().cross(Vector3.UP)*w*.5
	quad(a-t,b-t,b+t,a+t,c)

func ring(x:float,y:float,z:float,rx:float,rz:float,sides:int,phase:=0.0) -> PackedVector3Array:
	var points := PackedVector3Array()
	for i in sides:
		var angle := phase+TAU*i/sides
		points.append(Vector3(x+rx*cos(angle),y,z+rz*sin(angle)))
	return points

func cap(r:PackedVector3Array,c:Color):
	for i in range(1,r.size()-1):
		triangle(r[0],r[i],r[i+1],c)

func band(bottom:PackedVector3Array,top:PackedVector3Array,c:Color):
	for i in bottom.size():
		var j := (i+1)%bottom.size()
		quad(bottom[i],bottom[j],top[j],top[i],c)

func mesh(indexed:=false) -> MeshInstance3D:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = verts
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	var result := MeshInstance3D.new()
	if indexed:
		# Mobile rigs share vertex work within each flat face. A weld or
		# chipped edge with a different normal or oxide colour stays split.
		var tool := SurfaceTool.new()
		tool.create_from_arrays(data)
		tool.index()
		result.mesh = tool.commit()
	else:
		result.mesh = ArrayMesh.new()
		result.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	result.material_override = mat
	return result
