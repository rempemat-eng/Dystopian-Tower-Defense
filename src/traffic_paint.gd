extends RefCounted
## Live paint only. Keep the title, guide, placement ghost, signalling lamps
## and actual art resources independent of the active map and camera.
const Finish = preload("res://src/traffic_paint.gdshader")
const Map = preload("res://src/map.gd")

# Sky fill for towers / vehicles. Dark chassis on salt, pale roofs on shale.
const FILL := {
	"deadwater": Vector2(.23,.28),
	"limekiln": Vector2(.31,.30),
	"salt": Vector2(.05,.22),
	"coast": Vector2(.30,.29)
}
# Existing enamel swatch, road treatment. Both are specified as sRGB.
const PAINT := {
	"repeater":["c55232","ff5935"], "arc":["42847e","52d9c8"],
	"mortar":["e2d5b4","fff5d8"], "winch":["d39a40","ffc034"],
	"flare":["dba458","ffd390"], "axle":["ce5237","f27142"],
	"bike":["dfd1ab","fff6ba"], "buggy":["dfd5b4","e3f3ff"],
	"hauler":["398682","36ccb7"], "scrapper":["cc9236","ffbb2c"],
	"kite":["b75435","ff7445"], "crawler":["d5a048","fc8236"],
	"tipper":["e2d7bd","ffefbe"], "flatbed":["d6a049","ffcb45"],
	"tender":["b7582f","ff7041"], "boss":["ac4230","ed6342"],
	"rake":["d16d33","ff8636"], "jack":["d29b3c","ffbf30"], "tug":["b7582f","ff7851"]
}

# Cab stencils in local space, in the same draw as the chipped enamel.
const CAB := {"buggy":1, "scrapper":2, "crawler":3, "hauler":4, "flatbed":5, "tender":6}

var materials := {}
var fill:Vector2 = FILL.deadwater
var fit := 1.

func set_map(id:String):
	fill=FILL.get(id,FILL.deadwater)
	materials.clear()

func set_zoom(zoom:float):
	var amount:=Map.fit_boost(zoom)
	if fit==amount:return
	fit=amount
	for material in materials.values():material.set_shader_parameter("fit",fit)

func mount(model:Node3D,key:String,tower:bool):
	if not PAINT.has(key):return
	if not materials.has(key):
		var material:=ShaderMaterial.new()
		material.shader=Finish
		var colors:Array=PAINT[key]
		material.set_shader_parameter("cab",CAB.get(key,0))
		material.set_shader_parameter("sample_paint",_linear(colors[0]))
		material.set_shader_parameter("stripe",_linear(colors[1]))
		material.set_shader_parameter("exposure",fill.x if tower else fill.y)
		material.set_shader_parameter("fit",fit)
		materials[key]=material
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var stock:=part.material_override as StandardMaterial3D
		if stock and stock.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED and stock.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED:
			part.material_override=materials[key]

static func _linear(hex:String)->Vector3:
	var c:=Color(hex).srgb_to_linear()
	return Vector3(c.r,c.g,c.b)
