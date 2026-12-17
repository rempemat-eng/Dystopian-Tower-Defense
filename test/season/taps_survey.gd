extends SceneTree
const Gate=preload("res://test/season/gate.gd")
func _initialize():
	for style in ["good","a","b"]:
		var g=Gate.issue("taps",style)
		if not g:return quit(1)
		var pilot:=Gate.new()
		pilot.plan=Gate.order(g,style)
		pilot.prepare(g,false)
		print(style," stock ",g.scrap," cursor ",pilot.cursor," sites ",g.map.distances.back()," offset ",g.map.lower_distances[0])
		for i in g.map.sites.size():
			var p:Vector2=g.map.sites[i]
			if g.map.reason(p):print("blocked ",i," ",g.map.reason(p))
			for t in g.towers:
				if p.x==t.x and p.y==t.z:print(i," ",t.type," ",t.range)
		for step in pilot.plan:
			if step[1] is String:print(step[0]," ",step[1]," ",g.tower_spec(step[1]).cost," reason ",g.map.reason(g.map.sites[step[0]]))
		g.scrap=90000
		pilot.prepare(g,false)
		print("END ",pilot.cursor,"/",pilot.plan.size()," ",pilot.failure)
		for grade in 2:
			var at:float=g.map.distances.back()-8.8
			var i=g.map.lengths(grade).bsearch(at)
			print("coupling ",grade," at ",g.map.route(grade)[i]," before ",g.map.route(grade)[i-1])
	quit()
