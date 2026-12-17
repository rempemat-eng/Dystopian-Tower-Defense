extends SceneTree
## A wind cut stays readable when a crew displaces the travelling gauges.
## Detached field kit only, run after staging with tools/film/field.py.
const Gate=preload("res://test/season/gate.gd")

func _initialize():call_deferred("_run")

func _run():
	var g=Gate.issue("registry")
	var yard=Gate._file("registry","scenery").new(g.map)
	root.add_child(yard)
	var errors:=check(g,yard)
	yard.free()
	if errors:push_error("Wind registry scenery failed %d checks"%errors.size())
	for text in errors:push_error(text)
	quit(0 if errors.is_empty() else 1)

func check(g,yard)->Array:
	var errors:=[]
	var road_clear:=INF
	var sites_clear:=INF
	for row in yard._skids:
		var footprint:Rect2=row[1]
		for path in [g.map.road,g.map.lower]:
			for p:Vector2 in path:
				road_clear=minf(road_clear,p.distance_to(p.clamp(footprint.position,footprint.end)))
		for p:Vector2 in Gate._file("registry","register").SITES:
			sites_clear=minf(sites_clear,p.distance_to(p.clamp(footprint.position,footprint.end)))
		for other in yard._skids:
			if other[0]!=row[0] and other[1].intersects(footprint):errors.append("Overlapping survey gear at %s"%footprint)
	if road_clear<1.4 or sites_clear<1.:errors.append("Move yard equipment clear of asphalt and surveyed starts")
	var case:Vector2=yard._skids.back()[1].get_center()
	yard.survey_foot(true,case)
	if yard.vane.is_visible_in_tree():errors.append("Rotor left behind when moving the recorder")
	yard.survey_foot(false,case)
	if not yard.vane.is_visible_in_tree():errors.append("Recorder failed to return with its rotor")
	yard.sync_local(g,0.)
	yard.advance(0.)
	if yard.sand.visible:errors.append("Drift before the first gust")
	for t in 102:
		g.rules.clock=.1*t
		yard.sync_local(g,g.rules.clock)
		yard.advance(g.rules.clock)
	if not yard.sand.visible or yard.fill<.99 or not g.rules.drift():errors.append("No drift during closure")
	if yard.turn<16. or absf(yard.cups.rotation.y)<.01 or absf(yard.rotor.rotation.z)<.01:errors.append("Wind indicators stalled")
	g.rules.ploughed=9.
	yard.sync_local(g,10.2)
	yard.advance(10.2)
	if yard.sand.visible or yard.fill>0. or g.rules.drift():errors.append("Rake left the shoulder closed")
	print("Wind registry | %d skids | road %.2f | surveyed starts %.2f | %d errors"%[yard._skids.size(),road_clear,sites_clear,errors.size()])
	return errors
