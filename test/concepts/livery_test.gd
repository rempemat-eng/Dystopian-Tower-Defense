extends SceneTree
## Exercise the isolated preview shader on all jobs, including the fabricated
## silhouettes. Verify the moving donors and the main game keep their materials.
const Stock=preload("res://src/regional/line/portrait_stock.gd")
const Light=preload("res://test/concepts/field_light.gd")
const Finish=preload("res://src/district_finish.gd")
const Season=preload("res://src/regional/regions/issue.gd")
var checks:=0
var errors:=0

func verify(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		errors+=1

func _initialize():
	var stock:=Stock.new()
	var control=stock.rolling("hauler","deadwater")
	var decks:={}
	var plates:={}
	for at in range(9,17):
		for key in ["hauler","scrapper","bike","breaker","chief"]:
			var rig=stock.rolling(key,"deadwater")
			var moving:ShaderMaterial=rig.beds[0].enamel
			var original:=moving.shader
			if at in [12,14] and key in ["hauler","scrapper","bike"]:
				verify(Season.fit(rig,"coast" if at==12 else "snow"),key+" fittings")
			var donor:Mesh=rig.beds[0].paint.mesh
			var hub=moving.get_shader_parameter("shell_center")
			Light.finish(rig,at,key)
			var code:="%d %s "%[at,key]
			verify(rig.beds[0].paint.mesh==donor,code+"changed geometry")
			verify(rig.beds[0].paint.material_override==moving,code+"disconnected damage")
			if key=="chief":
				verify(moving.shader==original,"Officer finish changed")
			else:
				verify(moving.shader==Light.workshop and moving.get_shader_parameter("field_shop")==at,code+"wrong paint")
				verify(moving.get_shader_parameter("surface")==Finish.TOOTH,code+"missing texture")
				verify(moving.get_shader_parameter("shell_center")==hub,code+"damage coordinates")
				rig.beds[0].finish(2,.4,.66)
				verify(moving.get_shader_parameter("damage")>.5,code+"lost damage")
				decks[moving.get_shader_parameter("shop_blue")]=true
				plates[moving.get_shader_parameter("shop_red")]=true
			rig.free()
	verify(decks.size()==8 and plates.size()==8,"Eight paint and marking recipes")
	for key in Light.DRAW:
		var model=load("res://test/concepts/"+key+".gd")
		if model.KIND!="vehicle":continue
		var actor=model.new()
		var at:int=Light.DRAW[key]
		Light.finish(actor,at,key)
		var bodies:=0
		for node:MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
			var mat:=node.material_override as ShaderMaterial
			if not mat or mat.shader!=Light.workshop:continue
			bodies+=1
			verify(mat.get_shader_parameter("field_shop")==at,key+" district")
		verify(bodies>0,key+" missing model finish")
		actor.free()
	verify(control.bed.enamel.shader==Finish.ENAMEL,"Shared campaign finish changed")
	control.free()
	print("Return line liveries / %d checks, %d failed"%[checks,errors])
	quit(int(errors!=0))
