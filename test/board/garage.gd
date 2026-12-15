extends RefCounted
const ORDER:=[
	"bike","buggy","hauler","scrapper","crawler","kite","tipper","flatbed","tender",
	"trike","sedan","van","bus","train","boss","rake","jack","tug"
]

static func source(key:String):
	if key in preload("res://src/haul_plant.gd").ENTRIES:return preload("res://src/haul_plant.gd")
	if key in ["trike","sedan","van","bus","train"]:return load("res://test/board/arrivals.gd")
	return load("res://test/board/regulars.gd")
