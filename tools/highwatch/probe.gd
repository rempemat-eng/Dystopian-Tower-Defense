extends SceneTree
## Run one interactive High window without movie clock or screen readback.
## Each stop is a fresh process. A child keeps the timer alive across a
## regional SceneTree script change. A real game dispatch owns all models.
func _initialize():
	var test:=Sampler.new()
	root.add_child.call_deferred(test)
	test.run.call_deferred()

class Sampler extends Node:
	const Runs=preload("res://test/frontier/line/modes_runs.gd")
	const Map=preload("res://src/map.gd")
	const Meter=preload("res://src/benchmark.gd").Meter
	const Stats=preload("res://src/render_stats.gd")
	const Field=["siphon","draw","registry","ferry","beds","gallery","zero","taps"]
	var panel
	var app
	var tree
	var g
	var station
	var pilot
	var gate
	var lens
	var rig
	var window:Window
	var site:String
	var index:int
	var east:bool
	var field:bool
	var mode:String
	var width:int
	var height:int
	var shot:={}
	var bench:={}
	var live_controls:=0
	var maxed:=false
	var kit:={}

	func emit_row(record:String,info:Dictionary):
		print("HIGH ",JSON.stringify({"event":record,"site":site,"mode":mode,"data":info}))

	func stop(reason:String):
		emit_row("blocked",{"reason":reason})
		tree.quit(2)

	func run():
		tree=get_tree()
		window=tree.root
		var args:=OS.get_cmdline_user_args()
		if args.size()!=5:return stop("Expected STOP smoke|probe|maxed|full WIDTH HEIGHT good|maxed")
		site=args[0]
		maxed=args[4]=="maxed"
		mode=args[1]
		width=int(args[2])
		height=int(args[3])
		field=site in Field
		index=Runs.Book.IDS.find(site)
		east=field or index>=4
		if (not field and index<0) or mode not in ["smoke","probe","maxed","full"]:return stop("Invalid dispatch request")
		if DisplayServer.get_name()=="headless" or RenderingServer.get_video_adapter_name().is_empty():
			return stop("No windowed GPU. Headless simulation cannot measure rendered frames.")
		if not Engine.get_write_movie_path().is_empty() or "--fixed-fps" in OS.get_cmdline_args():
			return stop("No movie clock in a real-time test")
		Engine.max_fps=0
		Engine.time_scale=1.
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		if window.size!=Vector2i(width,height):
			window.mode=Window.MODE_WINDOWED
			window.borderless=true
			window.current_screen=int(OS.get_environment("SCREEN"))
			window.size=Vector2i(width,height)
		window.content_scale_size=Vector2i(1280,720)
		await tree.process_frame
		await RenderingServer.frame_post_draw
		var cold:=Time.get_ticks_usec()
		if field:
			if not ResourceLoader.exists("res://test/season/gate.gd"):return stop("No detached test gate in this checkout")
			gate=load("res://test/season/gate.gd")
			var scene=gate._file(site,"play")
			if not scene:return stop("Missing detached controller")
			tree.set_script(scene)
			tree._boot()
		else:
			station=load("res://src/regional/line/station.gd").new(false)
			window.add_child(station)
			station.set_process(false)
			for i in 2:await tree.process_frame
			for i in index:station.records.results[Runs.Book.IDS[i]]={Runs.Book.CAMPAIGN:Vector2i(1,4)}
			station.records.teach(site)
			station.desk.selected_stop(index)
			station.desk.issue()
			for i in 12:
				await tree.process_frame
				if station.district or station.active:break
			if not station.district and not station.active:return stop("No campaign dispatch")
		app=tree if east else station.active
		app.prefs.shadows=true
		app.prefs.auto_graphics=false
		app.quality.configure(2,false)
		app.cursor=Vector2(-999.,-999.)
		if east:
			app.live=false
			app.pace=1
			app._apply_preset()
			app._size()
			g=app.g
			panel=app.board
			lens=app.lens
		else:
			app.set_process(false)
			app.set_process_input(false)
			app.speed=1
			app._apply_graphics()
			g=app.game
			panel=app.overlay
			lens=app.surveyor
		if not g or g.map.id!=site:return stop("Wrong dispatch")
		rig=app.rigs
		lens.tilt(0,true)
		lock(Vector2.ZERO)
		# The campaign dispatch may have restored its own window settings.
		Engine.max_fps=0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		await tree.process_frame
		await RenderingServer.frame_post_draw
		var rate:=DisplayServer.screen_get_refresh_rate(window.current_screen)
		bench={"window":[window.size.x,window.size.y],"world":[rig.size.x,rig.size.y],"preset":app.quality.tier,
			"auto":app.quality.automatic,"shadows":rig.sun.shadow_enabled,"msaa":rig.msaa_3d,
			"cap":Engine.max_fps,"vsync":DisplayServer.window_get_vsync_mode(),"zoom":lens.zoom,"pitch":rad_to_deg(Map.pitch),
			"cpu":OS.get_processor_name(),"gpu":RenderingServer.get_video_adapter_name(),
			"vendor":RenderingServer.get_video_adapter_vendor(),"renderer":RenderingServer.get_current_rendering_method(),
			"driver":RenderingServer.get_current_rendering_driver_name(),"display":DisplayServer.get_name(),
			"device_type":RenderingServer.get_video_adapter_type(),
			"arch":Engine.get_architecture_name(),"platform":OS.get_name(),"os":OS.get_version(),
			"refresh":rate if is_finite(rate) else null,"release":OS.has_feature("release"),
			"godot":Engine.get_version_info().string,"game":ProjectSettings.get_setting("application/config/version"),
			"goal":[width,height],"entry_ms":(Time.get_ticks_usec()-cold)*.001,"greybox":field,"waves":g.waves.size()}
		emit_row("host",bench)
		if not intact():return stop("Window or world changed, or High, shadows, 4x AA, uncapped, Play or HUD unavailable")
		if maxed:
			# The second process uses the exact wave, time and viewpoint from
			# the first. Never pick a shorter or less crowded window for it.
			var replay=JSON.parse_string(FileAccess.get_file_as_string("res://replay.json"))
			if not replay is Dictionary or replay.site!=site:return stop("Wrong reference window")
			shot=replay.dispatch
			shot.centre=Vector2(shot.x,shot.z)
		elif mode=="smoke":
			shot={"wave":1,"start":30,"seconds":2.}
		else:
			if not await find_peak():return stop("No successful late GOOD window")
		if shot.has("centre"):
			shot.x=shot.centre.x
			shot.z=shot.centre.y
		emit_row("dispatch",shot)
		if not await seek():return stop("GOOD could not reach the selected dispatch")
		await sample_scene()
		tree.quit()

	func lock(p:Vector2):
		lens.goto(p,1.65)
		for i in 16:lens.advance(.15)
		rig.set_view(lens.zoom,lens.offset)
		rig.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		if not east:
			app.navigation.refresh()
			app.ground.queue_redraw()

	func intact()->bool:
		return (window.size==Vector2i(width,height) and rig.size==window.size
			and app.quality.tier==2 and not app.quality.automatic and rig.sun.shadow_enabled
			and rig.msaa_3d==Viewport.MSAA_4X and Engine.max_fps==0 and Engine.time_scale==1.
			and DisplayServer.window_get_vsync_mode()==DisplayServer.VSYNC_DISABLED
			and is_equal_approx(lens.zoom,1.65) and is_equal_approx(Map.pitch,Map.PITCH)
			and panel.is_visible_in_tree() and app.modal=="" and (app.pace if east else app.speed)==1)

	func driver(world):
		if not field:return Runs.pilot(world,index)
		var worker=gate.new()
		worker.plan=gate.order(world,"good")
		return worker

	func prepare(duty,world):
		duty.prepare(world,not field)

	func act(duty,world,n:int):
		if field:duty.act(world,n)
		else:duty.act(world,true,n)

	# Select the heaviest contiguous late window by simultaneous vehicle
	# count, then choose a stable Play view at the vehicle centroid.
	# Never use measured frame rate to choose a wave, start time or camera.
	func find_peak()->bool:
		var world=gate.issue(site) if field else Runs.issue(index,0)
		if not world:return false
		var order=driver(world)
		var best:=-1
		var need:=600 if mode=="full" else 80
		var final_third:int=floori(2*world.waves.size()/3.)
		var next_pulse:=Time.get_ticks_msec()+400
		while world.phase=="build":
			prepare(order,world)
			var wave:int=world.wave
			if not world.start_wave():return false
			var samples:=[]
			var pending:=[]
			var total:=0
			var mass:=Vector2.ZERO
			for i in 2300:
				if world.phase!="wave":break
				act(order,world,i)
				if wave>final_third:
					var sum:=Vector2.ZERO
					for cab in world.enemies:sum+=Vector2(cab.x,cab.z)
					samples.append([world.enemies.size(),sum])
					total+=world.enemies.size()
					mass+=sum
					if i>=need:
						total-=int(samples[i-need][0])
						mass-=Vector2(samples[i-need][1])
					# Require four more active tenths after the window so
					# a wave-clear overlay cannot replace its final frame.
					if i>=need+8:
						pending.append([total,mass])
						if pending.size()>4:
							var candidate:Array=pending.pop_front()
							if candidate[0]>best:
								best=candidate[0]
								shot={"wave":wave,"start":i-3-need,"seconds":need*.1,
									"centre":candidate[1]/maxi(best,1),"mean_actors":float(best)/need}
				world.step(.1)
				world.events.clear()
				if i%150==149 and Time.get_ticks_msec()>=next_pulse:
					await tree.process_frame
					next_pulse=Time.get_ticks_msec()+400
			if world.phase=="wave":return false
		return best>0 and world.phase=="won" and (not field or order.failure=="")

	func render_approach(_wave:int,_tick:int)->bool:return false

	func approach_step(dt:float):
		advance_scene(dt)

	func seek()->bool:
		pilot=driver(g)
		var next_pulse:=Time.get_ticks_msec()+400
		while g.phase=="build" and g.wave<=shot.wave:
			prepare(pilot,g)
			var wave:int=g.wave
			if east:app.gross=app.earned()
			else:app.wave_income=app.earned()
			if not g.start_wave():return false
			for i in 2300:
				if g.phase!="wave":break
				if wave==shot.wave and i==shot.start:
					if field and pilot.failure:return false
					var at:=Vector2.ZERO
					for cab in g.enemies:at+=Vector2(cab.x,cab.z)
					lock(shot.get("centre",at/maxi(1,g.enemies.size())))
					live_controls=i
					if mode=="maxed":
						if not equip():return false
						var now:float=app.elapsed if east else app.clock
						rig.sync(g,now-.45)
						rig.sync(g,now)
					panel.snap_counters()
					panel.queue_redraw()
					for j in (3 if mode=="smoke" else 12):
						advance_scene(0.)
						await tree.process_frame
					return intact() and g.phase=="wave"
				act(pilot,g,i)
				if render_approach(wave,i):
					advance_scene(0.)
					await tree.process_frame
				if wave==shot.wave and i>=shot.start-8:
					for j in 6:await approach_step(1./60.)
				else:
					g.step(.1)
					g.events.clear()
					if east:app.elapsed+=.1
					else:app.clock+=.1
				if i%150==149 and Time.get_ticks_msec()>=next_pulse:
					await tree.process_frame
					next_pulse=Time.get_ticks_msec()+400
			if g.phase=="wave":return false
		return false

	# Settle the construction mask in both launches without advancing traffic.
	# Extra money exists for individual refits only. No workshop skills,
	# spell casts or speculative placements enter the stress comparison.
	func equip()->bool:
		var normal:=[]
		var issued:=[]
		var spent:=0
		var upgraded:=0
		for t in g.towers:
			if not t.has("stage"):return false
			normal.append([t.id,t.type,t.stage,t.branch,t.x,t.z])
			var branch:int=t.branch if t.branch>=0 else 0
			while maxed and t.stage<6:
				var tier:int=t.stage
				var charge:int=t.upgrade_cost
				var wallet:int=g.scrap
				g.scrap+=charge
				if not g.upgrade(t.id,branch if t.stage==3 else -1):return false
				if t.stage!=tier+1 or g.scrap!=wallet:return false
				spent+=charge
				upgraded+=1
			if maxed and (t.stage!=6 or t.branch!=branch):return false
			issued.append([t.id,t.type,t.stage,t.branch])
		kit={"posts":normal,"final":issued,"purchases":upgraded,"test_scrap":spent,
			"reserve":g.water,"wallet":g.scrap,"initial_traffic":g.enemies.size()}
		emit_row("kits",kit)
		return not normal.is_empty()

	func advance_scene(dt:float):
		if east:app.live=true
		app._process(dt)
		if east:app.live=false

	func sample_scene():
		var budget:int=roundi(shot.seconds*1000000.)
		var periods:=Meter.new(Time.get_ticks_usec(),budget)
		var drawn:=Engine.get_frames_drawn()
		var controls:=0
		var simulation:=0.
		var peak:=0
		var traffic:=0
		var spent:=0
		var last_update:=0
		var above:=0
		var longest:=0
		var run_length:=0
		var dt:=0.
		var offsets:=[]
		var ok:=true
		while true:
			var begin:=Time.get_ticks_usec()
			# A new purchase in either stress window changes the paired
			# roster. Hands off both desks after the identical GOOD approach.
			# The physical full run still takes every normal pilot action.
			while mode!="maxed" and simulation+.000001>=controls*.1:
				act(pilot,g,live_controls+controls)
				controls+=1
			advance_scene(dt)
			simulation+=dt
			last_update=Time.get_ticks_usec()-begin
			spent+=last_update
			traffic+=g.enemies.size()
			peak=maxi(peak,g.enemies.size())
			if g.phase!="wave" or not intact():ok=false
			await tree.process_frame
			var end:=Time.get_ticks_usec()
			var done:=periods.sample(end,last_update)
			var us:=periods.periods[-1]
			dt=minf(.15,float(us)*.000001)
			if us>16667:above+=1
			if us>33333:
				run_length+=1
				longest=maxi(longest,run_length)
				if run_length==1:offsets.append(roundi(simulation*1000.))
			else:run_length=0
			# Heavy virtual displays can take much longer than the game's
			# 150 ms simulation cap per frame. Count every slow frame, and
			# continue both stress samples to the same eight seconds of play.
			if not ok or (done and (mode!="maxed" or simulation>=shot.seconds)):break
		var actual:=Engine.get_frames_drawn()-drawn
		var ranked:=periods.periods.duplicate()
		ranked.sort()
		var stable:=true
		if mode=="maxed":
			var end_order:=[]
			for t in g.towers:end_order.append([t.id,t.type,t.stage,t.branch])
			stable=end_order==kit.final
		var row:=periods.entry()
		var stats:=Stats.sample(rig)
		row.merge({"simulation_s":simulation,"over_16":above,"hitch_ms":offsets,"streak_33":longest,
			"p99":ranked[ceili(.99*ranked.size())-1]*.001,"update_ms":spent*.001/periods.count,
			"drawn":actual,"render":stats,"traffic":float(traffic)/periods.count,"peak":peak,
			"wave":shot.wave,"point":shot.start,"posts":g.towers.size(),"fps":row.fps,
			"settings_ok":ok,"stable":stable,"valid":ok and stable and actual>=periods.count-1 and absf(simulation-shot.seconds)<=.25 and stats.calls>0 and peak>0 and (not field or pilot.failure=="")})
		emit_row("watch",row)
