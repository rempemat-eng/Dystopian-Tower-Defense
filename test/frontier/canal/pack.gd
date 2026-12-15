extends "res://test/dry_road/stamp.gd"
## Workshop import. See review/frontier/canal/README.md for the three steps.
const Stock=preload("res://test/frontier/canal/stock.gd")
const BOOK:="res://test/frontier/canal/ropewalk.res"
const JOBS:=["dredger","tractor","lead","rear","gang1","gang20","gang21","gang30","gang31"]
func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0] not in ["cast","pack"]:
		push_error("Expected cast or pack, then a workspace directory")
		quit(1)
		return
	var kits:={}
	for name in JOBS:
		var kit:=Stock.new()
		match name:
			"dredger":kit.dredger()
			"tractor":kit.tractor()
			"lead","rear":kit.cart(name=="rear")
			_:kit.gang(int(name[4]),-1 if name=="gang1" else int(name[5]))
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
		book.set_meta("lock",kits)
		if ResourceSaver.save(book,BOOK,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Cannot save "+BOOK)
			quit(1)
			return
	quit(0)
