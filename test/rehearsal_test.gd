extends SceneTree
## Full rehearsal from the title, including a real first convoy, practice
## tow and refit, both exits and a second host without a title viewport.
const Main=preload("res://src/main.gd")
const Replay=preload("res://src/rehearsal.gd")
const Map=Main.Map
const HD=Vector2i(1920,1080)
var failed:=0
var checks:=0
var host
var app
var ended:=0
var folder:=""

func _initialize():
	root.unfocusable=true
	if DisplayServer.get_name()!="headless":
		var args:=OS.get_cmdline_user_args()
		if args:
			folder=args[0]
			DirAccess.make_dir_recursive_absolute(folder)
	call_deferred("run")

func check(ok:bool,line:String)->bool:
	checks+=1
	if not ok:
		push_error(line)
		failed+=1
	return ok

func key(code:int):
	var input:=InputEventKey.new()
	input.keycode=code
	input.pressed=true
	app._input(input)

func tap(point:Vector2):
	var input:=InputEventMouseButton.new()
	input.position=point
	input.button_index=MOUSE_BUTTON_LEFT
	input.pressed=true
	app._input(input)
	input.pressed=false
	app._input(input)

func press(id:String):
	if check(id in app.overlay.controls,"Visible control "+id):
		tap(app.overlay.controls[id].get_center())

func draw(page:=""):
	app._process(0.)
	app.overlay.queue_redraw()
	await process_frame
	await process_frame
	if folder and page:
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		check(frame.get_size()==HD and app.rigs.size==HD and frame.save_png(folder.path_join(page+".png"))==OK,"Native "+page)
		print("Captured ",page)

func arrived():
	ended+=1

func snapshot()->int:
	return hash([host.profile.checkpoint,host.profile.total_stars(),host.profile.seen_intro,
		host.profile.lesson_complete(0),host.profile._met,host.prefs,Map.pitch,Map.magnification,Map.translation])

func enter()->bool:
	app=host
	await draw()
	press("training")
	for i in 2:await process_frame
	var desk=root.get_node_or_null("TrainingDesk")
	if not check(desk!=null and not host.can_process(),"Title opens training on its own"):return false
	check(desk.controls.has_all(["crews","spells","practice"]),"Title access to crews, spells and practice")
	desk._choose("spells")
	for i in 2:await process_frame
	check(desk.controls.has("spell/8") and not desk.overflow,"Spell training available from title")
	desk._choose("practice")
	var live=root.get_node_or_null("Rehearsal")
	if not check(live!=null and not host.can_process(),"Practice starts an isolated rehearsal"):return false
	app=live
	app.completed.connect(arrived)
	app.set_process(false)
	app.sound.mute(true)
	check(app.profile.path=="" and not app.has_save and app.profile!=host.profile,"No desk, discovery or checkpoint crossover")
	return true

func run():
	host=Main.new()
	host.profile_path=""
	root.add_child(host)
	host.set_process(false)
	host.sound.mute(true)
	host.prefs.muted=true
	host.prefs.graphics=2
	host.prefs.auto_graphics=false
	host.profile.save_run(host.game)
	host.profile.set_lesson_complete(0)
	host.prefs.dry_road=true
	if folder:root.size=HD
	app=host
	for size in ([100] if folder else [90,115,100]):
		host.prefs.scale=size
		await draw()
		var controls:Dictionary=host.overlay.controls
		for id in controls:
			if id!="training":check(not controls[id].intersects(controls.training),"Training clear of "+id)
		check("benchmark" not in controls and "continue" in controls and "trial" in controls,"All title actions")
	var baseline:=snapshot()
	if not await enter():quit(1);return
	await draw("01-Goal")
	check(app.lesson=="place" and app.game.tower_types().size()==4,"First issue")
	press("mortar")
	tap(Map.screen(Vector2.ZERO))
	await draw()
	check(app.lesson=="place" and app.game.towers.size()==1,"Refused asphalt")
	tap(Map.screen(app.tutor.first_site(app.game.map)))
	await draw("02-Inbound")
	check(app.lesson=="launch" and app.game.towers.size()==2,"A real purchase")
	press("launch")
	for i in 600:
		if app.game.phase!="wave":break
		app._process(.14)
	check(app.game.wave==2 and app.lesson=="forecast","Played through the first wave")
	await draw("03-Bowsers")
	key(KEY_SPACE)
	for i in 50:app._process(.1)
	check(app.lesson=="rescue","Actual Picker waits")
	await draw()
	press("spill")
	await draw("04-Release")
	tap(Map.screen(app.game.map.road[90]))
	check(app.game.charged and app.spilling and app.lesson=="rescue","A distant road point does not waste the practice spill")
	tap(app.tutor.aim)
	check(app.lesson=="take","Release the tow")
	tap(app.tutor.aim)
	for i in 14:app._process(.1)
	await draw()
	check(app.lesson=="inspect" and app.on_board(app.tutor.aim),"See the spare crew")
	tap(app.tutor.aim)
	await draw("05-First")
	for stage in [2,3]:
		check(not app.overlay.controls.has("alternate"),"No early branch")
		key(KEY_U)
		await draw("05-Refit" if stage==3 else "05-Second")
		check(app.lesson=="refit" and app.game.towers[0].stage==stage,"Shared upgrade")
	check(app.overlay.controls.has("alternate"),"Offer both paths after III")
	key(KEY_U)
	check(app.game.towers[0].stage==3,"U cannot choose a path for the player")
	press("upgrade")
	await draw("06-Sale")
	check(app.lesson=="trade" and app.game.towers[0].branch==0,"Refit took effect")
	press("sell")
	check(app.lesson=="paid" and app.game.towers.is_empty(),"Sold the copy")
	for i in 20:
		if app.closing:break
		app._process(.1)
	await process_frame
	await process_frame
	check(ended==1 and host.visible and host.can_process() and snapshot()==baseline,"Checkpoint and settings survive full training")
	if folder:
		print("Training views  /  ",checks," checks  /  ",failed," failed")
		quit(int(failed>0))
		return
	if not await enter():quit(1);return
	key(KEY_SPACE)
	check(app.lesson=="traffic","Can still skip mid-wave")
	key(KEY_P)
	await draw()
	press("skip_training")
	await process_frame
	await process_frame
	check(ended==2 and host.can_process() and snapshot()==baseline,"Paused skip exits, no save")
	var desk:=Node.new()
	root.add_child(desk)
	app=Replay.new()
	app.completed.connect(arrived)
	app.open(desk)
	await draw()
	tap(app.tutor.skip_rect().get_center())
	await process_frame
	await process_frame
	check(ended==3 and desk.can_process() and snapshot()==baseline,"Same control for a separate line desk")
	host.queue_free()
	desk.queue_free()
	await process_frame
	print("Title training  /  ",checks," checks  /  ",failed," failed")
	quit(int(failed>0))
