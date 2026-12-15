extends "res://test/performance.gd"
## Capture a mid-wave receipt from the last signed build for visual QA.
## godot --audio-driver Dummy -s test/angle_proof.gd -- [--measure [--csv=/new/path.csv]] [0 1 2 3]
## Medium timings use the 1280 × 720 RC window. Stills use 1920 × 1080.
## Staged replay. Balance proof lives in matrix_test.gd.
const ROOT="res://review/angle/fixes/"
const ORDERS=[
	"w2 r4 v1 v3 u1 u3 v2 u2 r3 u4 u4 m9 u5 u5 w5 v6 u6 r14 u7",
	"w1 v1 u1 m2 u3 u3 x5 u4 u4 v2 u2 r14 u5 u5 p11 u6 u6 w3",
	"v1 u1 b3 u2 u2 m2 u3 u3 x5 v4 u4 n1 u5 u5 r4 v6",
	"m1 u1 u2 u2 u1 x2 v3 u3 r6 u4 u4 b7 u5 u5 a8 u6"
]
var bench:=false
var measure_lead:=0
var file:FileAccess

const RECORDS="res://review/v1.3/rc/"
const NAMES=["Pass","Cut","Exchange","Works"]
func snap(name):
	app.overlay.queue_redraw()
	app.overlay.snap_counters()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	assert(frame.get_size()==Vector2i(1920,1080))
	if frame.save_png(ROOT+name+".png")!=OK:error("Failed to save "+name)
	print(name," ",app.game.wave," ",app.game.enemies.size()," ",G.Map.magnification," ",app.game.water,"/",app.game.scrap)
func stage(stop):
	# Reissue the actual purchases using the RC's recorded wave-opening
	# receipts. Advance the live wave to its sampled tick in Frames.csv.
	var key=["Tow","Lift","Points","Lock"][stop]
	var d=D.new(ORDERS[stop],true)
	var g=Playback.new(stop,1)
	d.g=g
	var f=FileAccess.open(RECORDS+"Frames.csv",FileAccess.READ)
	if not f:
		error("Missing reference Frames.csv")
		return
	var at=0
	var w=0
	while not f.eof_reached():
		var a=f.get_csv_line()
		if a.size()>6 and a[1]==key:
			w=int(a[2])
			at=int(a[5])+180
			break
	f=FileAccess.open(RECORDS+"Balance.csv",FileAccess.READ)
	if not f or w<=0:
		error("Missing reference receipt for "+key)
		return
	while not f.eof_reached():
		var a=f.get_csv_line()
		if a.size()<20 or a[2]!="Standard" or a[3]!=key:continue
		g.wave=int(a[7])
		g.water=int(a[11])
		if g.wave>1:g.scrap=int(a[16])+int(a[19])-g.ledger.spent
		d.prepare()
		if g.ledger.spent!=int(a[19]) or g.scrap!=int(a[16]):
			error("Reference purchase mismatch for %s wave %d"%[key,g.wave])
			return
		if g.wave==w:break
		d.elapsed+=float(a[10])
		g.scrap=int(a[17])
		g._next_id+=g.dispatch().formation.length()
	g.events.clear()
	if g.wave!=w:
		error("Missing wave for "+key)
		return
	if not g.start_wave():
		error("Could not start "+key)
		return
	measure_lead=180 if bench else 0
	for j in maxi(0,(at-45-measure_lead)/15):advance(d,TICKS)
	g.ticks=maxi(0,(at-45-measure_lead)/15)*TICKS
	g.pilot=weakref(d)
	app.profile.set_lesson_complete(stop)
	app.new_run(false,[stop,1,0])
	app.game=g
	app.clock=d.elapsed
	app._process(0.)
	while g.ticks<at-measure_lead and g.phase=="wave":app._process(.05)
	if g.phase!="wave":
		error("Could not reach the sample window for "+key)
		return
	if bench:
		await measure_play(stop,g)
		return
	await snap(NAMES[stop]+"Play")
	app._overview()
	app._process(0.)
	await snap(NAMES[stop]+"Fit")

func measure_play(stop:int,g):
	var start_tick:int=g.ticks
	var f=app.diagnostics
	if not f.visible:f.toggle()
	for i in 10:await process_frame
	if app.rigs.size!=root.size or root.size!=Vector2i(1280,720):
		error("Expected native 1280 x 720")
		return
	var prev:int=f.previous
	var times:=[]
	for j in SAMPLES:
		app._process(.05)
		await process_frame
		var now:int=f.previous
		var dt:int=now-prev
		prev=now
		if dt<=0 or g.phase!="wave" or app.quality.tier!=1 or app.modal!="":
			error("Bad live frame "+str([stop,j,g.phase,dt]))
			return
		times.append(dt)
		file.store_csv_line(PackedStringArray([NAMES[stop],str(g.wave),str(g.ticks),str(g.enemies.size()),str(dt),
			str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))),
			str(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))]))
	file.flush()
	# Keep device queries outside the measured interval. The CLI wrapper
	# verifies a receipt for every stop before publishing any result.
	print("DUSTLINE_F3 ",JSON.stringify({
		"stop":NAMES[stop],"wave":g.wave,"start_tick":start_tick,"samples":times.size(),
		"os":OS.get_name(),"cpu":OS.get_processor_name(),"gpu":RenderingServer.get_video_adapter_name(),
		"renderer":RenderingServer.get_current_rendering_method(),
		"driver":RenderingServer.get_current_rendering_driver_name(),
		"engine":Engine.get_version_info().string,"cap":Engine.max_fps,"zoom":G.Map.magnification,
		"preset":app.quality.NAMES[app.quality.tier],"adaptive":app.quality.automatic,
		"window":[root.size.x,root.size.y],"world":[app.rigs.size.x,app.rigs.size.y]}))
	times.sort()
	print("FRAME ",NAMES[stop]," mean ",times.reduce(func(a,b):return a+b)/120000.,
		" median ",(times[59]+times[60])*.0005," p95 ",times[113]*.001," max ",times[119]*.001)
	f.toggle()

func run():
	var requested=Array(OS.get_cmdline_user_args())
	bench="--measure" in requested
	var csv:=ROOT+"Frames.csv"
	for arg:String in requested.duplicate():
		if bench and arg.begins_with("--csv=") and csv.begins_with("res://"):
			csv=arg.trim_prefix("--csv=")
			if not csv.is_absolute_path() or csv.contains("://") or not csv.ends_with(".csv") or FileAccess.file_exists(csv):
				error("Provide a new absolute .csv destination")
				quit(1)
				return
			requested.erase(arg)
		elif arg not in ["0","1","2","3","--measure"] or requested.count(arg)>1:
			error("Invalid or duplicate capture argument")
			quit(1)
			return
	if bench:
		requested.erase("--measure")
		file=FileAccess.open(csv,FileAccess.WRITE)
		if not file:
			error("Cannot write frame samples")
			quit(1)
			return
		file.store_line("stop,wave,tick,vehicles,frame_us,calls,primitives")

	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	if bench:app.set_process_input(false)
	for n in 2:await process_frame
	root.size=Vector2i(1280,720) if bench else Vector2i(1920,1080)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app._apply_graphics()
	app.cursor=Vector2(-999,-999)
	app.sound.mute(true)
	for j in 4:
		if requested.size() and str(j) not in requested:continue
		await stage(j)
	app.sound._music.stop()
	await create_timer(.12).timeout
	quit(int(failed))
