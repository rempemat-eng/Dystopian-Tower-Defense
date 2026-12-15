extends "res://test/dry_road/stamp.gd"
const Kit=preload("res://test/frontier/dock/kit.gd")
const BOOK:="res://test/frontier/dock/quay.res"
const JOBS:=["sling","shop","scale1","scale20","scale21","scale30","scale31"]
func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0] not in ["cast","pack"]:
		push_error("Expected cast or pack, then a workspace directory")
		quit(1)
		return
	var kits:={}
	for name in JOBS:
		var kit:=Kit.new()
		match name:
			"sling":kit.sling()
			"shop":kit.shop()
			_:kit.scale_post(int(name[5]),-1 if name=="scale1" else int(name[6]))
		var count:int=kit.p.verts.size()
		var file:=args[1].path_join(name)
		if args[0]=="cast":
			var raw:=FileAccess.open(file+".raw",FileAccess.WRITE)
			for field in [kit.p.verts,kit.p.normals,kit.p.colors]:raw.store_buffer(field.to_byte_array())
			raw.close()
			print(name," • ",count/3," triangles")
		else:
			var data:=_read(file+".stock")
			if not data or data[Mesh.ARRAY_VERTEX]!=kit.p.verts or data[Mesh.ARRAY_NORMAL]!=kit.p.normals:
				push_error(name+" is stale")
				quit(1)
				return
			var section:=_section(data,0,count,kit)
			if not section:
				push_error(name+" has an invalid joint")
				quit(1)
				return
			kits[name]=section
			print(name," ",section.bounds)
	if kits:
		var book:=Resource.new()
		book.set_meta("quay",kits)
		if ResourceSaver.save(book,BOOK,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Cannot save "+BOOK)
			quit(1)
			return
	quit(0)
