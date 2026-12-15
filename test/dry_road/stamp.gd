extends SceneTree
## Offline only. Group the AO bake at real joints and pack game meshes.
## See review/convoy/Rolling-stock.md for the deterministic bake command.
const OUT:="res://art/trial_fleet.res"
const SIZES:={"runner":1.2,"breaker":1.51,"picker":1.47,"auger":2.05,"bowser":2.05,"chief":1.8,"train":6.55}
const FIELDS:=[Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]

class Shunter extends "res://test/dry_road/breaker.gd":
	func _buffer_head(center:Vector3,s:float):
		var start:=p.verts.size()
		super._buffer_head(center,s)
		joint(start,"shoe",center)

func _read(path:String)->Array:
	var file:=FileAccess.open(path,FileAccess.READ)
	if not file:return []
	var n:=file.get_length()/52
	if n<3000 or n%3 or n*52!=file.get_length():return []
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=file.get_buffer(n*12).to_vector3_array()
	data[Mesh.ARRAY_NORMAL]=file.get_buffer(n*12).to_vector3_array()
	data[Mesh.ARRAY_COLOR]=file.get_buffer(n*16).to_color_array()
	var edges:=file.get_buffer(n*12).to_vector3_array()
	var a:=PackedVector2Array()
	var b:=PackedVector2Array()
	for v in edges:
		a.append(Vector2(v.x,v.y))
		b.append(Vector2(v.z,0))
	data[Mesh.ARRAY_TEX_UV]=a
	data[Mesh.ARRAY_TEX_UV2]=b
	return data

func _piece(data:Array,intervals:Array)->ArrayMesh:
	var fields:=[]
	fields.resize(Mesh.ARRAY_MAX)
	for key in FIELDS:
		var values=data[key].slice(0,0)
		for bounds:Vector2i in intervals:
			values.append_array(data[key].slice(bounds.x,bounds.y))
		fields[key]=values
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,fields)
	return mesh

func _section(data:Array,start:int,end:int,builder)->Dictionary:
	var joints:={}
	var yz:=PackedVector2Array()
	for i in range(start,end):
		var v:Vector3=data[Mesh.ARRAY_VERTEX][i]
		yz.append(Vector2(v.y,v.z))
	var fixed_body:=[]
	var first:=start
	var front:=INF
	var total:=0
	for cut:Dictionary in builder.joints:
		if cut.start<start or cut.start>=end:continue
		if cut.start<first or cut.end>end or cut.start%3 or cut.end%3:return {}
		if cut.start>first:fixed_body.append(Vector2i(first,cut.start))
		var hub:Vector3=cut.at
		if cut.kind=="wheel":front=minf(front,hub.x)
		if cut.kind=="roller":hub.z=0.
		var key:=[cut.kind,hub]
		if not joints.has(key):
			joints[key]={"kind":cut.kind,"at":hub,"radius":cut.radius,"axis":cut.axis,"spans":[]}
		joints[key].spans.append(Vector2i(cut.start,cut.end))
		first=cut.end
	if first<end:fixed_body.append(Vector2i(first,end))
	var skin:=_piece(data,fixed_body)
	var bounds:=skin.get_aabb()
	total+=skin.surface_get_array_len(0)
	for joint:Dictionary in joints.values():
		joint.steer=joint.kind=="wheel" and joint.at.x==front
		var mesh:=_piece(data,joint.spans)
		joint.erase("spans")
		joint.mesh=mesh
		bounds=bounds.merge(mesh.get_aabb())
		total+=mesh.surface_get_array_len(0)
	if total!=end-start:return {}
	return {"skin":skin,"joints":joints.values(),"bounds":bounds,"profile":Geometry2D.convex_hull(yz)}

func _stamp(job:String,source:String,length:float)->Dictionary:
	var data:=_read(source.path_join(job+".stock"))
	if not data:return {}
	var builder=Shunter.new() if job=="breaker" else load("res://test/dry_road/"+job+".gd").new()
	builder.build()
	if data[Mesh.ARRAY_VERTEX]!=builder.p.verts or data[Mesh.ARRAY_NORMAL]!=builder.p.normals:
		push_error(job+" bake out of date")
		return {}
	var parts:=[]
	var cuts:PackedInt32Array=builder.cuts if job=="train" else PackedInt32Array([0,builder.p.verts.size()])
	var bounds:=AABB()
	for i in cuts.size()-1:
		var section:=_section(data,cuts[i],cuts[i+1],builder)
		if not section:return {}
		bounds=bounds.merge(section.bounds) if i else section.bounds
		parts.append(section)
	var ratio:float=length/bounds.size.x
	print(job," ",builder.p.verts.size()/3," triangles ",bounds.size*ratio," m")
	return {"parts":parts,"length":length,"bounds":bounds}

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1:
		push_error("Supply one directory of seven .stock files")
		quit(1)
		return
	var fleet:={}
	for job in SIZES:
		fleet[job]=_stamp(job,args[0],SIZES[job])
		if not fleet[job]:
			push_error("Bad stock or moving cut in "+job)
			quit(1)
			return
	var book:=Resource.new()
	book.set_meta("fleet",fleet)
	var result:=ResourceSaver.save(book,OUT,ResourceSaver.FLAG_COMPRESS)
	if result!=OK:push_error(error_string(result))
	quit(int(result!=OK))
