extends SceneTree
## Direct entry for route inspections. Gameplay loads from the main source tree.
func _initialize():
	root.add_child(preload("res://src/regional/line/station.gd").new())
