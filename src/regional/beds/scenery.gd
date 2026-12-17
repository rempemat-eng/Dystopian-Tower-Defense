extends "res://src/regional/site.gd"
const Wash=preload("res://src/regional/beds/wash.gd")
func build_site(_map):
	var b:=_FDBatch.new()
	b.box(Vector3(0,-.16,0),Vector3(78,.14,52),Color("667249"))
	for wall:Rect2 in Wash.WALLS:
		var p:=wall.get_center()
		b.box(Vector3(p.x,-.07,p.y),Vector3(wall.size.x,.1,wall.size.y),Color("8d8576"))
	add_child(b.finish("ServiceWalls"))
