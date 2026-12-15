extends SceneTree
## Headless checks cover map and resolution lifetime, particle limits and
## contact shadow pooling. With a display, compare a live and cached render
## of each board at every size, including the first frame after a switch.
const Rigs=preload("res://src/rigs.gd")
const Game=preload("res://src/game.gd")
const Quality=preload("res://src/quality.gd")
var rigs:Rigs
var checks:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(condition:bool,label:String):
	checks+=1
	if not condition:
		failed+=1
		push_error(label)

func _contacts():
	var g:=Game.new()
	rigs.sync(g,0.)
	var batch:=rigs.contacts.multimesh
	var initial:=batch.visible_instance_count
	var capacity:=batch.instance_count
	for i in capacity:
		g._make_enemy(Game.CONVOY.r,84)
	var crawler:=g._make_enemy(Game.CONVOY.c,100)
	crawler.burrowed=true
	rigs.sync(g,1.)
	check(batch.visible_instance_count==initial+capacity,"Grow on a long queue and exclude buried vehicles")
	crawler.burrowed=false
	rigs.sync(g,1.1)
	check(batch.visible_instance_count==initial+capacity+1,"Returning Auger regains contact")
	g.enemies.clear()
	rigs.sync(g,1.2)
	check(batch.visible_instance_count==initial,"Release all slots on departure")
	check(batch==rigs.contacts.multimesh and batch.instance_count>capacity,"Keep the grown buffer")

func _weather() -> int:
	var particles:=0
	var region:=rigs.scenery if rigs.scenery else rigs.pass_world
	for node in region.find_children("*","MultiMeshInstance3D",true,false):
		particles+=node.multimesh.visible_instance_count
	return particles

func _render(label:String):
	await RenderingServer.frame_post_draw
	var cached:=rigs.get_texture().get_image()
	var plate:=rigs.plate
	plate.hide()
	plate.source.show()
	await RenderingServer.frame_post_draw
	var reference:=rigs.get_texture().get_image()
	plate.source.hide()
	plate.show()
	var samples:=0
	var different:=0
	var lit:=0
	for y in range(2,reference.get_height(),6):
		for x in range(2,reference.get_width(),6):
			var a:=cached.get_pixel(x,y)
			var b:=reference.get_pixel(x,y)
			if b.v>.15:lit+=1
			if maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))>.10:different+=1
			samples+=1
	print(label," first-frame colour/depth deviations >10%: ",different,"/",samples)
	check(lit>samples*.24 and different<samples*.002,label+" retains live lighting and depth")

func run():
	rigs=Rigs.new()
	root.add_child(rigs)
	rigs.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	_contacts()
	rigs.sun.shadow_enabled=false
	for stop in Game.Map.MAPS.size():
		var g:=Game.new(stop)
		var previous:=0
		for tier in 3:
			var label:="stop %d %s"%[stop,Quality.NAMES[tier]]
			var old:=rigs.plate
			# Resize the physical window alongside the tier to exercise cache invalidation.
			rigs.size=Quality.native_size([Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)][tier])
			rigs.set_quality(tier)
			rigs.sync(g,1.25)
			var plate:=rigs.plate
			check(plate!=null and old!=plate and plate.resolution==rigs.size,label+" invalidates old cache")
			check(not plate.source.visible and plate.visible,label+" draws the terrain once")
			check(plate.source.get_parent()==(rigs.scenery if rigs.scenery else rigs.terrain),label+" uses current map")
			if stop==0:
				check(plate.source.find_child("MainMarker",true,false)!=null,label+" includes stationary roadside signs")
				for moving in [rigs.beam,rigs.rotor,rigs.buoy]:
					check(moving.is_visible_in_tree() and not plate.source.is_ancestor_of(moving),label+" moving gear stays live")
				var batches:=1+plate.source.find_children("*","MeshInstance3D",true,false).size()
				for capture in plate.get_children():
					check(capture.find_children("*","MeshInstance3D",true,false).size()==batches,label+" matches colour and depth batches")
			var particles:=_weather()
			check(particles>previous,label+" particle budget")
			previous=particles
			rigs.set_quality(tier)
			rigs.sync(g,1.5)
			check(rigs.plate==plate,label+" reuses capture across frames")
			if DisplayServer.get_name()!="headless":await _render(label)
		rigs.sun.shadow_enabled=true
		var terrain:=rigs.plate.source
		rigs.set_quality(2)
		check(not rigs.plate and terrain.visible,"Shadowed High always draws live geometry")
		rigs.sun.shadow_enabled=false
	print("World cache: ",checks," checks, ",failed," failed")
	quit(int(failed>0))
