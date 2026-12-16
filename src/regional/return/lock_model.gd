extends RefCounted
## Runtime lock castings. The mesh baker and donor scenes stay offline.
const FILE:="res://src/regional/return/lock_kit.res"
const UNIT:=.415
const Fleet=preload("res://src/trial_fleet.gd")

static func model(key:String,level:=1,branch:=-1)->Node3D:
	var book:Resource=load(FILE)
	var job:=key
	if key=="block" and level>1:job="block%d%d"%[level,branch]
	var frame:=Node3D.new()
	frame.name=job
	frame.set_meta("issued",book)
	var stock=Fleet.Bed.new()
	stock.assemble(book.get_meta("kit")[job])
	stock.name="Bed"
	frame.add_child(stock)
	var u:float=1.42/stock.limits.size.x if key=="pinch" else UNIT
	var pivot:float=stock.limits.get_center().x if key=="pinch" else .0
	stock.transform=Transform3D(Fleet.FACE.scaled(Vector3.ONE*u),Vector3(pivot,-stock.limits.position.y,0.)*u)
	stock.finish(2,0.,0.)
	if key=="pinch":
		Fleet.Trim.fit(stock.paint,key,stock.transform)
		stock.enamel.set_shader_parameter("char_level",.85)
	return frame
