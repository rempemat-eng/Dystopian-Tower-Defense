extends SceneTree
## Isolated review profile. Only the previous clear is staged to expose the
## return ticket. A real wave in each duty supplies the cab and the debit.
const Game=preload("res://src/game.gd")
const Map=Game.Map
const HUD=preload("res://src/hud.gd")
const SIZE=Vector2i(1920,1080)
var app
var out:String
var failed:=false

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func check(valid:bool,msg:String):
	if not valid:
		failed=true
		push_error(msg)

func snap(id:String):
	app.overlay.queue_redraw()
	app._process(0.)
	for j in 2:await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	check(frame.get_size()==SIZE and app.rigs.size==SIZE,"Native viewport")
	check(frame.save_png(out.path_join(id+".png"))==OK,"Capture "+id)
	if id.ends_with("-dispatch"):
		var ui=app.overlay
		var ink:=HUD.Reserve.ink(app.game.reserve_id)
		var cells:=0
		for key:String in ui.controls:
			if not key.begins_with("enemy"):continue
			var r:Rect2=ui.controls[key]
			var stamp:=r.position+Vector2(r.size.x*.50+3*ui.ui_zoom(),25*ui.ui_zoom())
			var px:=Vector2i(stamp*Vector2(frame.get_size())/Vector2(1280,720))
			var hits:=0
			for y in range(px.y-6,px.y+7):
				for x in range(px.x-5,px.x+6):
					var c:=frame.get_pixel(x,y)
					if absf(c.r-ink.r)+absf(c.g-ink.g)+absf(c.b-ink.b)<.06:hits+=1
			check(hits>=20,"Incoming %s mark uses %s ink at %s (%d pixels)"%[key,id,px,hits])
			cells+=1
		check(cells>0,"Vehicle preview visible in "+id)
	print("Photographed ",id)

func witness(kind:String):
	var g:Game=app.game
	var ui=app.overlay
	check(g.reserve_id==kind and ui._unit()==kind and kind in HUD.entry_goal(g),"Local unit %s, got %s, %s, %s"%[kind,g.reserve_id,ui._unit(),HUD.entry_goal(g)])
	for spec:Dictionary in g.convoy.values():
		check(kind in HUD.gate_terms(spec,g.water,kind),"Same ledger unit for every arrival")
	app.cursor=Vector2(-90,-90)
	await snap(kind+"-dispatch")
	var before:=g.water
	var following:=false
	var seen:=false
	for i in 3500:
		if g.phase=="build":app.action("launch")
		if g.phase!="wave":break
		if not following and g.enemies and g.map.distances.back()-g.enemies[0].distance<19.:
			app.surveyor.goto(g.map.DEPOT,app.surveyor.PLAY_ZOOM)
			following=true
		app._process(.12)
		ui._process(.12)
		if following and not seen and g.enemies and g.map.distances.back()-g.enemies[0].distance<5.:
			await snap(kind+"-approach")
			seen=true
		if g.water<before:break
	check(g.water<before and ui._lost==before-g.water,"The cab, gauge and ledger agree")
	app._process(.115)
	ui._process(.115)
	check(kind in ui.breach_receipt() and app.rigs.receiving.alarm.visible,"A raid has a receipt and a visible beacon")
	await snap(kind+"-draw")
	print(kind," ",ui.breach_receipt())

func run():
	out=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.sound.mute(true)
	root.size=SIZE
	app.prefs.graphics=1
	app.quality.configure(1,false)
	app._apply_graphics()
	app.profile.set_lesson_complete(0)
	app.new_run()
	app.overlay.snap_counters()
	await witness("water")
	app.action("pause")
	app.action("route")
	app.action("leave_now")
	var previous:=Game.new(3)
	previous.wave=10
	previous.phase="won"
	check(app.profile.finish(previous),"Existing Works clear")
	app.action("stop3")
	app.action("fuel")
	await snap("fuel-berth")
	app.action("depart")
	if app.modal=="confirm":app.action("replace")
	app.overlay.snap_counters()
	await witness("fuel")
	app.sound._music.stop()
	quit(int(failed))
