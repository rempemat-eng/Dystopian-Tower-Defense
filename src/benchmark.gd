extends "res://src/main.gd"
## An isolated watch borrows the normal frame loop, camera, traffic and
## contacts. The original title and profile sit untouched behind it.
const Sheet=preload("res://src/benchmark_panel.gd")
const FILE:="user://Dustline-benchmark.txt"
const FREE_FILE:="user://Dustline-benchmark-uncapped.txt"
const SLICE:=7_500_000
const WARM_FRAMES:=12
const Commission=preload("res://src/regional/line/commission.gd")
const Book=Commission.Book
const Yard=preload("res://src/regional/line/return_yard.gd")
const Routes:=[
	preload("res://src/regional/canal/definition.gd"),preload("res://src/regional/mill/register.gd"),
	preload("res://src/regional/dock/definition.gd"),preload("res://src/regional/thaw/register.gd"),
	preload("res://src/regional/siphon/register.gd"),preload("res://src/regional/draw/register.gd"),
	preload("res://src/regional/registry/register.gd"),preload("res://src/regional/ferry/register.gd"),
	preload("res://src/regional/beds/register.gd"),preload("res://src/regional/gallery/register.gd"),
	preload("res://src/regional/zero/register.gd"),preload("res://src/regional/taps/register.gd")]
# Peak convoy windows within each final wave. Sample the same stretch
# on every preset, including the clearing train and the Head of line.
const LEAD_IN:=[56.5,33.5,72.,49.,61.,45.5,66.5,60.,60.,50.,36.5,51.,41.5,40.,41.,55.]
const WINDOW:=SLICE*16
const DURATION:=WINDOW/1000000
const Stats=preload("res://src/render_stats.gd")
enum Stage { LOAD, WARM, WATCH, DONE, ERROR }

class Meter:
	var start:int
	var previous:int
	var worst:=0
	var count:=0
	var worst_at:=0
	var cost_at_worst:=0
	var peak_update:=0
	var peak_at:=0
	var over_budget:=0

	var periods:=PackedInt64Array()
	var limit:int

	func _init(now:int,window:=WINDOW):
		limit=window
		previous=now
		start=now

	func sample(now:int,update_us:=0)->bool:
		if now<=previous:return false
		var interval:=now-previous
		periods.append(interval)
		if interval>20000:over_budget+=1
		if interval>worst:
			worst=interval
			worst_at=previous-start
			cost_at_worst=update_us
		if update_us>peak_update:
			peak_update=update_us
			peak_at=previous-start
		previous=now
		count+=1
		return previous-start>=limit

	func duration()->float:
		return (previous-start)*.000001

	func entry()->Dictionary:
		var ranked:=periods.duplicate()
		ranked.sort()
		var middle:float=(ranked[count/2]+ranked[(count-1)/2])*.5 if count else 0.
		var hitches:=0
		while hitches<count and ranked[-1-hitches]>middle*3.:hitches+=1
		var n:=ceili(count/100.)
		var tail:=0
		for i in n:tail+=ranked[-i-1]
		return {"median":middle*.001,"hitches":hitches,"low":1000000.*n/maxi(1,tail),"slow_ms":.001*tail/maxi(1,n),"frames":count,"seconds":duration(),"average":duration()*1000./maxi(count,1),
			"worst":worst*.001,"worst_at":worst_at*.000001,"cost_at_worst":cost_at_worst*.001,
			"peak_update":peak_update*.001,"peak_at":peak_at*.000001,"over_budget":over_budget,"fps":count/maxf(duration(),.000001)}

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
var _checkpoints:={}
var _duty:Game
var _progress:=0.
var plant:=preload("res://src/regional/line/site_sound.gd").new()

func _create_rig()->RoadRenderer:
	return Yard.LocalStage.new()

# Seven legal sites per district, one for each default loadout slot
# plus a second Ratchet. Build through the same checks as the campaign.
const UPPER_PLACEMENTS:=[
	[0,7,1,4,3,6,10],
	[0,7,4,1,9,2,6],
	[0,1,5,4,6,7,2],
	[0,1,4,2,3,6,7],
	[0,1,2,7,10,3,4],
	[0,2,12,3,10,20,4],
	[0,1,3,6,2,4,8],
	[0,1,2,3,5,6,4]]

static func assemble(index:int)->Game:
	if index<0 or index>=Book.IDS.size():return null
	var mode:=Book.Shifts.mode(index,0)
	var duty:Game=Game.new(index,mode) if index<4 else Routes[index-4].make(mode)
	var book:=Book.new(false)
	for i in index:book.results[Book.IDS[i]]={}
	if not Commission.issue(duty,book,index):return null
	Book.Shifts.apply(duty,index,0)
	Commission.open_ground(duty)
	duty.scrap=3500
	var jobs:Array=book.loadout(index)
	if index>=8:
		var sites:Array=UPPER_PLACEMENTS[index-8]
		for i in sites.size():
			var job:String=jobs[i%jobs.size()]
			if not duty.build(duty.map.sites[sites[i]],job):return null
	else:
		for i in duty.map.sites.size():
			if duty.towers.size()>=7:break
			for j in jobs.size():
				if duty.build(duty.map.sites[i],jobs[(i+j)%jobs.size()]):break
	for t in duty.towers:
		for level in (1 if index==4 else 3):
			if not duty.upgrade(t.id,t.id%2):return null
	return duty

static func watch(index:=3)->Game:
	var duty:=assemble(index)
	if not duty:return null
	duty.wave=duty.waves.size()
	if duty.towers.size()<4 or not duty.start_wave():return null
	return duty

# Commission once in memory. Between presets restore the same local
# controllers and formations. Never serialize a checkpoint to the save file.
func _prepare()->Game:
	if not _duty:
		if _checkpoints.has(site):
			var page:Dictionary=_checkpoints[site]
			var state:Game=page.game
			if not page.snapshot.restore(state):
				_interrupt("Could not restore the benchmark convoy.")
				return null
			_duty=state
			_progress=LEAD_IN[site]
		else:
			_duty=watch(site)
			if not _duty:
				_interrupt("The fixed crew order could not be placed.")
				return null
			_progress=0.
			overlay.queue_redraw()
	# Keep Escape and window notifications alive during long dispatches.
	var until:=Time.get_ticks_usec()+40_000
	while _progress<LEAD_IN[site]:
		var advance:=minf(.5,LEAD_IN[site]-_progress)
		_duty.step(advance)
		_progress+=advance
		_duty.events.clear()
		_duty.sightings.clear()
		if _duty.phase!="wave":
			_interrupt("The fixed dispatch ended before the test.")
			return null
		if Time.get_ticks_usec()>=until:return null
	var ready_shift:=_duty
	_duty=null
	if readings.size()<2:
		var snapshot:=preload("res://src/wave_start.gd").new()
		snapshot.wave=ready_shift.wave
		snapshot._copy(ready_shift)
		_checkpoints[site]={"game":ready_shift,"snapshot":snapshot}
	else:_checkpoints.erase(site)
	return ready_shift

func _advance_scene(dt:float):
	super._process(dt)
	if site>=4:
		rigs.scenery.sync_local(game,clock)
		if rigs.climate!="":Yard.Stage.Issue.furnish(rigs,game,quality.tier)
		if site>=8:
			Yard.paint_fleet(rigs,game)
			for cue in plant.cues(game,clock):sound.play(cue)

var uncapped:=false
var _previous_update:=0
var _changed_limits:=false
var _observed_fps:=0
var _observed_sync:=DisplayServer.VSYNC_DISABLED

func output_file()->String:
	return FREE_FILE if uncapped else FILE

func _restore_limits():
	if not _changed_limits:return
	_changed_limits=false
	Engine.max_fps=before.fps
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_vsync_mode(before.vsync,before.window)

func open(title,free_run:=false):
	name="Benchmark"
	host=title
	uncapped=free_run
	var id:int=title.get_window().get_window_id()
	before={"fps":Engine.max_fps,"vsync":DisplayServer.window_get_vsync_mode(id),"window":id,"mode":host.process_mode,"pitch":Map.pitch,"zoom":Map.magnification,"offset":Map.translation,
		"updates":host.title_scene.view.render_target_update_mode}
	_changed_limits=true
	Engine.max_fps=0 if uncapped else 60
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if uncapped else DisplayServer.VSYNC_ENABLED,id)
	_observed_fps=Engine.max_fps
	_observed_sync=DisplayServer.window_get_vsync_mode(id)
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
	site=samples.size()%LEAD_IN.size()
	roster=Book.NAMES[site]
	var duty:=_prepare()
	if not duty:return
	# Release the previous rig's articulated haulers when leaving their road.
	# The campaign normally creates a new renderer on each regional transfer.
	# Our clips jump directly from wave to wave. There is no intervening
	# build frame in which the campaign normally empties its waiting bay.
	if is_instance_valid(rigs.waiting):rigs.waiting.free()
	rigs.waiting=null
	rigs.ticket=-1
	rigs.previous=-1
	if game.map.id in ["gallery","taps"]:rigs.hauls._init_stock(rigs.world,duty)
	game=duty
	if site>=8 and readings.is_empty():plant.fit(sound,game.map.id)
	effects_layer.set_stock(game.map.id,ink)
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
	# Begin the new score during setup, before the first warm frame. A
	# real-time fade can outlast twelve frames on an uncapped machine.
	if DisplayServer.get_name()!="headless":
		sound._music.stop()
		sound.sync_music("wave",false,game.map.id)
	effects.clear()
	sound.reset_traffic()
	overlay.snap_counters()
	stage=Stage.WARM
	warming=WARM_FRAMES
	seconds=floori(site*SLICE*.000001)
	meter=null
	_advance_scene(0.)
	# Keep only the active yard. Otherwise a 16-stop watch measures a
	# growing hidden collection of worlds absent from ordinary play.
	for key in rigs.backdrops.keys():
		if key==game.map.backdrop:continue
		rigs.backdrops[key].free()
		rigs.backdrops.erase(key)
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
			_previous_update=0
			meter=Meter.new(Time.get_ticks_usec(),SLICE)
			overlay.queue_redraw()
		return
	_sample(Time.get_ticks_usec())

func _sample(now:int):
	# Sum present-to-present time including stalls. Only the warm frames
	# before the start mark and the rebuild between settings are omitted.
	# Tag the elapsed interval with the work started on the previous
	# callback. Time on the CPU is distinct from rendering and presentation.
	var complete:=meter.sample(now,_previous_update)
	var start_us:=Time.get_ticks_usec()
	var elapsed:=minf(SLICE*.000001,meter.duration())
	var dt:=maxf(0.,LEAD_IN[site]+elapsed-clock)
	# On slow hosts the game normally caps catch-up to 150 ms. Advance
	# the remaining ticks too so all three runs reach the same convoy.
	if dt>.15:
		game.step(dt-.15)
		clock+=dt-.15
	_advance_scene(minf(.15,dt))
	if seconds!=floori(site*SLICE*.000001+elapsed):
		seconds=floori(site*SLICE*.000001+elapsed)
		overlay.queue_redraw()
	if game.phase!="wave":
		_interrupt("The fixed dispatch ended early.")
		return
	_previous_update=Time.get_ticks_usec()-start_us
	if not complete:return
	var row:=meter.entry()
	row.stop=site
	row.tier=quality.tier
	row.wave=game.wave
	row.stats=Stats.sample(rigs)
	samples.append(row)
	for us in meter.periods:combined.sample(combined.previous+us)
	if site==LEAD_IN.size()-1:
		readings.append(combined.entry())
		combined=Meter.new(0)
	if readings.size()==3:
		_finish()
	else:
		stage=Stage.LOAD
		overlay.queue_redraw()

func _freeze():
	_restore_limits()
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
		"Dustline %s    /    Regional Line frame test"%ProjectSettings.get_setting("application/config/version",""),
		"%s  %s    /    %s    /    Godot %s"%[OS.get_name(),OS.get_version(),Engine.get_architecture_name(),Engine.get_version_info().string],
		"CPU  "+OS.get_processor_name(),
		"GPU  "+RenderingServer.get_video_adapter_name(),
		"%s  %s    /    window %d x %d    /    world %d x %d"%[driver,RenderingServer.get_current_rendering_driver_name(),window_size.x,window_size.y,rendered.x,rendered.y],
		"FPS cap %s    /    VSync %s    /    auto off    /    High shadows on"%[
			str(_observed_fps) if _observed_fps else "off",["off","on","adaptive","mailbox"][_observed_sync]],
		"16 campaign finales    /    7.5 s per stop    /    Standard tilt    /    Play 165%",
		"At 60 FPS each frame has 16.67 ms. Lower frame times and higher FPS are better."])
	if uncapped:
		lines.append("Uncapped requested. Both FPS cap and VSync should read off.")
		if _observed_sync!=DisplayServer.VSYNC_DISABLED:lines.append("This display driver still reports VSync enabled.")
	for i in readings.size():
		var row:=readings[i]
		var busiest:Dictionary=samples[i*Book.IDS.size()]
		var stalls:=0
		for scene in samples:
			if scene.tier!=i:continue
			if scene.average>busiest.average:busiest=scene
			if scene.hitches:stalls+=1
		lines.append("%s    %.2f ms average    %.2f ms worst    %.1f FPS    %.1f FPS 1%% low    %d frames in %.3f s"%[
			quality.NAMES[i],row.average,row.worst,row.fps,row.low,row.frames,row.seconds])
		lines.append("  Slowest average at %s (%.1f FPS). Stops with spikes over three times their median frame time: %d."%[
			Book.NAMES[busiest.stop],busiest.fps,stalls])
	lines.append("1% low FPS = reciprocal of mean slowest 1% of frame times, rounded up to whole frames.")
	lines.append("Preset | Stop | Wave | Start s | FPS | Average ms | 1% low FPS | Slowest 1% ms | Worst ms | Frames | Seconds | Calls | Primitives | Objects | Shadow lights | Atlas px | Particle slots | Video MiB")
	for row in samples:
		var r:Dictionary=row.stats
		lines.append("%s | %s | %d | %.1f | %.2f | %.3f | %.2f | %.3f | %.3f | %d | %.3f | %d | %d | %d | %d | %d | %d | %s"%[
			quality.NAMES[row.tier],Book.NAMES[row.stop],row.wave,LEAD_IN[row.stop],row.fps,row.average,row.low,row.slow_ms,row.worst,row.frames,row.seconds,
			r.calls,r.primitives,r.objects,r.sun_count,r.atlas,r.particle_slots,"%.1f"%(r.video/1048576.) if r.video else "unavailable"])
	lines.append("Worst frames include rendering and presentation. Update is CPU time in the game callback. Times are seconds into the final wave.")
	lines.append("Preset | Stop | Median ms | Spikes over 3x median | Frames over 20 ms | Worst at s | Update then ms | Max update ms | Max update at s")
	for row in samples:
		lines.append("%s | %s | %.3f | %d | %d | %.3f | %.3f | %.3f | %.3f"%[quality.NAMES[row.tier],Book.NAMES[row.stop],
			row.median,row.hitches,row.over_budget,LEAD_IN[row.stop]+row.worst_at,row.cost_at_worst,row.peak_update,LEAD_IN[row.stop]+row.peak_at])
	return "\n".join(lines)+"\n"

func _write()->bool:
	var folder:=DirAccess.open("user://")
	var file:=output_file().get_file()
	if not folder or folder.is_link(file) or folder.is_link(file+".tmp"):return false
	var out:=FileAccess.open(output_file()+".tmp",FileAccess.WRITE)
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
	status="Saved   /   "+output_file().get_file() if saved else "Could not save the file. Use Copy report."

func press(key:String):
	match key:
		"exit":
			if quitting:return
			quitting=true
			_restore_limits()
			queue_free()
		"copy":
			if stage!=Stage.DONE:return
			DisplayServer.clipboard_set(paper)
			status="Report copied. Paste it into your reply."
		"file":
			if stage!=Stage.DONE or not saved:return
			if OS.shell_show_in_file_manager(ProjectSettings.globalize_path(output_file()))!=OK:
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
	_restore_limits()
	if not before:return
	Map.pitch=before.pitch
	Map.magnification=before.zoom
	Map.translation=before.offset
	if is_instance_valid(host) and host.is_inside_tree() and host.title_scene:
		host.title_scene.view.render_target_update_mode=before.updates
		host.process_mode=before.mode
		host.show()
		host.overlay.queue_redraw()
