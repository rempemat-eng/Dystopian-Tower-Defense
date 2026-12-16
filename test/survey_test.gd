extends SceneTree
## Exercise the actual selection mesh, screen strokes and material switches.
const Survey=preload("res://src/survey.gd")
const Rigs=preload("res://src/rigs.gd")
const Game=preload("res://src/game.gd")
const Fx=preload("res://src/fx.gd")
var checks:=0
var failed:=0

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func _initialize():
	call_deferred("run")

func run():
	var car:={"id":5,"hp":100,"max_hp":100}
	check(not Survey.health_visible(car,-1,7),"Healthy traffic is quiet")
	check(Survey.health_visible(car,5,7) and Survey.health_visible(car,-1,5),"Hover or targeting shows a full gauge")
	car.hp=1
	check(Survey.health_visible(car,-1,-1),"Damage always qualifies")
	var seen:=[]
	for item in Game.PRIORITIES:
		var title:=Survey.stamp(item.to_upper())
		check(title.length()<=4 and title not in seen,"Distinct short stencil")
		seen.append(title)
	check(Survey.stamp("CUT CABLE")=="CUT CABLE","Specialist objective remains readable")
	var turn:=PackedVector2Array([Vector2.ZERO,Vector2(3,0),Vector2(3,0),Vector2(3,9)])
	var broken:=Survey.dash(turn,4.)
	check(broken==PackedVector2Array([Vector2.ZERO,Vector2(3,0),Vector2(3,0),Vector2(3,1),Vector2(3,5),Vector2(3,9)]),"Dash spacing survives a bend and a duplicated point")
	var game:=Game.new()
	var tower:Dictionary=game.towers[0]
	var rigs:=Rigs.new()
	root.add_child(rigs)
	rigs.sync(game,0.)
	var panel=preload("res://src/quarry_mesh.gd").new()
	panel.block(Vector3.ZERO,Vector3.ONE,.02,Color.TAN)
	var sample:=Node3D.new()
	sample.add_child(panel.finish("Patch"))
	preload("res://src/district_finish.gd").dress(sample,"nest","",true)
	var posed:=tower.duplicate(true)
	var area:=Vector2(tower.x,tower.z)
	for zoom in [1.,1.375,1.75,3.]:
		rigs.set_view(zoom,Vector2.ZERO)
		for safe in [false,true]:
			rigs.survey(tower,safe)
			var stencil:=rigs._survey
			check(stencil.visible and stencil.position.is_equal_approx(Vector3(area.x,.093,area.y)),"Centred in world space")
			check(not stencil.material_override.no_depth_test and stencil.cast_shadow==0,"The model obscures the paint")
			rigs.survey(tower,safe)
			check(stencil==rigs._survey,"Pause and pan reuse the mark")
			rigs.survey({},safe)
			check(not stencil.visible,"No idle collars")
		for tier in [0,1,2]:
			rigs.set_quality(tier)
			var site:=rigs.finish.site
			var paint:ShaderMaterial=rigs.instances[-tower.id].head.material_override
			check(site.get_shader_parameter("site") and site.get_shader_parameter("detail")==tier,"Site quality")
			check(paint.get_shader_parameter("detail")==tier and paint.get_shader_parameter("stock")==site.get_shader_parameter("stock"),"One stock texture, live preset switch")
			var plate=sample.get_child(0).material_override
			check(plate and plate.get_shader_parameter("low")==(tier==0) and plate.get_shader_parameter("surface")==site.get_shader_parameter("stock"),"Fabricated panel follows preset")
	check(tower==posed,"Art changes leave the defence untouched")
	for key in Game.TYPES:
		var rig:=rigs.spawn(key+"1")
		var joint:Dictionary=rig.get_node("Head").get_meta("assembly")
		check(rig.get_node("Head").position.is_equal_approx(joint.at),key+" uses its baked head joint")
		check(Fx._muzzle(key,1).is_equal_approx(Fx.Depots.origin(key,1,-1,0.)*Fx.Map.tower_scale()),key+" uses its surveyed rig scale")
		rig.free()
	sample.free()
	rigs.queue_free()
	await process_frame
	print("Survey: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
