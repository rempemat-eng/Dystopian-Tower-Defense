extends SceneTree
## Physical location, programme ownership and clock-driven level/alert.
const Game:=preload("res://src/game.gd")
const Stand:=preload("res://src/receiving.gd")
const Map=Game.Map
const FX=preload("res://src/fx.gd")
var count:=0
var errors:=0

func check(ok:bool,note:String):
	count+=1
	if ok:return
	errors+=1
	push_error(note)

func survey(stop:int,resource:String):
	var g:=Game.new(stop,2)
	var map:=g.map
	var m:=Stand.new(map,resource)
	var id:=map.id+" "+resource+" "
	m.reset(g.water,g.starting_water())
	check(m.glass.visible and not m.alarm.visible and m.displayed==1.,id+"full on Drought")
	check(m.foot.distance_to(Vector3(map.DEPOT.x,0.,map.DEPOT.y))<3.,id+"serves the release line")
	check(not map.buildable(Vector2(m.foot.x,m.foot.z)),id+"inside an existing reserve")
	var surface:=m.get_node("MeterAndSupply") as MeshInstance3D
	var verts:PackedVector3Array=surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var clearance:=INF
	var sites:=INF
	var distinct:={}
	for v in verts:
		var p:=Vector2(v.x,v.z)
		distinct[Vector2i(p*32.)]=p
	for p:Vector2 in distinct.values():
		clearance=minf(clearance,map.distance_to_road(p))
		for spot:Vector2 in map.sites:sites=minf(sites,spot.distance_to(p))
	check(clearance>=1.34,id+"lane and shoulder "+str(clearance))
	check(sites>=.92,id+"commissioned footings "+str(sites))
	# Measure native meshes rather than just checking the desired constants.
	var glass:=m.glass.mesh.get_aabb()
	check(absf(glass.size.x-.15)<.001 and absf(glass.size.y-.85)<.001,id+"common physical sight glass")
	check(m.sign_face.y-m.foot.y<1.39 and m.sign_face.y>m.glass.position.y+glass.size.y,id+"number plate above fluid")
	var lens:=m.alarm.mesh.get_aabb()
	check(m.alarm.position.y+lens.end.y-m.foot.y<1.65 and lens.size.x<.15,id+"shoulder height lens")
	for part in [m.glass,m.needle,m.alarm]:
		var finish:=part.material_override as StandardMaterial3D
		check((finish.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED)==(part==m.alarm),id+"only the warning lamp is lit")
	var strip:=m.needle.mesh.get_aabb()
	check(strip.size.x>glass.size.x and strip.size.x<.23 and strip.size.y<.06,id+"close fitted brass rider")
	var full:=m.needle.position
	m.raid(.1,3)
	m.advance(.1,12,15)
	check(m.alarm.visible,id+"raid flash")
	m.advance(.26,12,15)
	var midway:=m.needle.position
	m.advance(.26,12,15)
	check(midway==m.needle.position and m.displayed>.8 and m.displayed<1.,id+"pause holds moving float")
	m.advance(.41,12,15)
	check(not m.alarm.visible,id+"gap between beats")
	m.advance(.61,12,15)
	check(m.alarm.visible and is_equal_approx(m.displayed,.8),id+"second flash and exact new level")
	check(is_equal_approx(m.needle.position.distance_to(full),Stand.TRAVEL*.2),id+"float reads actual debit")
	m.advance(2.,12,15)
	m.advance(2.1,11,15)
	m.advance(2.52,11,15)
	check(not m.alarm.visible and is_equal_approx(m.displayed,11./15.),id+"spending does not trigger the alarm")
	m.advance(3.,12,15)
	m.advance(3.41,12,15)
	check(not m.alarm.visible and is_equal_approx(m.displayed,.8),id+"repair fills the sight glass")
	m.raid(4.,3)
	m.raid(4.,4)
	m.advance(4.,5,15)
	m.advance(4.5,5,15)
	check(is_equal_approx(m.displayed,5./15.),id+"simultaneous raids use actual balance")
	m.advance(6.,0,15)
	check(not m.glass.visible and m.alarm.visible and m.displayed==0.,id+"empty on final tick")
	m.reset(9,20)
	check(m.glass.visible and not m.alarm.visible and is_equal_approx(m.displayed,.45),id+"restored shift")
	var labels:=FX.new()
	for pitch in Map.TILTS:
		Map.pitch=pitch
		for zoom in [1.,1.65,2.62,3.]:
			Map.magnification=zoom
			Map.translation=Vector2(640,330)-Map.ORIGIN-map.DEPOT*Map.pixels()
			var area:=m.gauge_area()
			var gate:=FX.gate_position(map)
			labels.occupied.assign([area])
			for t in [0.,.28,.76]:
				var base:=labels._label_slot(gate-Vector2(0.,23.+28.*t),92)
				var receipt:=Rect2(base-Vector2(0,17),Vector2(92,22))
				check(not receipt.intersects(area),id+"receipt clears the gauge "+str(zoom))
			check(area.has_point(Map.screen(Map.projected_foot(m.sign_face))),id+"sign follows tilt")
			for point:Vector3 in [m.glass.position,m.needle.position,m.alarm.position+Vector3.UP*lens.end.y]:
				check(area.has_point(Map.screen(Map.projected_foot(point))),id+"hardware protected on screen")
	Map.translation=Vector2.ZERO
	Map.magnification=1.
	Map.pitch=Map.PITCH
	labels.flights.free()
	labels.free()
	m.free()

func _initialize():
	for stop in 4:survey(stop,"water")
	survey(3,"fuel")
	print("Receiving stands: %d checks, %d failed"%[count,errors])
	quit(int(errors!=0))
