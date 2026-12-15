extends "res://test/dry_road/stamp.gd"
## Cast and pack with the campaign AO and edge treatment. See
## review/inland/relief-models for the two Godot calls and Blender pass.
const Works=preload("res://test/frontier/relief/works.gd")
const Vehicles=preload("res://test/frontier/relief/art/vehicles.gd")

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2 or args[0] not in ["cast","pack"]:
		push_error("Supply cast or pack and a bake folder")
		quit(1)
		return
	var result:={}
	for key in Works.ROAD.keys()+Works.POSTS:
		for stage in [""] if key in Works.ROAD else ["","20","21","30","31"]:
			var label:String=key+stage
			if args[0]=="cast" and args.size()>2 and key not in args.slice(2):continue
			var model
			if key in Works.ROAD:
				model=Vehicles.new()
				model.call(key)
			else:
				model=load("res://test/frontier/relief/art/plant.gd").new()
				model.call(key,1 if not stage else int(stage[0]),-1 if not stage else int(stage[1]))
			var count:=int(model.p.verts.size())
			var path:=args[1].path_join(label)
			if args[0]=="cast":
				var raw:=FileAccess.open(path+".raw",FileAccess.WRITE)
				for field in [model.p.verts,model.p.normals,model.p.colors]:
					raw.store_buffer(field.to_byte_array())
				raw.close()
				print(label," ",count/3," triangles")
				continue
			var data:=_read(path+".stock")
			if not data or data[Mesh.ARRAY_VERTEX]!=model.p.verts or data[Mesh.ARRAY_NORMAL]!=model.p.normals:
				push_error("Rebake "+label)
				quit(1)
				return
			var section:=_section(data,0,count,model)
			if section.is_empty():
				push_error("Invalid joint in "+label)
				quit(1)
				return
			result[label]=section
			var extent:Vector3=section.bounds.size
			extent*=Works.ROAD[key]/extent.x if key in Works.ROAD else Works.UNIT
			print(label," ",extent," ",section.joints.size()," joints")
			if extent.x>1.85 or extent.z>(.95 if key in Works.ROAD else 1.85):
				push_error("Model exceeds gauge "+label)
				quit(1)
				return
	if result:
		var book:=Resource.new()
		book.set_meta("kit",result)
		if ResourceSaver.save(book,Works.PACK,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Could not write "+Works.PACK)
			quit(1)
			return
	quit(0)
