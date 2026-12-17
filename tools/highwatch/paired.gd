extends SceneTree
## Same window and clock for campaign controls and new sites. Measure both
## scenes, retaining every interval, including transitions and bad frames.
const Probe=preload("res://tools/highwatch/probe.gd")

func _initialize():
	var test:=Paired.new()
	root.add_child.call_deferred(test)
	test.run.call_deferred()

class Paired extends Probe.Sampler:
	var post_usec:=0
	var pre_usec:=0
	var resumed:=0
	var approach:=[]
	var types:={}

	# Present every previously skipped frame from 23.3 to 24.1 s. Keep
	# the same 48 simulation ticks and the same reference commands. A seek
	# that only draws its last tick misses short-lived work like a shot,
	# a hit or a wheel spray. Record the entire fixed-step approach as a
	# separate diagnostic. Timed play below still uses the real clock.
	func approach_step(dt:float):
		var begin:=Time.get_ticks_usec()
		advance_scene(dt)
		var update:=Time.get_ticks_usec()-begin
		var arrivals:=[]
		for e in g.enemies:
			if not types.has(e.type):arrivals.append(e.type)
			types[e.type]=true
		await tree.process_frame
		var end:=Time.get_ticks_usec()
		approach.append([end-begin,update,pre_usec-begin,post_usec-pre_usec,end-post_usec,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			g.enemies.size(),arrivals,Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])

	# The fast-forward runner used to render no earlier waves before either
	# scene. Draw the live roster and changing traffic once in each previous
	# wave, and every second of the lead-in, keeping the same clock, cuts
	# and camera. Use identical sampling for controls and candidates.
	func render_approach(wave:int,tick:int)->bool:
		return tick==150 if wave!=shot.wave else tick%10==0 and tick<shot.start-8

	func driver(world):
		# Keep the original purchase queue when advancing between windows.
		if pilot!=null:return pilot
		return super.driver(world)

	func find_peak()->bool:
		RenderingServer.frame_pre_draw.connect(func():pre_usec=Time.get_ticks_usec())
		RenderingServer.frame_post_draw.connect(func():post_usec=Time.get_ticks_usec())
		shot={"wave":ceili(g.waves.size()*.5),"start":241,"seconds":8.,"centre":Vector2.ZERO}
		return true

	func timing():
		if approach.size()!=48:return false
		var periods:=[]
		var reports:=[]
		var seen:={}
		var elapsed:=0.
		var sample:=0
		var last:=Time.get_ticks_usec()
		var shots:=0
		var valid:=true
		var start_frame:=Engine.get_frames_drawn()
		while elapsed<shot.seconds:
			var begin:=Time.get_ticks_usec()
			var total_spawns:=[]
			while elapsed+.000001>=sample*.1:
				act(pilot,g,live_controls+sample)
				sample+=1
			advance_scene(minf(.15,periods.back()*.000001 if periods else 0.))
			var update:=Time.get_ticks_usec()-begin
			for e in g.enemies:
				if not seen.has(e.type):total_spawns.append(e.type)
				seen[e.type]=true
			if g.phase!="wave" or not intact():valid=false
			await tree.process_frame
			var end:=Time.get_ticks_usec()
			var us:=end-last
			periods.append(us)
			reports.append([us,update,pre_usec-last,post_usec-pre_usec,end-post_usec,
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
				g.enemies.size(),total_spawns,Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
			last=end
			elapsed+=minf(.15,us*.000001)
			if not valid or periods.size()>=6000:break
		var sorted:=periods.duplicate()
		sorted.sort()
		var median:float=sorted[sorted.size()/2]*.001
		var worst:float=sorted[-1]*.001
		var worst_index:int=periods.find(sorted[-1])
		var peak_calls:=0
		var peak_prims:=0
		for row in reports:
			peak_calls=maxi(peak_calls,row[5])
			peak_prims=maxi(peak_prims,row[6])
		var actual:=Engine.get_frames_drawn()-start_frame
		var receipt:={"stop":site,"wave":shot.wave,"host":bench,"valid":valid and actual>=periods.size()-1 and peak_calls>0 and elapsed>=shot.seconds,"frames":periods.size(),
			"peak_calls":peak_calls,"peak_prims":peak_prims,"worst_ms":worst,"median_ms":median,"multiple":worst/median,
			"fps":1.e6*periods.size()/float(periods.reduce(func(a,b):return a+b,0)),"slow_index":worst_index,"slow":reports[worst_index]}
		receipt["approach"]=approach
		print("PROXY ",JSON.stringify(receipt))
		approach.clear()
		types.clear()
		for i in range(0,reports.size(),40):print("TIMES ",JSON.stringify([site,shot.wave,i,reports.slice(i,i+40)]))
		resumed=live_controls+sample
		return receipt.valid

	func sample_scene():
		if not await timing():return stop("invalid midpoint")
		# Advance the same game from the measured midpoint into its finale.
		var i:=resumed
		while g.phase=="wave" and i<2200:
			act(pilot,g,i)
			g.step(.1)
			g.events.clear()
			if east:app.elapsed+=.1
			else:app.clock+=.1
			i+=1
		shot.wave=g.waves.size()
		if not await seek():return stop("missing finale")
		if not await timing():return stop("invalid finale")
