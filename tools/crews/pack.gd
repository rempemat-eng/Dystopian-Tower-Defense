extends SceneTree
## The mesh library is compressed once, not regenerated on each map load.

const CREWS := ["repeater","pitch","mortar","sight","rack","flak","comb","winch","standpipe","watch"]
# The old camera-facing hull used to determine the working scale. Its
# outermost corner is always on the Low mesh except at these five sites.
# Retain those measured radii so bevels and bolts cannot move the pivots.
const FOOTPRINTS := {
	"pitch":[1.95989191532135,0.,0.],
	"mortar":[1.89316821098327,1.92533898353577,1.85518908500671],
	"sight":[2.29468083381653,0.,0.]
}
const STRIDE:=12 # position, normal, linear paint + visibility, material + grain

var folder:String
var nfaces:=0

# Portrait placement uses the four projected support points, not an
# axis-aligned box. Retain the 3D hull if a cell changes angle. Godot's
# QuickHull welds very close points, so also keep exact extrema at the
# current atlas pose from the unmodified surface.
func _rim(mesh:ArrayMesh,yaw:float)->PackedVector3Array:
	var hull:=mesh.create_convex_shape(true,false)
	assert(hull and hull.points.size()>=4)
	var rim:=hull.points
	var vertices:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var turn:=Basis(Vector3.UP,yaw-.39)
	var angle:=deg_to_rad(29.)
	var down:=Vector3(0.,-cos(angle),sin(angle))
	var limits:=Vector4.INF
	var support:=PackedVector3Array([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])
	for point in vertices:
		var p:=turn*point
		var y:=down.dot(p)
		if p.x<limits.x:
			limits.x=p.x
			support[0]=point
		if -p.x<limits.y:
			limits.y=-p.x
			support[1]=point
		if y<limits.z:
			limits.z=y
			support[2]=point
		if -y<limits.w:
			limits.w=-y
			support[3]=point
	rim.append_array(support)
	return rim

func load_part(spec: Dictionary, scale:float, portrait:bool,crew:String,k:int,fixed:bool) -> ArrayMesh:
	var data:=FileAccess.get_file_as_bytes(folder.path_join(spec.file)).to_float32_array()
	assert(data.size()>0 and data.size()==int(spec.tri)*3*STRIDE)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,data.size(),STRIDE):
		st.set_normal(Vector3(data[i+3],data[i+4],data[i+5]))
		st.set_color(Color(data[i+6],data[i+7],data[i+8],data[i+9]))
		st.set_uv2(Vector2(data[i+10],data[i+11]))
		st.add_vertex(Vector3(data[i],data[i+1],data[i+2])*scale)
	st.index()
	st.optimize_indices_for_cache()
	var result:=st.commit()
	if fixed:result=preload("res://tools/crews/braces.gd").new().fit(result,crew,k,scale,portrait)
	if portrait:result.set_meta("portrait_vertices",_rim(result,spec.yaw))
	nfaces+=result.surface_get_array_index_len(0)/3
	return result

func _initialize():
	folder=OS.get_cmdline_user_args()[0]
	var catalog:={}
	var stock:=Resource.new()
	var select:=OS.get_cmdline_user_args().slice(1)
	if select:
		catalog=load("res://art/crew_shift.res").get_meta("assemblies").duplicate()
	for type:String in CREWS:
		if select and type not in select:continue
		for k in 5:
			var key:=type+str(k)
			var pieces:={}
			var rows:=[]
			var radius:=.0
			var survey:float=FOOTPRINTS.get(type,[0.,0.,0.])[1 if k==2 else (2 if k==4 else 0)]
			var stats:=[]
			for suffix:String in ["","_far"]:
				var path:=folder.path_join(key+suffix+".json")
				var groups:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
				rows.append(groups)
				var base:=FileAccess.get_file_as_bytes(folder.path_join(groups.Plinth.file)).to_float32_array()
				for j in range(0,base.size(),STRIDE):
					var extent:=Vector2(base[j],base[j+2]).length()
					radius=maxf(radius,extent)
					if suffix=="_far":survey=maxf(survey,extent)
			var level:int=[1,2,3,2,3][k]
			var scale:=minf((.835+.038*(level-1))/survey, (.466+.016*(level-1)))
			for layer in 2:
				nfaces=0
				for part:String in rows[layer]:
					var spec:Dictionary=rows[layer][part]
					var origin:=Vector3(spec.origin[0],spec.origin[1],spec.origin[2])*scale
					if not pieces.has(part):pieces[part]={"at":origin,"yaw":spec.yaw,"size":scale}
					else:assert(pieces[part].at.is_equal_approx(origin))
					pieces[part]["full" if layer==0 else "small"]=load_part(spec,scale,layer==0,type,k,part=="Plinth")
				stats.append(nfaces)
			print(key," ",stats,"  scale ",scale,"  radius ",radius*scale)
			catalog[key]=pieces
	stock.set_meta("assemblies",catalog)
	quit(ResourceSaver.save(stock,"res://art/crew_shift.res",ResourceSaver.FLAG_COMPRESS))
