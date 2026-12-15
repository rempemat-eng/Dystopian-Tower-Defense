extends "res://src/main.gd"
## An isolated watch borrows the normal frame loop, camera, traffic and
## contacts. The original title and profile sit untouched behind it.
const Sheet=preload("res://src/benchmark_panel.gd")
const FILE:="user://Dustline-benchmark.txt"
const WINDOW:=60000000
const LEAD_IN:=15.
const WARM_FRAMES:=12
const FORMATION:=[
	["mortar",6,1],["flak",7,0],["rack",9,0],
	["standpipe",5,0],["repeater",3,1],["winch",8,0]]
enum Stage { LOAD, WARM, WATCH, DONE, ERROR }

class Meter:
	var start:int
	var previous:int
	var worst:=0
	var count:=0

	func _init(now:int):
		previous=now
		start=now

	func sample(now:int)->bool:
		if now<=previous:return false
		worst=maxi(worst,now-previous)
		previous=now
		count+=1
		return previous-start>=WINDOW

	func duration()->float:
		return (previous-start)*.000001

	func entry()->Dictionary:
		return {"frames":count,"seconds":duration(),"average":duration()*1000./maxi(count,1),
			"worst":worst*.001,"fps":count/maxf(duration(),.000001)}

var host
var before:Dictionary
var stage:=Stage.LOAD
var readings:Array[Dictionary]=[]
var meter:Meter
var paper:=""
var status:=""
var saved:=false
var rendered:=Vector2i.ZERO
var window_size:=Vector2i.ZERO
var warming:=0
var seconds:=0
var quitting:=false
var driver:=""

# Use the real Gate tug dispatch. A fixed opening balance pays for the
# issued crews. No bonus stock, changes to aggression or staged actors.
static func watch()->Game:
	var duty:=Game.new(3)
	duty.wave=10
	duty.scrap=2400
	for row in FORMATION:
		if not duty.build(duty.map.sites[row[1]],row[0]):return null
		for level in 2:
			if not duty.upgrade(duty.towers.size(),row[2]):return null
	for level in 2:
		if not duty.upgrade(1,0):return null
	if not duty.start_wave():return null
	duty.step(LEAD_IN)
	duty.events.clear()
	duty.sightings.clear()
	return duty

func open(title):
	name="Benchmark"
	host=title
	before={"mode":host.process_mode,"pitch":Map.pitch,"zoom":Map.magnification,"offset":Map.translation,
		"updates":host.title_scene.view.render_target_update_mode}
	host.process_mode=Node.PROCESS_MODE_DISABLED
	host.title_scene.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	host.hide()
	host.get_parent().add_child(self)

func _ready():
	profile_path=""
	profile=Profile.new("")
	stop=3
	prefs=profile.prefs
	prefs.muted=host.muted
	prefs.music=host.prefs.music
	prefs.effects=host.prefs.effects
	prefs.shadows=true
	prefs.scale=100
	record=profile.reserve_record(stop,"water")
	surveyor.tilt(0,true)
	surveyor.reset()
	quality.configure(0,false)
	window_size=get_window().size
	driver=RenderingServer.get_current_rendering_method().replace("gl_compatibility","Compatibility")
	overlay.free()
	overlay=Sheet.new()
	game=Game.new(stop)
	_mount_shift()
	_apply_settings(false)
	rendered=rigs.size

func _discover():
	# Never log sightings or progress from the fixed dispatch.
	game.sightings.clear()

func _start():
	var duty:=watch()
	if not duty:
		_interrupt("The fixed crew order could not be placed.")
		return
	game=duty
	quality.configure(readings.size(),false)
	_apply_graphics()
	modal=""
	kick_age=1.
	clock=LEAD_IN
	effects.clear()
	sound.reset_traffic()
	overlay.snap_counters()
	stage=Stage.WARM
	warming=WARM_FRAMES
	seconds=0
	meter=null
	super._process(0.)
	overlay.queue_redraw()

func _process(_delta):
	if quitting or stage in [Stage.DONE,Stage.ERROR]:return
	if window_size!=get_window().size:
		_interrupt("The window size changed. Run again at one resolution.")
		return
	if stage==Stage.LOAD:
		_start()
		return
	if stage==Stage.WARM:
		warming-=1
		super._process(0.)
		if warming<=0:
			stage=Stage.WATCH
			meter=Meter.new(Time.get_ticks_usec())
			overlay.queue_redraw()
		return
	_sample(Time.get_ticks_usec())

func _sample(now:int):
	# Sum present-to-present time including stalls. Only the warm frames
	# before the start mark and the rebuild between settings are omitted.
	var complete:=meter.sample(now)
	var elapsed:=minf(60.,meter.duration())
	var dt:=maxf(0.,LEAD_IN+elapsed-clock)
	# On slow hosts the game normally caps catch-up to 150 ms. Advance
	# the remaining ticks too so all three runs reach the same convoy.
	if dt>.15:
		game.step(dt-.15)
		clock+=dt-.15
	super._process(minf(.15,dt))
	if seconds!=floori(elapsed):
		seconds=floori(elapsed)
		overlay.queue_redraw()
	if game.phase!="wave":
		_interrupt("The fixed dispatch ended early.")
		return
	if not complete:return
	readings.append(meter.entry())
	if readings.size()==3:
		_finish()
	else:
		stage=Stage.LOAD
		overlay.queue_redraw()

func _freeze():
	sound.mute(true)
	# Retire all projected overlays together, including the flying scrap
	# child that draws above the Ledger even while simulation is stopped.
	for live in [navigation,ground,wind,effects_layer]:
		live.hide()
	rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	overlay.queue_redraw()

func _interrupt(reason:String):
	stage=Stage.ERROR
	status=reason
	_freeze()

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and stage in [Stage.LOAD,Stage.WARM,Stage.WATCH]:
		_interrupt("Dustline left the foreground. Keep it in front for the test.")

func report()->String:
	var lines:=PackedStringArray([
		"Dustline %s    /    Main 06 frame test"%ProjectSettings.get_setting("application/config/version",""),
		"%s  %s    /    %s    /    Godot %s"%[OS.get_name(),OS.get_version(),Engine.get_architecture_name(),Engine.get_version_info().string],
		"CPU  "+OS.get_processor_name(),
		"GPU  "+RenderingServer.get_video_adapter_name(),
		"%s  %s    /    window %d x %d    /    world %d x %d"%[driver,RenderingServer.get_current_rendering_driver_name(),window_size.x,window_size.y,rendered.x,rendered.y],
		"FPS cap %s    /    VSync %s    /    auto off    /    High shadows on"%[
			str(Engine.max_fps) if Engine.max_fps else "off",["off","on","adaptive","mailbox"][DisplayServer.window_get_vsync_mode()]],
		"Low Tide Works    /    wave 10    /    15 to 75 s    /    Standard tilt    /    Fit"])
	for i in readings.size():
		var row:=readings[i]
		lines.append("%s    %.2f ms average    %.2f ms worst    %.1f FPS    %d frames in %.3f s"%[
			quality.NAMES[i],row.average,row.worst,row.fps,row.frames,row.seconds])
	return "\n".join(lines)+"\n"

func _write()->bool:
	var folder:=DirAccess.open("user://")
	var file:=FILE.get_file()
	if not folder or folder.is_link(file) or folder.is_link(file+".tmp"):return false
	var out:=FileAccess.open(FILE+".tmp",FileAccess.WRITE)
	if not out:return false
	out.store_string(paper)
	out.flush()
	var ok:=out.get_error()==OK and out.get_position()==paper.to_utf8_buffer().size()
	out.close()
	return ok and folder.rename(file+".tmp",file)==OK

func _finish():
	_freeze()
	stage=Stage.DONE
	paper=report()
	saved=_write()
	status="Saved   /   "+FILE.get_file() if saved else "Could not save the file. Use Copy report."

func press(key:String):
	match key:
		"exit":
			if quitting:return
			quitting=true
			queue_free()
		"copy":
			if stage!=Stage.DONE:return
			DisplayServer.clipboard_set(paper)
			status="Report copied. Paste it into your reply."
		"file":
			if stage!=Stage.DONE or not saved:return
			if OS.shell_show_in_file_manager(ProjectSettings.globalize_path(FILE))!=OK:
				status="Could not show the file. Use Copy report."
	overlay.queue_redraw()

func _input(event):
	if quitting:return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:press("exit")
			KEY_ENTER,KEY_KP_ENTER:press("copy")
	if event is InputEventMouse:
		cursor=event.position
		if stage in [Stage.DONE,Stage.ERROR]:overlay.queue_redraw()
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			press(overlay.hit(cursor))
	if event is InputEventKey or event is InputEventMouseButton:get_viewport().set_input_as_handled()

func _exit_tree():
	if not before:return
	Map.pitch=before.pitch
	Map.magnification=before.zoom
	Map.translation=before.offset
	if is_instance_valid(host) and host.is_inside_tree() and host.title_scene:
		host.title_scene.view.render_target_update_mode=before.updates
		host.process_mode=before.mode
		host.show()
		host.overlay.queue_redraw()
