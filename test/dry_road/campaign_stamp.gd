extends "res://test/dry_road/stamp.gd"
## The four shared jobs reference the same stock as the proving shift.
## One additional mesh library holds the five local jobs and four final duties.
const EXTRA:={"local/buggy":1.45,"local/kite":1.308,"local/tipper":2.15,"local/flatbed":2.18,
	"local/tender":1.85,"finals/collector":2.6,"finals/rake":2.6,"finals/jack":2.6,"finals/tug":2.6}
func _initialize():
	var args:=OS.get_cmdline_user_args()
	quit(1)
	if args.size() not in [1,2]:return
	var fleet:={}
	for name:String in EXTRA:
		var item:=_stamp(name,args[0],EXTRA[name])
		if not item or item.parts.size()!=1:return
		var job:=name.get_file()
		# A fixed carrier must not exceed the lane. Wings cross above it.
		var scale:float=item.length/item.bounds.size.x
		if job!="kite" and item.bounds.size.z*scale>1.04:
			push_error("Standing width of "+job)
			return
		fleet[job]=item
	var book:=Resource.new()
	book.set_meta("fleet",fleet)
	quit(ResourceSaver.save(book,args[1] if args.size()==2 else "res://art/line_fleet.res",ResourceSaver.FLAG_COMPRESS))
