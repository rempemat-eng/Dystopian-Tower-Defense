extends "res://test/fleet_proof.gd"
# godot --audio-driver Dummy -s test/glider_proof.gd -- /tmp/Glider.png
# Capture one Pass exposure at native 1920 x 1080 on Medium. Simulated
# route, real crew emplacement and trace, held at the instant of impact.
func run():
	var filename:=OS.get_cmdline_user_args()[0]
	app=Main.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	app.cursor=Vector2(-999,-999)
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	var g:Game=app.game
	g.wave=9
	var e:=g._make_enemy(g.convoy.k,g.convoy.k.hp)
	e.distance=.48*g.map.distances.back()
	g._position(e)
	var p:=Vector2(e.x,e.z)
	for i in 16:
		if g.build(p+Vector2(-4.4,.4*i-2.8),"repeater"):break
	if g.towers.is_empty():return fail("Missing Ratchet")
	g.phase="wave"
	var gun:Dictionary=g.towers[0]
	gun.angle=Vector2(gun.x,gun.z).angle_to_point(p)
	g._trace(gun,e,{},"",0.)
	e.hp-=10
	var fx:Dictionary=g.events.back()
	fx.age=.04
	fx.duration=.15
	app.effects.append(fx)
	app.surveyor.goto(p+Vector2(-2,-2.5),1.65)
	for n in 12:app.surveyor.advance(.15)
	app.rigs.set_view(1.65,app.surveyor.offset)
	for n in app.rigs.REST_FRAMES+1:app.rigs.sync(g,.86)
	for n in 3:
		app.effects_layer.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var q:=Road.screen(p)*1.5
	var rect:=Rect2i(Vector2i(q.round())-Vector2i(390,360),Vector2i(560,480))
	print("Proof ",p," ",q," ",rect," height ",app.rigs.instances[e.id].position.y)
	if not Rect2i(0,0,1920,1080).encloses(rect):return fail("Outside frame")
	var view:=root.get_texture().get_image()
	if view.get_size()!=Vector2i(1920,1080) or view.get_size()!=app.rigs.size:return fail("Resolution changed")
	if view.get_region(rect).save_png(filename)!=OK:return fail("Write failed")
	app.sound._music.stop()
	quit()
