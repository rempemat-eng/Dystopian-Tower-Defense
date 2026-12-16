extends RefCounted
## World and title each own their finishes. The static portrait atlas,
## placement ghost and unshaded signal lamps retain their own materials.
const Finish = preload("res://src/traffic_paint.gdshader")
const Map = preload("res://src/map.gd")

# Sky fill for towers / vehicles. Salt towers stand on dark timber. Keep their roofs lighter than the dock.
const FILL := {
	"deadwater": Vector2(.23,.28),
	"limekiln": Vector2(.31,.30),
	"salt": Vector2(.24,.22),
	"coast": Vector2(.41,.29),
	"canal": Vector2(.29,.29), "mill": Vector2(.31,.31),
	"thaw": Vector2(.24,.20), "dock": Vector2(.36,.27)
}
# Existing enamel swatch, road treatment. Both are specified as sRGB.
const PAINT := {
	"repeater":["ce4f33","ff5935"], "comb":["d59130","ffd357"],
	"mortar":["b69e71","ebdbb4"], "winch":["d59130","fbb53c"],
	# Pick up the ochre vessel body on every Pitch pot. Only one refit
	# still has Ratchet-red trim, so it cannot identify the issue.
	"sight":["9c8b67","e1c082"], "pitch":["a67432","d59e49"],
	"flak":["476979","85c3d5"], "rack":["30756e","60c1b6"],
	"watch":["30756e","75cabe"], "standpipe":["30756e","4ecbbd"],
	"bike":["dfd1ab","fff6ba"], "buggy":["dfd5b4","e3f3ff"],
	"hauler":["398682","36ccb7"], "scrapper":["cc9236","ffbb2c"],
	"kite":["b75435","ff7445"], "crawler":["d5a048","fc8236"],
	"tipper":["e2d7bd","ffefbe"], "flatbed":["d6a049","ffcb45"],
	"tender":["b7582f","ff7041"], "boss":["ac4230","ed6342"],
	"rake":["d16d33","ff8636"], "jack":["d29b3c","ffbf30"], "tug":["b7582f","ff7851"]
}

const STOCK := preload("res://art/surface.png")
# Hue of deposits relative to the local substrate. Lime dust, salt
# crust and wet silt should never share the Pass's orange shoulder.
const DEPOSITS := {
	"deadwater":Vector3(1.33,1.10,.81), "limekiln":Vector3(1.28,1.34,1.28),
	"salt":Vector3(1.42,1.36,1.30), "coast":Vector3(.89,.99,.96),
	"mill":Vector3(1.23,.96,.79), "canal":Vector3(1.05,.89,.68),
	"dock":Vector3(.87,.94,.98), "thaw":Vector3(1.33,1.40,1.47)
}
var sediment:Vector3=DEPOSITS.deadwater
var site:ShaderMaterial
var detail:=2

func set_detail(tier:int):
	detail=tier
	if site:site.set_shader_parameter("detail",tier)
	for material in materials.values():material.set_shader_parameter("detail",tier)

func surface(root:Node3D):
	if not site:
		site=ShaderMaterial.new()
		site.shader=Finish
		site.set_shader_parameter("stock",STOCK)
		site.set_shader_parameter("detail",detail)
		site.set_shader_parameter("site",true)
		site.set_shader_parameter("sediment",sediment)
	var parts:=root.find_children("*","MeshInstance3D",true,false)
	if root is MeshInstance3D:parts.append(root)
	for part:MeshInstance3D in parts:
		var mat:=part.material_override as StandardMaterial3D
		if mat and mat.vertex_color_use_as_albedo and mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED and not mat.transparency:
			part.material_override=site


var materials := {}
var fill:Vector2 = FILL.deadwater
var fit := 1.

func set_map(id:String):
	fill=FILL.get(id,FILL.deadwater)
	sediment=DEPOSITS.get(id,DEPOSITS.deadwater)
	if site:site.set_shader_parameter("sediment",sediment)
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
		material.set_shader_parameter("stock",STOCK)
		material.set_shader_parameter("detail",detail)
		material.set_shader_parameter("crew",tower)
		if tower:preload("res://src/union_mark.gd").issue(material,key)
		var colors:Array=PAINT[key]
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
