extends SceneTree
## Join an ArrayMesh key from a census to the model that supplied it.
func inspect(value:Variant,label:String):
	if value is ArrayMesh:
		print(value.resource_path.get_file()," ",label)
	elif value is Dictionary:
		for k in value:inspect(value[k],label)
	elif value is Array:
		for part in value:inspect(part,label)

func _initialize():
	for path in ["res://art/crew_shift.res","res://art/trial_fleet.res","res://art/haul_shift.res",
			"res://art/line_fleet.res","res://src/regional/regions/stock.res","res://src/regional/dock/quay.res"]:
		var model:Resource=load(path)
		for section in model.get_meta_list():
			var table=model.get_meta(section)
			if table is Dictionary:
				for k in table:inspect(table[k],str(k))
	quit()
