extends Node
## Uncapped High. Same real scene, camera, frame loop, simulation, sound and HUD.
## A and B start from the same GOOD checkpoint. A frame readback is performed
## only between samples, while simulation and rendering clocks are frozen.
const Gate=preload("res://test/season/gate.gd")
const Periods=preload("res://src/benchmark.gd").Meter
const Stats=preload("res://src/render_stats.gd")
const Snapshot=preload("res://src/wave_start.gd")
const MeshWork=preload("res://test/season/mesh_work.gd")
const SECONDS:=8.
var line
var samples:=[]
var loadout:=Gate.new()
var geometry:=MeshWork.new()
var failures:=0
var smoke:=false
var output:FileAccess

func _emit(label:String,row:Dictionary):
	var encoded:=label+" "+JSON.stringify(row)
	print(encoded)
	if output:
		output.store_line(encoded)
		output.flush()

func _fail(reason:String):
	push_error(reason)
	line.quit(1)

func _dispatch(wave:int,point:int)->bool:
	var g=line.g
	while g.phase=="build" and g.wave<=wave:
		loadout.prepare(g,false)
		line.gross=line.earned()
		if not g.start_wave():return false
		var sample:=0
		while g.phase=="wave" and sample<2200:
			if g.wave==wave and sample==point:
				line.board.snap_counters()
				line.show_step(0.)
				return true
			loadout.act(g,sample)
			for tick in 6:
				g.step(1./60.)
				line.elapsed+=1./60.
				if g.wave==wave and point-sample<=8:line.show_step(1./60.)
				else:g.events.clear()
				if g.phase!="wave":break
			sample+=1
			# Keep a real macOS window responsive through the 25-wave approach.
			if sample%300==0:await line.process_frame
	return false

func _image()->Image:
	await RenderingServer.frame_post_draw
	return line.root.get_texture().get_image()

func _compare()->bool:
	geometry.use_indexed(false)
	await line.process_frame
	var base:=await _image()
	geometry.use_indexed(true)
	await line.process_frame
	var opt:=await _image()
	geometry.use_indexed(false)
	if not base or not opt or base.get_size()!=opt.get_size():return false
	var unchanged:=base.get_data()==opt.get_data()
	var diff:=base.compute_image_metrics(opt,false) if not unchanged else {}
	_emit("MESH",{"site":line.g.map.id,"wave":line.g.wave,"batches":geometry.swaps.size(),
		"input":geometry.submitted,"indexed":geometry.colour_vertices,"shadow":geometry.shadow_vertices,
		"setup_ms":geometry.load_ms,"pixels_equal":unchanged,"delta":diff})
	return unchanged

func _watch(variant:String,seconds:float)->Dictionary:
	var size:Vector2i=line.rigs.size
	line.rigs.play_offset=line.lens.offset
	line.board.snap_counters()
	line.show_step(0.)
	for i in (3 if smoke else 12):await line.process_frame
	var calls:=0
	var peaks:=0
	var update_total:=0
	var over:=0
	line.measuring=true
	line.live=true
	var meter:=Periods.new(Time.get_ticks_usec(),roundi(seconds*1000000.))
	var done:=false
	while not done:
		await line.process_frame
		done=meter.sample(Time.get_ticks_usec(),line.update_us)
		update_total+=line.update_us
		if meter.periods[-1]>16667:over+=1
		calls+=line.g.enemies.size()
		peaks=maxi(peaks,line.g.enemies.size())
	line.live=false
	line.measuring=false
	var row:=meter.entry()
	var ranked:=meter.periods.duplicate()
	ranked.sort()
	var stats:=Stats.sample(line.rigs)
	row.merge({"site":line.g.map.id,"wave":line.g.wave,"variant":variant,
		"resolution":str(size),"p99_ms":ranked[ceili(.99*ranked.size())-1]*.001,
		"update_ms":.001*update_total/meter.count,"above_16_67":over,
		"traffic":float(calls)/meter.count,"peak":peaks,"render":stats,
		"valid":line.g.phase=="wave" and line.rigs.size==size and size==line.Frame.native_size(line.root.size) and line.preset==2 and not line.quality.automatic and line.rigs.sun.shadow_enabled and line.rigs.msaa_3d==Viewport.MSAA_4X and Engine.max_fps==0 and DisplayServer.window_get_vsync_mode()==DisplayServer.VSYNC_DISABLED})
	row.diagnostic_only=true
	row.observed60=row.valid and row.fps>=60. and not smoke
	_emit("HIGH",row)
	if not row.valid:failures+=1
	return row

func run(args:PackedStringArray):
	line=get_tree()
	if DisplayServer.get_name()=="headless":return _fail("This gate requires a real display.")
	smoke="smoke" in args
	output=FileAccess.open("user://field-"+str(line.g.map.id)+".jsonl",FileAccess.WRITE)
	if not output:return _fail("Cannot save frame timings")
	line.live=false
	line.prefs.auto_graphics=false
	line.quality.configure(2,false)
	line.prefs.shadows=true
	line._apply_preset()
	line.pace=1
	line.root.unfocusable=true
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await RenderingServer.frame_post_draw
	line._size()
	line.goto(Vector2.ZERO,1.65)
	_emit("HOST",{"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),
		"renderer":RenderingServer.get_current_rendering_method(),"version":Engine.get_version_info().string,
		"os":OS.get_name(),"debug":OS.is_debug_build(),"release":OS.has_feature("release"),
		"window":str(line.root.size),"world":str(line.rigs.size),"smoke":smoke,
		"size":str(line.rigs.size),"log":ProjectSettings.globalize_path(output.get_path())})
	geometry.prepare(line.rigs.scenery)
	loadout.plan=Gate.order(line.g,"good")
	var points:=[1] if smoke else [ceili(line.g.waves.size()/2.),line.g.waves.size()]
	var sample:=120 if smoke else 241
	for wave in points:
		if not await _dispatch(wave,sample):return _fail("Could not reach wave %d at %d tenths"%[wave,sample])
		var checkpoint:=Snapshot.new()
		checkpoint._copy(line.g)
		var mark:float=line.elapsed
		var bodies:Array=line.slips.duplicate(true)
		var visuals:=await _compare()
		var labels:=["stock","indexed"] if wave==points.front() else ["indexed","stock"]
		for label in labels:
			geometry.use_indexed(label=="indexed")
			var row:=await _watch(label,2. if smoke else SECONDS)
			row.pixels_equal=visuals
			samples.append(row)
			checkpoint._copy(line.g)
			# This is a read-only mid-wave checkpoint, not a player retry.
			# Restore every RefCounted traffic controller before switching meshes.
			for obj in checkpoint._pages:
				var props:Dictionary=checkpoint._pages[obj]
				for key in props:
					var old=props[key]
					obj.set(key,old.duplicate(true) if old is Array or old is Dictionary else old)
			line.elapsed=mark
			line.rigs._session=-1
			line.slips=bodies.duplicate(true)
			line.signals.reset()
			line.audio.reset_traffic()
			line.show_step(0.)
		geometry.use_indexed(false)
		# Resume the unmodified pilot through the remainder of this wave.
		var tick:=sample
		while line.g.phase=="wave" and tick<2200:
			loadout.act(line.g,tick)
			for sub in 6:
				line.g.step(1./60.)
				line.elapsed+=1./60.
				line.g.events.clear()
				if line.g.phase!="wave":break
			tick+=1
	line.quit(int(failures>0))
