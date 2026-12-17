extends SceneTree
## In-process keyboard, layout, profile and invalid-input coverage.
const Keys=preload("res://src/access/bindings.gd")
const Profile=preload("res://src/profile.gd")
var app
var page
var faults:=0
var total:=0
var photos:=false

func _initialize():
	call_deferred("run")

func check(ok:bool,context:String):
	total+=1
	if not ok:
		faults+=1
		push_error(context)

func update(photo:=""):
	page.queue_redraw()
	await process_frame
	await process_frame
	if photos and photo:
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		check(image.save_png("res://review/pass/2.0.0/Keyboard/"+photo+".png")==OK,"Save "+photo)

func press(code:int,physical:=false,ctrl:=false):
	var e:=InputEventKey.new()
	e.pressed=true
	e.ctrl_pressed=ctrl
	if physical:e.physical_keycode=code
	else:e.keycode=code
	app._input(e)

func choose(id:String):
	if not page.controls.has(id):
		check(false,"Missing button "+id)
		return
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=page.controls[id].get_center()
	e.pressed=true
	app._input(e)

func run():
	photos="photos" in OS.get_cmdline_user_args()
	for id in Keys.DEFAULT:
		var changes={id:KEY_W}
		for district in [false,true]:
			var expected=Keys.DISTRICT.get(id,Keys.DEFAULT[id]) if district else Keys.DEFAULT[id]
			check(Keys.road_code(changes,KEY_W,district)==expected,id+" remap")
			check(Keys.road_code(changes,Keys.DEFAULT[id],district)==KEY_NONE,id+" releases old hotkey")
			check(Keys.road_code({},Keys.DEFAULT[id],district)==expected,id+" baseline")
	check(Keys.clean({"speed":KEY_B}).is_empty(),"Duplicate save cannot claim an existing key")
	check(Keys.clean({"sell":KEY_ESCAPE}).is_empty(),"Esc stays reserved")
	check(Keys.clean({"help":"D"}).is_empty(),"Reject malformed preference")
	app=preload("res://main.tscn").instantiate()
	var filename="user://key-check-%d.json"%OS.get_process_id()
	app.profile_path=filename
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	page=app.overlay
	app.action("settings")
	# Retain a single frame of the actual title while checking the modal.
	if app.title_scene:
		app.title_scene.set_process(false)
		app.title_scene.view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await update()
	choose("keyboard")
	await update()
	var keyboard=page.keyboard
	check(keyboard.active,"Settings opens Keyboard")
	check(keyboard.ids.size()==Keys.DEFAULT.size()+2,"All controls focusable")
	for id in page.controls:
		for other in page.controls:
			if other==id:continue
			check(not page.controls[id].intersects(page.controls[other]),id+" overlaps "+other)
	press(KEY_TAB)
	press(KEY_ENTER)
	check(keyboard.pending=="launch","Enter edits the first key")
	press(KEY_ESCAPE)
	check(not keyboard.pending and keyboard.active,"Escape cancels capture")
	choose("bind/speed")
	press(KEY_B)
	check(keyboard.error and keyboard.pending=="speed","Duplicate rejected")
	await update("Conflict")
	press(KEY_F,false,true)
	check(keyboard.error and keyboard.pending=="speed","System chord reserved")
	press(KEY_W,true)
	check(app.prefs.bindings.get("speed",0)==KEY_W,"Mac physical event accepted")
	check(page.key_label("speed")=="W","HUD matches")
	var recalled=Profile.new(filename,"")
	check(recalled.prefs.bindings==app.prefs.bindings,"Reload custom assignment")
	await update("Keyboard")
	choose("keys_reset")
	press(KEY_ESCAPE)
	check(page.key_label("speed")=="W","Cancelled reset retained")
	choose("keys_reset")
	press(KEY_ENTER)
	check(app.prefs.bindings.is_empty() and Profile.new(filename,"").prefs.bindings.is_empty(),"Confirmed reset persists")
	press(KEY_ESCAPE)
	check(not keyboard.active and app.modal=="settings","Back returns to Settings")
	app.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(filename))
	print("Keyboard bindings    ",total," checks, ",faults," failures")
	quit(int(faults>0))
