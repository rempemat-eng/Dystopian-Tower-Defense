extends RefCounted
## Donor enamel and hand-built stock share the weathering pass. Only the
## donor material is per actor, because it also carries hits and working wear.
const ENAMEL=preload("res://src/trial_enamel.gdshader")
const SITE=preload("res://src/traffic_paint.gdshader")
const TOOTH=preload("res://art/surface.png")
const ATLAS={
	"deadwater":["b56541","50948a","ead294",.46],
	"limekiln":["ce9353","75938c","f6efdb",.71],
	"salt":["aa5b3c","658d9a","eef4e8",.58],
	"coast":["d66639","37756f","acc5bd",.25],
	"canal":["916334","544b40","caa56a",.32],
	"mill":["aa4337","465878","975a41",.22],
	"dock":["c45835","355976","cfd9c9",.31],
	"thaw":["d6502a","df9c30","e9f5f7",.62]}
const HOME={
	"limekiln":["kite","crawler","tipper","breaker","rake"],
	"salt":["flatbed","chief","jack"],"coast":["tender","raft","tug"],
	"canal":["chain","tractor","lead","rear","pinch","bladder","dredger"],
	"mill":["dray","service","carrier","press"],"dock":["sling","draw","train","shop"],
	"thaw":["flush","boiler","sled"]}
static var finishes:={}
# The game has one graphics preset. Shared issued panels and future spawns
# must both switch sampling, even if a setting changes during a pause.
static var simple:=false
static func quality(tier:int):
	if simple==(tier==0):return
	simple=tier==0
	for paint in finishes.values():paint.set_shader_parameter("low",simple)

static func region(job:String)->String:
	for id in HOME:
		if job in HOME[id]:return id
	return "deadwater"

static func _pigment(hex:String)->Vector3:
	var c:=Color(hex)
	return Vector3(c.r,c.g,c.b)

static func _weather(m:ShaderMaterial,stop:String):
	if not stop in ATLAS:return
	var dye:Array=ATLAS[stop]
	m.set_shader_parameter("shop_red",_pigment(dye[0]))
	m.set_shader_parameter("shop_blue",_pigment(dye[1]))
	m.set_shader_parameter("fallout",_pigment(dye[2]))
	m.set_shader_parameter("deposit",dye[3])
	m.set_shader_parameter("frozen",stop=="thaw")
	m.set_shader_parameter("brine",stop in ["salt","dock","coast"])

static func dress(root:Node3D,job:String,stop:="",union:=false):
	if stop=="":stop=region(job)
	var district:="works_"+job if union else "staff" if job=="chief" else stop
	if root.get_meta("finish_district","")==district:return
	root.set_meta("finish_district",district)
	var stamped:={}
	for node:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		var mat:=node.material_override
		# Preserve the per-viewport bake on stock already painted by Rigs.
		# Those parts carry joint AO, zoom fill and the installation mask.
		if mat is ShaderMaterial and mat.shader==SITE:continue
		if mat is ShaderMaterial and mat.shader==ENAMEL and not mat.get_shader_parameter("fabricated"):
			mat.set_shader_parameter("depot_staff",union)
			if union:preload("res://src/union_mark.gd").issue(mat,job)
			if mat not in stamped and not union and job!="chief":
				_weather(mat,stop)
				stamped[mat]=true
			continue
		if mat is StandardMaterial3D:
			if not mat.vertex_color_use_as_albedo or mat.transparency or mat.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED:continue
		elif not mat is ShaderMaterial or mat.shader!=ENAMEL:continue
		var canvas:=node.name in ["Canvas","Patchwork","Wrap"] or node.name.begins_with("Felt")
		var code:=district+("Cloth" if canvas else "Plate")
		if code not in finishes:
			var steel:=ShaderMaterial.new()
			steel.shader=ENAMEL
			steel.set_shader_parameter("surface",TOOTH)
			steel.set_shader_parameter("fabricated",true)
			steel.set_shader_parameter("low",simple)
			steel.set_shader_parameter("depot_staff",union)
			steel.set_shader_parameter("textile",canvas)
			if union:preload("res://src/union_mark.gd").issue(steel,job)
			_weather(steel,district)
			finishes[code]=steel
		node.material_override=finishes[code]
