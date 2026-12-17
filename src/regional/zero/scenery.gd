extends "res://src/regional/site.gd"
func build_site(map):
	var batch:=_FDBatch.new()
	_fd_pave(batch,map.third.slice(0,map.third_distances.bsearch(map.merge)+1),.004)
	add_child(batch.finish("CampRoad"))
