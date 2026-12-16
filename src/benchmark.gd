extends "res://src/main.gd"
## An isolated watch borrows the normal frame loop, camera, traffic and
## contacts. The original title and profile sit untouched behind it.
const Sheet=preload("res://src/benchmark_panel.gd")
const FILE:="user://Dustline-benchmark.txt"
const WINDOW:=60000000
# Offset by dispatch. The canal's first platoon has already cleared
# the transfer table at 15 s, so sample the heavier second group.
const LEAD_IN:=[15.,18.,24.,27.,25.5,30.,25.5,24.]
const WARM_FRAMES:=12
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Yard=preload("res://src/regional/yard.gd")
const Routes:=[preload("res://src/regional/canal/definition.gd"),preload("res://src/regional/mill/register.gd"),
	preload("res://src/regional/dock/definition.gd"),preload("res://src/regional/thaw/register.gd")]
const SLICE:=7500000 # Eight equal Play views per preset.
const Stats=preload("res://src/render_stats.gd")
enum Stage { LOAD, WARM, WATCH, DONE, ERROR }

class Meter:
	var start:int
	var previous:int
	var worst:=0
	var count:=0

	var periods:=PackedInt64Array()
	var limit:int

	func _init(now:int,window:=WINDOW):
		limit=window
		previous=now
		start=now

	func sample(now:int)->bool:
		if now<=previous:return false
		periods.append(now-previous)
		worst=maxi(worst,now-previous)
		previous=now
		count+=1
		return previous-start>=limit

	func duration()->float:
		return (previous-start)*.000001

	func entry()->Dictionary:
		var ranked:=periods.duplicate()
		ranked.sort()
		var n:=ceili(count/100.)
		var tail:=0
		for i in n:tail+=ranked[-i-1]
		return {"low":1000000.*n/maxi(1,tail),"slow_ms":.001*tail/maxi(1,n),"frames":count,"seconds":duration(),"average":duration()*1000./maxi(count,1),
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

var samples:Array[Dictionary]=[]
var combined:=Meter.new(0)
var site:=0
var roster:=""

func _create_rig()->RoadRenderer:
	return Yard.Stage.new()

# Use ordinary issued posts and deterministic wave ten traffic on each
# road. The temporary allowance never reaches a player profile.
static func watch(index:=3)->Game:
	var duty:Game=Game.new(index,1) if index<4 else Routes[index-4].make(1)
	var book:=Book.new(false)
	for i in index:book.results[Book.IDS[i]]={"Standard":Vector2i(1,1)}
	if not Commission.issue(duty,book,index):return null
	duty.wave=10
	duty.scrap=3500
	var jobs:Array=book.loadout(index)
	for i in duty.map.sites.size():
		if duty.towers.size()>=7:break
		for j in jobs.size():
			if duty.build(duty.map.sites[i],jobs[(i+j)%jobs.size()]):break
	for t in duty.towers:
		for level in 2:duty.upgrade(t.id,t.id%2)
	if duty.towers.size()<4 or not duty.start_wave():return null
	duty.step(LEAD_IN[index])
	duty.events.clear()
	duty.sightings.clear()
	return duty

func _advance_scene(dt:float):
	super._process(dt)
	if site>=4:
		rigs.scenery.sync_local(game,clock)
		if rigs.climate!="":Yard.Stage.Issue.furnish(rigs,game,quality.tier)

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
	site=samples.size()%Book.IDS.size()
	roster=Book.NAMES[site]
	var duty:=watch(site)
	if not duty:
		_interrupt("The fixed crew order could not be placed.")
		return
	game=duty
	stop=mini(site,3)
	reserve_id=game.reserve_id
	if site>=4:
		if rigs.receiving:rigs.receiving.free()
		rigs.stage_local(game)
	else:rigs.climate=""
	surveyor.reset()
	if site<4:surveyor.play_view(site,true)
	else:
		surveyor.goto(Vector2.ZERO,1.65)
		for i in 12:surveyor.advance(.15)
	rigs.play_offset=surveyor.offset
	rigs.set_view(surveyor.zoom,surveyor.offset)
	quality.configure(readings.size(),false)
	_apply_graphics()
	modal=""
	kick_age=1.
	clock=LEAD_IN[site]
	effects.clear()
	sound.reset_traffic()
	overlay.snap_counters()
	stage=Stage.WARM
	warming=WARM_FRAMES
	seconds=floori(site*7.5)
	meter=null
	_advance_scene(0.)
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
		_advance_scene(0.)
		if warming<=0:
			stage=Stage.WATCH
			meter=Meter.new(Time.get_ticks_usec(),SLICE)
			overlay.queue_redraw()
		return
	_sample(Time.get_ticks_usec())

func _sample(now:int):
	# Sum present-to-present time including stalls. Only the warm frames
	# before the start mark and the rebuild between settings are omitted.
	var complete:=meter.sample(now)
	var elapsed:=minf(SLICE*.000001,meter.duration())
	var dt:=maxf(0.,LEAD_IN[site]+elapsed-clock)
	# On slow hosts the game normally caps catch-up to 150 ms. Advance
	# the remaining ticks too so all three runs reach the same convoy.
	if dt>.15:
		game.step(dt-.15)
		clock+=dt-.15
	_advance_scene(minf(.15,dt))
	if seconds!=floori(site*7.5+elapsed):
		seconds=floori(site*7.5+elapsed)
		overlay.queue_redraw()
	if game.phase!="wave":
		_interrupt("The fixed dispatch ended early.")
		return
	if not complete:return
	var row:=meter.entry()
	row.stop=site
	row.tier=quality.tier
	row.stats=Stats.sample(rigs)
	samples.append(row)
	for us in meter.periods:combined.sample(combined.previous+us)
	if site==Book.IDS.size()-1:
		readings.append(combined.entry())
		combined=Meter.new(0)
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
		"Eight stops    /    wave 10    /    7.5 s per stop    /    Standard tilt    /    Play 165%"])
	for i in readings.size():
		var row:=readings[i]
		lines.append("%s    %.2f ms average    %.2f ms worst    %.1f FPS    %d frames in %.3f s"%[
			quality.NAMES[i],row.average,row.worst,row.fps,row.frames,row.seconds])
	lines.append("1% low FPS = reciprocal of mean slowest 1% of frame times, rounded up to whole frames.")
	lines.append("Preset | Stop | Start s | Average ms | 1% low FPS | Slowest 1% ms | Worst ms | Frames | Seconds | Calls | Primitives | Objects | Shadow lights | Atlas px | Particle slots | Video MiB")
	for row in samples:
		var r:Dictionary=row.stats
		lines.append("%s | %s | %.1f | %.3f | %.2f | %.3f | %.3f | %d | %.3f | %d | %d | %d | %d | %d | %d | %s"%[
			quality.NAMES[row.tier],Book.NAMES[row.stop],LEAD_IN[row.stop],row.average,row.low,row.slow_ms,row.worst,row.frames,row.seconds,
			r.calls,r.primitives,r.objects,r.sun_count,r.atlas,r.particle_slots,"%.1f"%(r.video/1048576.) if r.video else "unavailable"])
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
