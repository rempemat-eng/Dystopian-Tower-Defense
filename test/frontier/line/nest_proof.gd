extends SceneTree
const Shift=preload("res://test/frontier/line/extra_runs.gd")
const App=preload("res://src/regional/line/linked.gd")
var folder:=""
var app:App

func photograph(file:String):
	await process_frame
	await RenderingServer.frame_post_draw
	app.overlay._process(0.)
	app.overlay.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var pic:=root.get_texture().get_image()
	print(file," W",app.game.wave," ",app.game.enemies.size()," vehicles")
	if pic.get_size()!=Vector2i(1920,1080) or pic.save_png(folder.path_join(file+".png"))!=OK:
		quit(1)

func _initialize():call_deferred("run")
func run():
	folder=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.unfocusable=true
	app=App.new()
	app.commission=Shift.assign_crew
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.overlay.set_process(false)
	app.cursor=Vector2(-999,-999)
	app.sound.mute(true)
	for i in 2:await process_frame
	root.size=Vector2i(1920,1080)
	await process_frame
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app._apply_graphics()
	app.profile.set_lesson_complete(1)
	app.new_run(false,[1,2,0])
	app.tutor.close()
	var g=app.game
	var d=Shift.cut(g,0)
	var cut_at:int=d.orders.find("j11")
	var remainder:PackedStringArray=d.orders.slice(cut_at)
	d.orders=d.orders.slice(0,cut_at)
	var next:=false
	var post:={}
	var framed:=false
	for wave in range(1,11):
		d.prepare()
		if not post and d.orders.is_empty() and remainder and g.scrap>=g.tower_spec("nest").cost:
			app.surveyor.goto(g.map.sites[11],1.65)
			for j in 14:app.surveyor.advance(.15)
			app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
			app.clock=d.elapsed
			app._process(0.)
			await photograph("Nest-Before")
			d.orders=remainder
			remainder=PackedStringArray()
			d.buy()
			app._process(0.)
			await photograph("Nest-After")
			next=true
		if not g.start_wave():break
		while g.phase=="wave" and d.clock<150:
			d.act()
			if not post:
				for t in g.towers:
					if t.type=="nest":
						post=t
						break
			g.step(.25)
			d.clock+=.25
			d.elapsed+=.25
			if post and not framed:
				app.surveyor.goto(g._point(post),1.65)
				for j in 14:app.surveyor.advance(.15)
				app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
				app.clock=d.elapsed
				app._process(0.)
				if not next:await photograph("Nest-After")
				next=true
				var occupied:=0
				for hand in post.get("chairs",[]):
					if hand.lock>=0:occupied+=1
				if occupied>=3 and post.level>=2:
					for hand in post.chairs:
						if hand.pulse*post.rate>.9:
							await photograph("Nest-Play")
							framed=true
							break
				if framed:
					app.sound._music.stop()
					quit()
					return
			g.events.clear()
	push_error("No separate simultaneous locks")
	quit(1)
