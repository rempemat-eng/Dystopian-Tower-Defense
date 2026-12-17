extends SceneTree
const Scene=preload("res://main.tscn")
const Profile=preload("res://src/profile.gd")
const Game=preload("res://src/game.gd")
var checks:=0
var errors:=0
var app
var dest:=""
var file:="user://dry-controls-%d.json"%OS.get_process_id()

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		push_error(why)
		errors+=1

func draw(name_ := ""):
	app.overlay.queue_redraw()
	for j in 2:await process_frame
	if dest!="" and name_!="":
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		check(img.get_size()==Vector2i(1920,1080),"Native frame")
		check(img.save_png(dest.path_join(name_+".png"))==OK,"Save "+name_)
	for id in app.overlay.controls:
		var area:Rect2=app.overlay.controls[id]
		check(area.has_area() and Rect2(0,0,1280,720).encloses(area) and app.overlay.hit(area.get_center())==id,"In reach "+id+" in "+app.modal)

func run():
	if OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		dest=OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(dest)
	app=Scene.instantiate()
	app.profile_path=file
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.cursor=Vector2(-100,-100)
	root.size=Vector2i(1920,1080)
	await draw()
	check(not app.prefs.dry_road and not app.overlay.controls.has("trial"),"Disabled on first launch")
	app.action("trial")
	app.new_run(false,[0,1,0,false,Game.Stock.defaults(0)],true)
	check(app.modal=="menu" and not app.DryTicket.active(app.game),"Can't start hidden trial")
	var original:=Game.new()
	original.wave=3
	check(app.profile.save_run(original),"Prior checkpoint")
	var hold:Dictionary=app.profile.checkpoint.duplicate(true)
	var day:Array=app.profile.shift(0).duplicate()
	app.action("settings")
	app.action("dry_road")
	check(Profile.new(file).prefs.dry_road,"Preference persists independently")
	await draw("Setting")
	app.action("resume")
	await draw("Title")
	app.action("trial")
	check(app.modal=="trial" and app.trial_ticket.available(),"Independent roster")
	var ticket=app.trial_ticket
	for scale in app.SCALES:
		app.prefs.scale=scale
		await draw("Register" if scale==100 else "")
		check(app.overlay.controls.has("depart"),"Can depart with default five")
		app.action("trial_crew_2")
		app.action("depart")
		check(app.modal=="trial" and ticket.order.size()==4,"Four cannot depart")
		app.action("trial_crew_6")
		app.action("trial_crew_8")
		check(ticket.order.size()==5 and ticket.order.back()=="flak","No sixth key")
		app.action("issue_reset")
	app.prefs.scale=100
	app.action("test2")
	app.action("trial_crew_4")
	app.action("trial_crew_7")
	app.action("depart")
	check(app.game.mode==2 and app.game.water==15 and "rack" in app.game.loadout and not app.lesson and app.modal=="","Actual trial order and mode")
	check(app.DryTicket.active(app.game) and app.profile.checkpoint==hold and not app.profile.save_run(app.game),"No trial checkpoint can replace campaign")
	app.overlay.snap_counters()
	for stop in 4:
		var stock=preload("res://src/game.gd").new(stop)
		check(not app.DryTicket.bespoke(stock.convoy.X),"Keep original final threat "+str(stop))
	for key in ["r","o","X"]:
		check(app.DryTicket.bespoke(app.game.convoy[key]),"Distinct trial portrait "+key)
	check("Field guide" not in app.overlay.help_hint(0,true),"Trial key legend")
	app.game.tractor={"damage":12,"tanks":1}
	check(app.overlay.arrival_load(app.game.convoy.X)==12 and "Takes 12" in app.overlay.vehicle_hint(app.game.convoy.keys().find("X")),"One detached tank changes both hints")
	app.game.tractor={}
	await draw("Order")
	app.action("help")
	await draw("Counters")
	for i in app.game.convoy.size():
		check(app.overlay.guide_behavior(i)!="" and "Toll collector" not in app.overlay.vehicle_hint(i),"Trial counters "+str(i))
	app.action("resume")
	app.action("launch")
	app._process(.10)
	app.action("pause")
	check(app.game.phase=="wave" and app.modal=="pause","Can pause the first trial")
	app.action("help")
	check(app.modal=="help" and not app.guide,"Trial-specific guide")
	app.action("resume")
	check(app.modal=="pause","Back to pause")
	app.action("restart")
	check(not app.modal and app.game.mode==2 and app.game.phase=="build" and "rack" in app.game.loadout,"Retry with no campaign confirmation")
	for phase in ["lost","won"]:
		app.game.phase=phase
		app.game.wave=10
		app.game.water=0 if phase=="lost" else 12
		app._close_shift()
		check(not app.game.run_summary().stars,"No trial stars")
		await draw()
		check(not app.profile.finish(app.game) and app.profile.total_stars()==0 and app.profile.checkpoint==hold,"No accidental trial awards on "+phase)
		app.action("restart")
	app.action("pause")
	app.action("settings")
	app.action("dry_road")
	app.action("resume")
	app.action("route")
	app.action("leave_now")
	check(app.modal=="menu" and not Profile.new(file).prefs.dry_road and app.profile.shift(0)==day,"Disable without losing old crew order")
	app.action("continue")
	check(not app.DryTicket.active(app.game) and app.game.wave==3 and app.game.convoy.r.type=="buggy","Return to intact live campaign")
	app.sound._music.stop()
	app.queue_free()
	await process_frame
	DirAccess.remove_absolute(file)
	print("Dry controls: ",checks," checks, ",errors," failed")
	quit(int(errors>0))
