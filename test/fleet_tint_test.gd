extends SceneTree
## Loaded shipping vehicles and the four proving grounds, including local
## machines. The full frame test in frontier/dock/plate_proof.gd additionally
## measures a real peak impact with and without the reflection on the GPU.
const Vehicle:=preload("res://src/line_vehicle.gd")
const Fleet:=preload("res://src/trial_fleet.gd")
const District:=preload("res://src/regional/regions/issue.gd")
const Mill:=preload("res://src/regional/mill/stock.gd")
const Thaw:=preload("res://src/regional/thaw/stock.gd")
const Relief:=preload("res://src/regional/relief/works.gd")
const Lock:=preload("res://src/regional/canal/ropewalk.res")
const Dock:=preload("res://src/regional/dock/quay.res")
var seen:=0
var failed:=0

func check(ok:bool,what:String):
	seen+=1
	if not ok:
		push_error(what)
		failed+=1

func stock(bed:Fleet.Bed,job:String):
	var shader:=bed.enamel
	var origin:Vector3=shader.get_shader_parameter("shell_center")
	var scale:Vector3=shader.get_shader_parameter("shell_scale")
	check(shader.shader==Fleet.SHADE and bed.paint.material_override==shader,job+" uses workshop paint")
	check((scale*bed.limits.size).is_equal_approx(Vector3.ONE) and origin.is_equal_approx(bed.limits.get_center()),job+" own shell coordinates")
	check(bed.paint.material_overlay==null and shader.get_shader_parameter("surface")==Fleet.SURFACE,job+" keeps material grain under impact")
	var intact:=true
	for j in bed.joints:
		if j.material_override!=shader or j.material_overlay:intact=false
	check(intact,job+" all fittings use the same response")
	for tier in 3:
		bed.finish(tier,1.,.75)
		check(shader.get_shader_parameter("strike")==1. and shader.get_shader_parameter("damage")==.75,job+" damage supplied "+str(tier))
		bed.finish(tier,0.,.75)
		check(shader.get_shader_parameter("strike")==0. and shader.get_shader_parameter("damage")==.75,job+" impact ends and wear stays "+str(tier))

func cast_body(body:Node3D,path:String,job:String):
	# Parts cast locally by the mill and boiler yards have vertex colours
	# and no impact shader. Check their actual mesh and material as well.
	var panel:=body.get_node_or_null(path) as MeshInstance3D
	if not panel:
		check(false,job+" missing painted part "+path)
		body.free()
		return
	var mat:=panel.material_override as StandardMaterial3D
	check(mat and mat.vertex_color_use_as_albedo and not mat.emission_enabled and not panel.material_overlay,job+" original panel finish")
	var pigment:PackedColorArray=panel.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var shades:={}
	for rgb:Color in pigment:
		shades[rgb]=true
		if shades.size()>8:break
	check(shades.size()>8,job+" distinct panel colours")
	body.free()

func _initialize():
	var jobs:=Vehicle.SHARED.keys()+Vehicle.LOCALS+Vehicle.FINALS
	for key in jobs:
		var cab:=Vehicle.new(key)
		cab.strike_from(Vector2(.6,.8))
		var axis:Vector3=cab.bed.enamel.get_shader_parameter("hit_plane")
		var c:=cab.bed.limits.get_center()
		check(is_zero_approx(axis.dot(Vector3(c.x,c.z,1.))),key+" directional hit centred on its own deck")
		cab.strike_from(Vector2.ZERO)
		check(cab.bed.enamel.get_shader_parameter("hit_plane")==Vector3.ZERO,key+" indirect hit has no preferred side")
		stock(cab.bed,key)
		if key in District.CODES.values():
			for region in ["coast","snow"]:
				check(District.fit(cab,region),region+" "+key+" refit")
				stock(cab.bed,region+" "+key)
		cab.free()
	for job in ["runner","breaker","picker","auger","bowser","chief","train"]:
		var drive:=Fleet.make(job)
		for bed in drive.beds:stock(bed,job)
		drive.free()
	for key in ["tractor","lead","rear","dredger","sling","shop"]:
		var bed:=Fleet.Bed.new()
		var kits:Dictionary=Dock.get_meta("quay") if key in ["sling","shop"] else Lock.get_meta("lock")
		bed.assemble(kits[key])
		stock(bed,key)
		bed.free()
	var relief:=Relief.new()
	for key in Relief.ROAD:
		var cab:=relief.model(key)
		stock(cab.get_node("Bed"),key)
		cab.free()
	var extra:=preload("res://test/frontier/return/lock_kit.gd").model("pinch")
	stock(extra.get_node("Bed"),"Pinch cab")
	extra.free()
	for key in ["dray","service","press"]:
		cast_body(Mill.convoy(key,1),"Patchwork" if key=="service" else "Cab",key)
	cast_body(preload("res://src/regional/return/mill_kit.gd").model("carrier",1,-1),"Wagon","Felt carrier")
	for boiler in [true,false]:
		cast_body(Thaw.vehicle(boiler,1),"Bed/Truck","Boiler" if boiler else "Service van")
	print("Fleet paint: %d checks, %d failed"%[seen,failed])
	quit(int(failed!=0))
