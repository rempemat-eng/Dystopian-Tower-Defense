extends SceneTree
## Test the original vertices against the actual livery lookup. No labels or
## screen-space samples are necessary for this part of the fit-camera check.
const Rigs = preload("res://src/rigs.gd")
const Paint = preload("res://src/traffic_paint.gd")
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var checks := 0
var failed := 0
var rigs := Rigs.new()

func check(ok:bool,description:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(description)

func _initialize():
	call_deferred("run")

func coverage(key:String,model:String,branch:int):
	var body:=rigs.spawn(model,rigs.world,branch)
	rigs.finish.mount(body,key,branch>=0)
	var material:ShaderMaterial=rigs.finish.materials[key]
	var sample:Vector3=material.get_shader_parameter("sample_paint")
	var matches:=0
	for part:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if part.material_override!=material:
			var stock:=part.material_override as StandardMaterial3D
			check(stock!=null and (stock.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED or stock.transparency!=0),key+" preserves signals")
			continue
		var data:=part.mesh.surface_get_arrays(0)
		for color:Color in data[Mesh.ARRAY_COLOR]:
			var delta:=(Vector3(color.r,color.g,color.b)-sample).abs()
			if delta[delta.max_axis_index()]<.005:matches+=1
	check(matches>=3,model+" branch "+str(branch)+" has painted enamel")
	body.free()

func contact_profile():
	var data:=rigs.contacts.multimesh.mesh.surface_get_arrays(0)
	var levels:={}
	for i in data[Mesh.ARRAY_VERTEX].size():
		var r:float=data[Mesh.ARRAY_VERTEX][i].length()
		levels[roundi(r*100.)]=data[Mesh.ARRAY_COLOR][i].a
	var radii:=levels.keys()
	radii.sort()
	check(radii.size()>=3,"A distinct foot between the contact core and its fade")
	var previous:=1.
	for r in radii:
		check(levels[r]<previous,"Contact density falls outwards")
		previous=levels[r]
	check(levels[radii.front()]>.8 and previous==0.,"Firm contact fades to transparent at the edge")

# Compare the two enamel families under the same light and three baked
# sky values. A headless dummy rasteriser cannot measure fragment output.
func swatches():
	if DisplayServer.get_name()=="headless":return
	var view:=SubViewport.new()
	view.size=Vector2i(240,160)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.
	camera.environment=Environment.new()
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("ced6df")
	camera.environment.ambient_light_energy=.45
	view.add_child(camera)
	camera.position=Vector3.BACK*3.
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	sun.position=Vector3(-15,9,5)
	sun.look_at(Vector3.ZERO)
	var chips:=preload("res://src/props.gd").new()
	var tags:=PackedVector2Array()
	for row in 2:
		var y:=.5-float(row)
		for i in 3:
			var paint:=Color("ce4f33" if row==0 else "30756e").srgb_to_linear()
			paint.a=[.507,.754,1.][i]
			var x:=float(i)-1.
			chips.quad(Vector3(x-.45,y+.45,0.),Vector3(x+.45,y+.45,0.),Vector3(x+.45,y-.45,0.),Vector3(x-.45,y-.45,0.),paint)
			for corner in 6:tags.append(Vector2(3.,0.))
	var sample:=chips.mesh()
	var data:=sample.mesh.surface_get_arrays(0)
	data[Mesh.ARRAY_TEX_UV2]=tags
	sample.mesh=ArrayMesh.new()
	sample.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	view.add_child(sample)
	var mat:ShaderMaterial=rigs.finish.materials.pitch
	sample.material_override=mat
	for tier in [0,1,2]:
		rigs.finish.set_detail(tier)
		await RenderingServer.frame_post_draw
		var strip:=view.get_texture().get_image()
		var dark:=strip.get_pixel(40,40)
		var middle:=strip.get_pixel(120,40)
		var bright:=strip.get_pixel(200,40)
		check(dark.r<middle.r and middle.r<bright.r and bright.r>dark.r*2.,"Crew sky gradient on preset "+str(tier))
		check(bright.r>bright.g*2. and bright.r>.14,"Open enamel retains its colour on preset "+str(tier))
		var teal:=strip.get_pixel(200,120)
		var dim:=strip.get_pixel(40,120)
		check(teal.g>teal.r*2. and teal.b>teal.r*2.,"Open standpipe enamel stays cool on preset "+str(tier))
		check(dim.g<teal.g*.5 and dim.b<teal.b*.5,"Pipe recesses keep depth on preset "+str(tier))
	view.queue_free()

func run():
	root.add_child(rigs)
	for key in Paint.PAINT:
		if key in Game.TYPES:
			for level in [1,2,3]:
				for branch in (1 if level==1 else 2):
					coverage(key,key+str(level),branch)
		else:coverage(key,key,-1)
	check(rigs.finish.materials.size()==23,"One finish per machine type")
	contact_profile()
	await swatches()
	var fills:={}
	for stop in Map.MAPS.size():
		var game:=Game.new(stop)
		game._place(Vector2.ZERO,"repeater")
		var tower:Dictionary=game.towers.back()
		tower.level=3
		tower.branch=0
		var car:=game._make_enemy(Game.CONVOY.r,80)
		var next:=game._make_enemy(Game.CONVOY.r,80)
		rigs.sync(game,0.)
		rigs.sync(game,1.)
		var unit:Rigs.Rig=rigs.instances[-tower.id]
		var truck:Rigs.Rig=rigs.instances[car.id]
		var offset:=unit.shade.transform.origin-unit.position
		var horizontal:=Vector2(offset.x,offset.z)
		var source:=Vector2(rigs.sun.position.x,rigs.sun.position.z)
		check(horizontal.normalized().dot(source.normalized())<-.99 and horizontal.length()<.25,"Ground contact falls away from local sun on "+game.map.id)
		check(unit.head.material_override.get_shader_parameter("crew") and not truck.head.material_override.get_shader_parameter("crew"),"Only crews carry a sky bake")
		var finish:=truck.head.material_override as ShaderMaterial
		check(finish!=null and finish==rigs.instances[next.id].head.material_override,"Buggies share a finish")
		var portrait:=rigs.portraits.get_node("Buggy/Paint") as MeshInstance3D
		var study:=portrait.material_override as ShaderMaterial
		check(portrait.mesh==truck.head.mesh and study!=null and study!=finish and study.shader==finish.shader,"Same mesh and shader, isolated atlas material")
		check(study==rigs._portrait_paint.materials["buggy"] and not study.get_shader_parameter("crew") and study.get_shader_parameter("detail")==2,"Portrait stock remains independent of map and preset")
		var fill:=Paint.FILL[game.map.id] as Vector2
		fills[fill]=true
		check(finish.get_shader_parameter("exposure")==fill.y and unit.head.material_override.get_shader_parameter("exposure")==fill.x,"Map-specific value")
		var pose:=Map.actor(car)
		var size:=car.length as float
		rigs.preview("repeater",Vector2.ZERO,true)
		for zoom:float in [1.,1.375,1.75,3.,1.]:
			rigs.set_view(zoom,Vector2.ZERO)
			check(is_equal_approx(unit.scale.x,Map.tower_scale(zoom)) and unit.scale.is_equal_approx(rigs.ghost.scale),"Placed and preview scale together")
			var extent:=.0
			for v:Vector3 in unit.plinth.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				extent=maxf(extent,Vector2(v.x,v.z).length())
			check(unit.plinth.scale.x*unit.scale.x*extent<=Game.TOWER_SPACING*.5+.0001,"Clearance mid zoom")
			check(is_equal_approx(truck.scale.x,1.) and is_equal_approx(truck.scale.y,Map.vehicle_height(zoom)),"Keep bumper gap")
			check(finish.get_shader_parameter("fit")==Map.fit_boost(zoom),"Follow zoom without respawn")
		check(pose==Map.actor(car) and size==car.length,"Unchanged road pose")
		check(rigs.contacts.multimesh.visible_instance_count==rigs.instances.size(),"Live contact shadows on every board")
	check(fills.size()==4,"Four local values")
	check(is_equal_approx(Map.tower_scale(1.),1.12) and is_equal_approx(Map.tower_scale(1.65),1.12) and Map.tower_scale(2.5)==1.,"Keep readable scale until play zoom, taper through 250 percent")
	rigs.queue_free()
	await process_frame
	print("Traffic paint: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
