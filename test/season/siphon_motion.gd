extends SceneTree
## Detached project only. Raise/lower the valve through one complete wash
## and sample the new parts at their actual poses. Ground wear, grit and
## water intentionally meet the road. Test raised solids, not those decals.
const Gate=preload("res://test/season/gate.gd")
const Plant=preload("res://src/regional/siphon/scenery.gd")
const Header=preload("res://src/regional/siphon/header.gd")
const UP=Vector3.UP
const Z=Vector3.BACK
const X=Vector3.RIGHT
const STEP:=.05
var raised:={}
var failed:={}
func check(ok:bool,what:String):
	if not ok and not failed.has(what):
		failed[what]=true
		push_error(what)

func sample(part:MeshInstance3D,movable:=false):
	for v:Vector3 in part.transform*part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if v.y<.101:continue
		var cell:=Vector2i(roundi(v.x/STEP),roundi(v.z/STEP))
		if not raised.has(cell) or not movable:raised[cell]=movable

func clearances(map):
	# Round down by half a cell diagonal rather than crediting air from
	# quantisation. Use both real road centrelines, including the join.
	var nearest:=INF
	var centre:=INF
	var margin:=STEP*sqrt(.5)
	for key:Vector2i in raised:
		var pt:=Vector2(key)*STEP
		if not raised[key]:
			for site:Vector2 in map.sites:nearest=minf(nearest,pt.distance_to(site)-margin)
		centre=minf(centre,map.distance_to_road(pt)-margin)
	print("Siphon: %d raised cells, fixed plant to post centres %.3f, all plant to road centres %.3f."%[raised.size(),nearest,centre])
	check(nearest>1.07,"Fixed equipment intrudes on a surveyed post")
	check(centre>1.11,"Plant inside a lane")

func _initialize():
	var g=Gate.issue("siphon")
	var site:=Plant.new(g.map)
	for part:MeshInstance3D in site.fixed_surface.get_children():sample(part)
	for rack in site._skids:
		var pos:Vector2=rack[1].get_center()
		sample(rack[0],true)
		site.survey_foot(true,pos)
		check(not rack[0].visible,"Skid blocks a placement preview")
		site.survey_foot(false,pos)
		site._clear_stock([{"x":pos.x,"z":pos.y}])
		check(not rack[0].visible,"Stock remains under a placed post")
	var moving:=[site.drive,site.outboard,site.bypass,site.pump_piston,site.pump_rod]
	for part in moving+[site.glass,site.wash]:
		check(not site.fixed_surface.is_ancestor_of(part),"Moving part cached with static batch")
	var lifted:=0.
	var ticks:=0
	for frame in 72:
		var time:=frame*.12
		while ticks<roundi(time/g.TICK):
			g.rules.step(g)
			ticks+=1
		site.sync_local(g,time)
		for part in moving:sample(part)
		var pin:Vector3=site.drive.transform*(X*.207+Z*.092)
		var rod:Transform3D=site.pump_rod.transform
		check(pin.distance_to(rod.origin)<.001,"Loose crank")
		check((rod*(X*.86)).distance_to(site.pump_piston.position)<.001,"Loose plunger")
		check(absf(site.pump_piston.position.y-Plant.SHAFT.y)<.001,"Plunger outside bore")
		check(site.wash.visible==(g.rules.open>0.),"Wash and timer disagree")
		check(site.jets[0].visible==(g.rules.open>.18),"Jet and valve disagree")
		lifted=maxf(lifted,site.bypass.position.y)
	check(lifted>.73 and site.bypass.position.y<.6,"Valve failed to cycle")
	clearances(g.map)
	site.free()
	quit(int(not failed.is_empty()))
