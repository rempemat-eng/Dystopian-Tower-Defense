extends SceneTree
## The real-time renderer is covered separately by benchmark_proof.gd.
## Simulated samples here never create or replace the user's report.
const Watch=preload("res://src/benchmark.gd")
const Main=preload("res://src/main.gd")
const Map=preload("res://src/map.gd")

# Exercise the real last sample, completion and panel draw without ever
# replacing a player's benchmark file with synthetic timings.
class MemoryWatch extends Watch:
	var reports:=PackedStringArray()
	func _write()->bool:
		reports.append(paper)
		return true

var checks:=0
var errors:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,description:String):
	checks+=1
	if not ok:
		errors+=1
		push_error(description)

func measure():
	var spike:=Watch.Meter.new(200)
	spike.sample(20200,5150)
	spike.sample(62050,6401)
	spike.sample(70500,7310)
	var watch:=spike.entry()
	check(watch.over_budget==1 and is_equal_approx(watch.worst_at,.02) and is_equal_approx(watch.cost_at_worst,6.401),"Attach the preceding update to the first slow frame")
	check(is_equal_approx(watch.peak_update,7.31) and is_equal_approx(watch.peak_at,.06185),"Slowest update need not be the slowest frame")
	var distribution:=Watch.Meter.new(0)
	for i in 101:distribution.sample(distribution.previous+(30000 if i==0 else 10000))
	var tail:=distribution.entry()
	check(is_equal_approx(tail.low,50.) and is_equal_approx(tail.slow_ms,20.),"Mean of two slowest frames for 101 samples")
	var single:=Watch.Meter.new(0)
	for instant in [10000,20000,30000,60000,90001]:single.sample(instant)
	check(single.entry().median==10. and single.entry().hitches==1,"Only stalls over three times the median count as spikes")
	var m:=Watch.Meter.new(12_000,60_000_000)
	check(not m.sample(12_000) and m.count==0,"No zero-length interval")
	for t in [22_000,38_000,60_000,72_000]:m.sample(t)
	var e:=m.entry()
	check(is_equal_approx(e.low,1000./22.),"One worst interval for samples below 100")
	check(e.frames==4 and is_equal_approx(e.average,15.) and e.worst==22.,"Arithmetic interval mean and actual maximum")
	check(is_equal_approx(e.fps,4./.06),"Throughput is total frames divided by elapsed time")
	check(not m.sample(60_011_999),"Do not round 59.999999 seconds up")
	check(m.sample(60_016_000),"Keep the last whole interval")
	check(m.entry().worst>59000. and m.count==6,"Never trim a long frame")

func files()->Array:
	var hashes:=[]
	for path:String in [Watch.Profile.PATH,Watch.Profile.ORIGINAL,Watch.Book.FILE,Watch.Book.PRIOR,Watch.Book.TWELVE,Watch.Book.ORIGINAL,Watch.Book.LEGACY,Watch.FILE,Watch.FREE_FILE]:
		hashes.append(FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "")
	return hashes

func key(target,code:int):
	var ev:=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	target._input(ev)

func prepare(worker):
	for i in 201:
		if worker.stage!=worker.Stage.LOAD:return
		worker._process(.1)
	check(false,"The scene should have reached the warm-up")

func run():
	measure()
	check(Watch.Book.IDS.size()==16 and Watch.Routes.size()+4==16 and Watch.LEAD_IN.size()==16,"Every calibration position has a scene")
	check(Watch.LEAD_IN.size()*Watch.SLICE==Watch.WINDOW,"Two minutes per preset")
	check(Watch.watch(Watch.LEAD_IN.size())==null and Watch.watch(-1)==null,"No invalid calibration routes")
	var previous:=files()
	var title:=Main.new()
	title.profile_path=""
	root.add_child(title)
	title.set_tilt(2,true)
	title.prefs.graphics=1
	title.prefs.auto_graphics=true
	title.quality.configure(1,true)
	title._apply_graphics()
	title.profile.save_run(title.game)
	title.prefs.dry_road=true
	var data:=hash([title.profile.checkpoint,title.prefs])
	var pitch:=Map.pitch
	for size in [90,115,100]:
		title.prefs.scale=size
		for i in 3:await process_frame
		var controls:=title.overlay.controls
		check(not controls.has("benchmark") and controls.has("continue") and controls.has("trial"),"Keep the title clear")
		title.action("settings")
		for i in 3:await process_frame
		controls=title.overlay.controls
		check(controls.has("benchmark") and controls.has("uncapped"),"Run benchmark from title settings")
		if not controls.has("benchmark"):
			quit(1)
			return
		for id in controls:
			if id!="uncapped":check(not controls.uncapped.intersects(controls[id]),"Uncapped button separate from "+str(id))
			if id!="benchmark":check(not controls.benchmark.intersects(controls[id]),"No overlap with "+str(id))
		check(Rect2(0,0,1280,720).encloses(controls.benchmark),"Within the title at every scale")
		if size!=100:
			title.action("resume")
			for i in 3:await process_frame
	var down:=InputEventMouseButton.new()
	down.pressed=true
	down.button_index=MOUSE_BUTTON_LEFT
	down.position=title.overlay.controls.benchmark.get_center()
	title._input(down)
	var b=root.get_node_or_null("Benchmark")
	check(b!=null and not title.can_process() and not title.visible,"One title click mounts an isolated worker")
	if not b:
		quit(1)
		return
	title.action("benchmark")
	check(root.get_child_count()==2 or root.get_child_count()==3,"No duplicated dispatch on double click")
	b.set_process(false)
	check(b.profile.path=="" and b.profile!=title.profile,"No checkpoint target")
	check(Map.pitch==Map.PITCH and Map.magnification==1.,"Fixed Standard Fit")
	prepare(b)
	for i in b.WARM_FRAMES:b._process(.1)
	b._sample(b.meter.start+Watch.SLICE+1000)
	check(b.samples.size()==1 and b.stage==b.Stage.LOAD,"First stop reached the next load")
	b._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(b.stage==b.Stage.ERROR and not b.saved and previous==files(),"Interrupted tests never publish a partial file")
	key(b,KEY_ESCAPE)
	for i in 3:await process_frame
	check(title.can_process() and title.visible,"Return to title after an interrupted watch")
	b=MemoryWatch.new()
	b.open(title)
	b.set_process(false)
	var first:=[]
	var last:=[]
	for n in 48:
		var tier:=floori(n/16.)
		var site:=n%16
		prepare(b)
		await process_frame
		var g=b.game
		print("Entering ",n," ",g.map.id," vehicles ",g.enemies.size()," posts ",g.towers.size())
		check(b.stage==b.Stage.WARM and not b.meter,"Construction and lead-in do not count")
		if b.stage!=b.Stage.WARM:break
		check(g.map.id==Watch.Book.IDS[site] and g.wave==Watch.Book.Shifts.count(site,0) and g.line_contract==0 and g.phase=="wave" and g.towers.size()>=4,"Real final shift with a full defence")
		check(is_equal_approx(Map.magnification,1.65),"Play framing")
		if site>=8:
			check(b.rigs is Watch.Yard.LocalStage,"Current regional campaign renderer")
			for job in Watch.Book.DEFAULTS[site]:
				check(g.towers.any(func(t):return t.type==job),"Show "+g.map.id+" crew "+str(job))
			check(not b.rigs.hauls.fleet or site in [13,15],"No trucks from a previous stop")
		check(not is_instance_valid(b.rigs.waiting) or b.rigs.manifest==g.get_instance_id(),"No parked cab from a previous campaign")
		check(b.rigs.backdrops.size()<=1,"No hidden stop left in the video memory sample")
		check(g.enemies.size()>=6,"Already busy at first measured frame")
		var fleet=[g.water,g.scrap,g._cursor,hash(g.enemies.map(func(c):return [c.id,c.type,c.distance]))]
		if tier==0:first.append(fleet)
		check(fleet==first[site],"Same convoy and locations at each start")
		check(b.quality.tier==tier and not b.quality.automatic and b.rigs._quality==tier,"Pinned preset")
		check(b.rigs.sun.shadow_enabled==(tier==2),"High includes cast shadows")
		for i in b.WARM_FRAMES:b._process(.1)
		check(b.stage==b.Stage.WATCH and b.meter.count==0,"First timestamp after warmup")
		var start:int=b.meter.start
		b._sample(start+10_000)
		b._sample(start+600_000)
		check(is_equal_approx(b.clock,b.LEAD_IN[site]+.6) and b.meter.count==2,"A slow frame advances its full wall time")
		check(b.meter.entry().worst==590.,"Worst frame is not simulation-clamped")
		b._sample(start+Watch.SLICE+1000)
		check(g.phase=="wave" and g.enemies.size()>=4,"Traffic until the last sample")
		var end_state=[g.water,g.scrap,g._cursor,hash(g.enemies.map(func(c):return [c.id,c.type,c.distance]))]
		if tier==0:last.append(end_state)
		check(end_state==last[site],"Restored dispatch produces identical results for "+g.map.id)
		if n<47:
			check(b.stage==b.Stage.LOAD and b.samples.size()==n+1,"Automatic transition")
			check(b.reports.is_empty(),"No incomplete report")
		else:
			check(b.stage==b.Stage.DONE and b.readings.size()==3 and b.samples.size()==48,"Complete all presets before drawing results")
			check(b._checkpoints.is_empty(),"No retained convoy checkpoints")
			var report:String=b.paper
			check(report.count(" | ")>48*20 and "16 campaign finales" in report and "Spikes over 3x median" in report,"Full timing and spike report")
			check(b.saved and b.reports.size()==1 and b.reports[0]==report,"Submit exactly one complete report")
			for term in ["Low ","Medium ","High ","average","worst","1% low FPS","Compatibility" if DisplayServer.get_name()!="headless" else "window","world"]+Watch.Book.NAMES.slice(0,Watch.LEAD_IN.size()):
				check(term in report,"Report includes "+term)
			for unmeasured in Watch.Book.NAMES.slice(Watch.LEAD_IN.size()):
				check(unmeasured not in report,"No invented scene in results for "+unmeasured)
	check(not b.effects_layer.visible and not b.wind.visible and not b.ground.visible and not b.navigation.visible,"No flying receipts, markers or navigation over the frozen panel")
	b._process(1.)
	for i in 2:await process_frame
	check(b.overlay.controls.has_all(["copy","file","exit"]),"Finished panel draws all result actions")
	check(not b.effects_layer.flights.is_visible_in_tree() and not b.navigation.visible,"A completed report stays above traffic and flying scrap")
	key(b,KEY_ESCAPE)
	for i in 3:await process_frame
	check(title.can_process() and title.visible and title.modal=="menu","Escape restores the title")
	check(title.quality.tier==1 and title.quality.automatic and pitch==Map.pitch,"Restore camera and quality")
	check(data==hash([title.profile.checkpoint,title.prefs]) and previous==files(),"Progress and saved files unchanged")
	title.action("benchmark")
	b=root.get_node_or_null("Benchmark")
	check(b!=null and b.stage==b.Stage.LOAD and b.readings.is_empty(),"A second title run starts with clean timers")
	if b:
		b.set_process(false)
		b._process(.1)
		check(b.navigation.visible and b.effects_layer.visible and b.effects_layer.flights.is_visible_in_tree(),"No hidden layers leak into another run")
		key(b,KEY_ESCAPE)
		for i in 3:await process_frame
	var prior:=Engine.max_fps
	var sync:=DisplayServer.window_get_vsync_mode()
	for abort in [true,false]:
		title.action("settings")
		title.action("uncapped")
		b=root.get_node_or_null("Benchmark")
		check(b!=null and b.uncapped and Engine.max_fps==0 and b.output_file()!=Watch.FILE,"Uncapped run owns its limits and output")
		if b:
			b.set_process(false)
			check("FPS cap off" in b.report() and "Uncapped requested" in b.report(),"Report uses observed run settings")
			if abort:b._interrupt("test interruption")
			else:key(b,KEY_ESCAPE)
			check(Engine.max_fps==prior and DisplayServer.window_get_vsync_mode()==sync,"All exits immediately restore presentation limits")
			if abort:key(b,KEY_ESCAPE)
			for i in 3:await process_frame
	check(previous==files(),"Cancelled jobs did not overwrite either report")
	title.queue_free()
	await process_frame
	print("Benchmark: %d checks, %d failed"%[checks,errors])
	quit(1 if errors else 0)
