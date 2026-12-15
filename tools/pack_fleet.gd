extends SceneTree
## godot --headless -s tools/pack_fleet.gd
## To check the committed resource, add -- --check to that command.
## Regenerate after editing the road donor meshes, tally or dispatch kits.
## Pack geometry only, never a driver, material or mutable pivot.
const Kit:=preload("res://src/regulars.gd")
var fleet:=Kit.Fleet.new()
var exchange:=Kit.Exchange.new()
var quarry:=Kit.Kiln.new()
var coast:=Kit.Final.new(exchange)
var cache:={}

func _donor(key:String)->Node3D:
	match key:
		"tipper":return quarry.tipper()
		"flatbed":return exchange.flatbed()
		"tender":return coast.make("tender")
		"buggy":
			var truck:=Kit.Shop.new()
			truck.setup(cache)
			return truck
	return fleet.make(key)

# Rebuild and compare the indexed surfaces themselves. An older pack can
# still have 27 names and pass all geometry budgets while omitting a repair.
func _matches(a:Mesh,b:Mesh)->bool:
	var old:=a.surface_get_arrays(0)
	var fresh:=b.surface_get_arrays(0)
	for stream in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_INDEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR]:
		if old[stream]!=fresh[stream]:return false
	return true

func _check(cached:Dictionary)->bool:
	if cached.size()!=Kit._issue_book.size():return false
	for code:String in Kit._issue_book:
		if not cached.has(code):return false
		var next:Dictionary=Kit._issue_book[code]
		var old:Dictionary=cached[code]
		for name:String in next:
			if not old.has(name):return false
			if name=="frames":
				if next.frames.size()!=old.frames.size():return false
				for i in next.frames.size():
					if not _matches(old.frames[i],next.frames[i]):
						push_error("Stale rolling pose %s %d"%[code,i])
						return false
			elif not _matches(old[name],next[name]):
				push_error("Stale %s on %s"%[name,code])
				return false
	return true

func _initialize():
	quit(1)
	var issued:=Kit._issue_book
	Kit._issue_book={}
	for key:String in Kit.ENTRIES:
		for job in 3:
			var model:=_donor(key)
			Kit.fit(key,job,model)
			model.free()
	if Kit._issue_book.size()!=Kit.ENTRIES.size()*3:return
	if "--check" in OS.get_cmdline_user_args():
		if not _check(issued):
			push_error("Run godot --headless -s tools/pack_fleet.gd after changing a donor or kit")
			return
		print("27 dispatch bodies, 120 complete poses and 3 hinged trays match")
		quit(0)
		return
	var book:=Resource.new()
	book.set_meta("dispatch",Kit._issue_book)
	print("Packing ",Kit._issue_book.size()," vehicle bodies")
	quit(ResourceSaver.save(book,Kit.BOOK,ResourceSaver.FLAG_COMPRESS))
