extends SceneTree
const Gate=preload("res://test/season/gate.gd")
const Yard=preload("res://src/regional/zero/scenery.gd")
const Visiting=preload("res://src/regional/return/works.gd")
var issues:=[]
func _initialize():call_deferred("_test")
func _test():
	var g=Gate.issue("zero")
	var map=g.map
	var yard:=Yard.new(map)
	var visitor:=Visiting.new()
	root.add_child(yard)
	var road:=INF
	var sites:=INF
	for slot in yard._skids:
		var footprint:Rect2=slot[1]
		for grade in map.grade_count():
			for p:Vector2 in map.route(grade):
				road=minf(road,p.distance_to(p.clamp(footprint.position,footprint.end)))
		for p:Vector2 in map.sites:
			sites=minf(sites,p.distance_to(p.clamp(footprint.position,footprint.end)))
		for other in yard._skids:
			if slot!=other and footprint.intersects(other[1]):issues.append("Stores overlap at %s"%footprint)
		yard.survey_foot(true,footprint.get_center())
		if slot[0].visible:issues.append("Loose gear blocks build")
		yard.survey_foot(false,Vector2.ZERO)
	if road<1.42 or sites<.99:issues.append("Move removable stock")
	for code in "dvfl":
		var cab:Dictionary=g._make_enemy(g.convoy[code],150,1)
		cab.distance=map.merge-3.*g.enemies.size()
		g._position(cab)
	for i in 121:
		g.rules.step(g)
		g.rules.after_move(g)
		yard.sync_local(g,i/60.)
		visitor.sync(yard,g,i/60.,2)
		yard.advance(i/60.)
	if yard.local.cabs.size()!=3 or visitor.fixtures.is_empty():issues.append("Missing local rig")
	var start:=yard.lamp.turn.rotation.y
	g.rules.beam=1
	g.water=16
	yard.sync_local(g,3.)
	if absf(yard.lamp.turn.rotation.y-start)<.1 or not yard.alarm.visible:issues.append("Stalled lamp")
	print("Kilometre zero | removable gear %d | road %.2f | sites %.2f | %d issues"%[yard._skids.size(),road,sites,issues.size()])
	for text in issues:push_error(text)
	visitor.reset()
	yard.free()
	quit(int(not issues.is_empty()))
