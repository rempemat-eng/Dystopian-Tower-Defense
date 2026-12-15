extends SceneTree
## Check the issued Ledger panels and take one native frame per supported
## UI scale. The optional contact sheets are half-size for comparison only.
## godot --headless -s test/ledger_proof.gd
## godot --audio-driver Dummy -s test/ledger_proof.gd -- /tmp/panels [Title Route Night …]
const Game:=preload("res://src/game.gd")
const Sheet:=preload("res://src/hud.gd")
var app
var ui
var render:=false
var checked:=0
var failed:=0
var page:=0
var dest:=""
var subset:=PackedStringArray()
var panel:Image
var cells:=[]
var start:=Time.get_ticks_msec()

# Observe real text calls after layout and before the renderer clips to
# a label width. The parent still records every original drawing command.
class Printer extends Sheet:
	var issues:={}
	var heading:=""
	var counts:=0
	func label(x,y,s,size,color=PAPER,width=-1,f=font):
		var text:=str(s)
		var w:=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var p:Vector2=_zone*Vector2(x+(width-w)*.5 if width>0 else x,y)
		var extent:=_zone.get_scale()*Vector2(w,size)
		if width>0 and w>width+1 or p.x< -1 or p.x+extent.x>1281 or p.y>721 or p.y-extent.y< -2:
			issues[text]="%s %d%% %dpx in %d at %s"%[heading,app.prefs.scale,w,width,p]
		counts+=1
		super.label(x,y,s,size,color,width,f)

func _initialize():
	call_deferred("run")

func check(success:bool,why:String):
	checked+=1
	if not success:
		failed+=1
		push_error(why)

func wanted(label:String)->bool:
	return subset.is_empty() or label in subset

func snap(label:String,modal:String):
	app.modal=modal
	if not wanted(label):return
	app._process(0.)
	if label=="Settings":
		# Simulate an almost full cache on screen entry. Its first few
		# plates must survive eviction while later rows are being drawn.
		ui._plates.clear()
		var held:Array[ArrayMesh]=[]
		for i in ui.PLATE_LIMIT-6:
			ui.plate_mesh(Rect2(-1000+i,-100,76,33),ui.WELL,4,held)
	if render:panel=Image.create(1920,360,false,Image.FORMAT_RGB8)
	for scale in app.SCALES:
		ui.heading=label
		app.prefs.scale=scale
		ui.snap_counters()
		ui.queue_redraw()
		app.navigation.refresh()
		app.navigation.queue_redraw()
		app.tutor.queue_redraw()
		if app.guide:app.guide.queue_redraw()
		if app.ending:app.ending.queue_redraw()
		await process_frame
		if render:await RenderingServer.frame_post_draw
		else:await process_frame
		var taken:=[]
		var controls:Dictionary=app.guide.controls if app.guide else ui.controls
		for key in controls:
			var r:Rect2=controls[key]
			var valid:=Rect2(0,0,1280,720).encloses(r)
			for prior in taken:
				if prior.intersects(r):valid=false
			taken.append(r)
			check(valid,"%s %s %d%% %s"%[label,key,scale,r])
		if render:
			var frame:=root.get_texture().get_image()
			frame.convert(Image.FORMAT_RGB8)
			check(frame.get_size()==Vector2i(1280,720),"Native capture size")
			check(frame.save_png(dest.path_join("%s_%d.png"%[label,scale]))==OK,"Write "+label)
			frame.resize(640,360,Image.INTERPOLATE_LANCZOS)
			panel.blit_rect(frame,Rect2i(0,0,640,360),Vector2i(app.SCALES.find(scale)*640,0))
		app.rigs.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if render:
		cells.append(panel)
		if cells.size()==3:sheet()
	for key in ui.issues:
		print("OVERFLOW ",key,"  ",ui.issues[key])
	check(ui.issues.is_empty(),"Text bounds on "+label)
	ui.issues.clear()
	print("Seen ",label," ",(Time.get_ticks_msec()-start)/1000)

func sheet():
	if not cells:return
	var page_image:=Image.create(1920,360*cells.size(),false,Image.FORMAT_RGB8)
	for index in cells.size():page_image.blit_rect(cells[index],Rect2i(0,0,1920,360),Vector2i(0,360*index))
	page+=1
	check(page_image.save_png(dest.path_join("Ledger%02d.png"%page))==OK,"Write comparisons")
	cells.clear()

func run():
	var args:=OS.get_cmdline_user_args()
	render=DisplayServer.get_name()!="headless" and not args.is_empty()
	if render:
		dest=ProjectSettings.globalize_path(args[0])
		if DirAccess.make_dir_recursive_absolute(dest)!=OK:
			push_error("Cannot create "+dest)
			quit(1)
			return
		subset=args.slice(1)
	app=preload("res://main.tscn").instantiate()
	app.overlay.free()
	ui=Printer.new()
	app.overlay=ui
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	if render:root.size=Vector2i(1280,720)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app._apply_graphics()
	app.cursor=Vector2(-555,-555)
	await process_frame
	await snap("Title","menu")
	app.prefs.dry_road=true
	await snap("TrialMenu","menu")
	app.prefs.dry_road=false
	for stop in Game.Map.MAPS.size():
		var cleared:=Game.new(stop)
		cleared.phase="won"
		app.profile.finish(cleared)
		app.profile.set_lesson_complete(stop)
	app.stop=3
	app.fitting=Game.CREW_VAN
	app.mode=2
	app.overtime=true
	await snap("Route","route")
	app.reserve_id="fuel"
	await snap("Berth","route")
	app.reserve_id="water"
	app.profile.choose_shift(3,1)
	await snap("Night","staff")
	await snap("Workshop","shop")
	app.new_run(false,[3,1,Game.CREW_VAN,false,app.profile.shift(3),true])
	app.game.wave=16
	await snap("Overtime","")
	await snap("Pause","pause")
	app.action("van")
	app.action("issue4")
	await snap("Transfer","relief")
	app.action("resume")
	await snap("Settings","settings")
	await snap("Ledger","ledger")
	app.modal="pause"
	if wanted("Guide0") or wanted("Guide1") or wanted("Guide2") or wanted("Guide3"):
		app.show_guide()
		for group in app.guide.pages:
			for key in group:app.profile.discover(key)
		app.close_guide()
		await process_frame
		app.show_guide()
		for group in app.guide.pages.size():
			app.guide.turn(group)
			app.guide.cycle(-1)
			await snap("Guide%d"%group,"help")
		app.close_guide()
	app.preview_game=app.game
	await snap("Confirm","confirm")
	app.preview_game=null
	app.selected=1
	await snap("Refit","")
	for stop in Game.Map.MAPS.size():
		if not wanted("Stop%d"%stop) and not (stop==3 and (wanted("Result") or wanted("Loss"))):continue
		app.new_run(false,[stop,0,0])
		app.game.wave=10
		await snap("Stop%d"%stop,"")
	app.new_run(false,[3,1,0])
	app.game.reserve_id="fuel"
	await snap("Diesel","")
	await snap("DieselPause","pause")
	app.game.phase="won"
	await snap("Result","won")
	app.game.phase="lost"
	app.game.water=0
	await snap("Loss","lost")
	app.show_ending()
	app.ending.set_process(false)
	for index in 4:
		app.ending.page=index
		app.ending.age=1.9
		await snap("Ending%d"%index,"lost")
	sheet()
	app.close_ending()
	check(ui.counts>0,"A requested panel was captured")
	print("Measured ",ui.counts," labels")
	app.sound._music.stop()
	app.queue_free()
	await process_frame
	print("Ledger audit: %d checks, %d failed"%[checked,failed])
	quit(int(failed>0))
