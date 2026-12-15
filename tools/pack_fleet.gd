extends SceneTree
## godot --headless -s tools/pack_fleet.gd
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

func _initialize():
	quit(1)
	Kit._issue_book={}
	for key:String in Kit.ENTRIES:
		for job in 3:
			var model:=_donor(key)
			Kit.fit(key,job,model)
			model.free()
	if Kit._issue_book.size()!=Kit.ENTRIES.size()*3:return
	var book:=Resource.new()
	book.set_meta("dispatch",Kit._issue_book)
	print("Packing ",Kit._issue_book.size()," vehicle bodies")
	quit(ResourceSaver.save(book,Kit.BOOK,ResourceSaver.FLAG_COMPRESS))
