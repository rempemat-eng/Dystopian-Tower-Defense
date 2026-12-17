extends SceneTree
const Register=preload("res://src/regional/gallery/register.gd")
func _initialize():
	var g:=Register.make()
	var err:=0
	for i in g.map.sites.size():
		var p:Vector2=g.map.sites[i]
		var reason:=g.map.reason(p)
		if reason or g.map.distance_to_road(p)>3.8:
			print(i," at ",p," · ",reason," · ",g.map.distance_to_road(p))
			if reason:err+=1
	for i in range(0,g.map.road.size(),18):print("km ",i/18," ", snapped(g.map.distances[i],.01),"/",snapped(g.map.distances.back(),.01)," ",snapped(g.map.distances[i]/g.map.distances.back(),.001)," · ",g.map.road[i])
	print("upper ",g.rules.upper," lower ",g.rules.lower)
	quit(err)
