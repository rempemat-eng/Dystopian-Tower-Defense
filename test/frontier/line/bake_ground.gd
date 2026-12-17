extends SceneTree
## Re-run after changing ground rules or launch positions:
## godot --headless -s test/frontier/line/bake_ground.gd
const Run=preload("res://test/frontier/line/modes_runs.gd")
const Wash=preload("res://src/site_wash.gd")
const PATH:="res://src/regional/line/ground_survey.res"

func _initialize():
	var atlas:=Resource.new()
	for stop in 8:
		var g=Run.issue(stop,0)
		var wash=Wash.new()
		var cells:={}
		for key in ["repeater","comb","blade","standpipe"]:
			var label:=Wash._label(g,key)
			if not cells.has(label):cells[label]=wash._sample(g,label)
		atlas.set_meta(g.map.id,cells)
		print("Ground survey ",g.map.id)
	var err:=ResourceSaver.save(atlas,PATH,ResourceSaver.FLAG_COMPRESS)
	if err!=OK:push_error(error_string(err))
	quit(err)
