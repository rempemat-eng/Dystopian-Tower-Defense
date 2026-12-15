extends SceneTree
## Source-only eight-stop route. None of this directory is exported.
func _initialize():
	root.add_child(preload("res://test/frontier/line/station.gd").new())
