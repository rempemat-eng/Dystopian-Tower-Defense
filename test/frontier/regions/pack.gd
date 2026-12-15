extends "res://test/dry_road/stamp.gd"
## Build a separate book behind the test gate. The base game never loads it.
const Car=preload("res://src/line_vehicle.gd")
const Jobs={"bike":"runner","hauler":"bowser","scrapper":"picker"}

func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1:return
	var book:=Resource.new()
	for region:String in ["coast","snow"]:
		var fleet:={}
		for code in Jobs:
			var job:String=Jobs[code]
			var model=load("res://test/frontier/regions/"+job+".gd").new()
			model.winter=region=="snow"
			model.build()
			var name:=job+"-"+region
			var data:=_read(args[0].path_join(name+".stock"))
			if not data or data[Mesh.ARRAY_VERTEX]!=model.p.verts or data[Mesh.ARRAY_NORMAL]!=model.p.normals:
				push_error(name+" requires a fresh cast")
				return
			for i in model.p.colors.size():
				var baked:Color=data[Mesh.ARRAY_COLOR][i]
				var base:Color=model.p.colors[i]
				if baked.r!=base.r or baked.g!=base.g or baked.b!=base.b:
					push_error(name+" requires a fresh colour bake");return
			var section:=_section(data,0,model.p.verts.size(),model)
			if not section:return
			var dims:Vector3=section.bounds.size
			var length:float=Car.LENGTHS[code]
			print(name,"  ",model.p.verts.size()/3," triangles, duty L/H/W ",dims*(length/dims.x))
			fleet[job]={"parts":[section],"length":length,"bounds":section.bounds}
		book.set_meta(region,fleet)
	quit(ResourceSaver.save(book,"res://test/frontier/regions/stock.res",ResourceSaver.FLAG_COMPRESS))
