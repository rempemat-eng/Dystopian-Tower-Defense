extends SceneTree
## Survey recording, stops 9–16. GOOD buys and salvages at the reference six-tick
## cadence. Stills and a single continuous minute use the live yard and mix.
const SIZE:=Vector2i(1920,1080)
const ZOOM:=1.65

func _initialize():
	var director:=Director.new()
	root.add_child.call_deferred(director)
	director.record.call_deferred()

class Director extends Node:
	const Gate=preload("res://test/season/gate.gd")
	const Pressure=preload("res://test/frontier/line/pressure.gd")
	const MARKS:=["Opening","Midpoint","Final"]
	var site:String
	var out:String
	var shot:String
	var wave:=0
	var fps:int
	var tree
	var game
	var pilot
	var focus:=Vector2.ZERO
	var spans:={}
	var marks:={}
	var proof:={}
	var last:int
	var mid:=0
	var start:=0
	var length:=0
	var now:=0
	var tick:=0

	func fail(reason:String):
		push_error(reason)
		get_tree().quit(1)

	func lead(g)->Dictionary:
		if g.wave==1:return g.enemies.front() if g.enemies else {}
		for cab in g.enemies:
			if g.wave==mid and cab.get("foreman",false):return cab
			if g.wave==last:
				if cab.type=="boss":return cab
				# Local machines also use their working type on some roads.
				var job:String={"beds":"jack","gallery":"cornice","zero":"press","taps":"mainhead"}.get(site,"")
				if job and cab.get("machine",cab.type)==job:return cab
		return {}

	func write_proof():
		var file:=FileAccess.open(out.path_join("Field.json"),FileAccess.WRITE)
		if not file:return false
		file.store_string(JSON.stringify(proof,"  ")+"\n")
		return file.get_error()==OK

	func measure()->bool:
		var g=Gate.issue(site)
		if not g:return false
		var order:=Gate.new()
		order.plan=Gate.order(g,"good")
		var meter:=Pressure.new()
		last=g.waves.size()
		for index in last:
			if g.waves[index].has("foreman"):
				if mid==0 or absi(2*index+2-last)<absi(2*mid-last):mid=index+1
		if mid==0:return false
		var clock:=0
		var high:=-INF
		var ledger:=[]
		var snaps:=[]
		while g.phase=="build" and g.wave<=last:
			var number:int=g.wave
			var before:int=g.water
			spans[number]=clock
			meter.start(g)
			order.prepare(g,false)
			if not g.start_wave():return false
			var best:=-INF
			var loud:=-INF
			var load:=0
			var minute_start:=-1
			var counts:=PackedInt32Array()
			for i in 2400:
				if g.phase!="wave":break
				order.act(g,i)
				if order.failure:return false
				meter.sample(g)
				g.step(.1)
				clock+=6
				var activity:int=g.enemies.size()
				for ev in g.events:
					if ev.kind in ["leak","cutoff"]:meter.gate(ev)
					if ev.kind in ["shot","act","impact","shunt"]:activity+=1
				g.events.clear()
				# Do not cut out any quiet sections within the selected minute.
				counts.append(activity)
				load+=activity
				if i>=600:load-=counts[i-600]
				if i>=599 and g.phase=="wave" and load>loud:
					minute_start=clock-3600
					loud=load
				if number not in [1,mid,last] or g.phase!="wave":continue
				var cab:=lead(g)
				if not cab:continue
				var score:float=-absf(cab.age-(6. if number==1 else 9.))+.26*mini(g.enemies.size(),12)
				if score>best:
					best=score
					marks[number]=clock
			if g.phase=="wave":return false
			meter.finish(g)
			var p:Dictionary=meter.rows.back()
			var debit:int=before-g.water
			var engaged:=1.-float(p.idle)/counts.size()
			var risk:float=p.reach+3*debit+1.5*p.peak+15*engaged
			ledger.append({"wave":number,"name":p.name,"loss":debit,"reserve":g.water,"seconds":counts.size()*.1,
				"reach":p.reach,"peak":p.peak,"engaged":engaged,"risk":risk,"eligible":minute_start>=0})
			if minute_start>=0 and risk>=high:
				high=risk
				wave=number
				start=minute_start
			if number in [1,mid,last]:
				if not marks.has(number):return false
				snaps.append({"file":MARKS[snaps.size()]+".png","wave":number,"second":(marks[number]-spans[number])/60.})
			print("Measured ",site," W",number," ",g.water," left, ",counts.size()/10.," s, peak ",p.peak," risk ",risk)
		if g.phase!="won" or not wave or marks.size()!=3 or not g.spell_casts.is_empty() or g.repairs:return false
		spans[last+1]=clock
		length=60*fps
		proof={"source":JSON.parse_string(FileAccess.get_file_as_string("res://test/season/mount.json")),
			"site":site,"order":"GOOD","preset":"Medium","zoom":ZOOM,"tilt":35,"fps":fps,
			"phase":g.phase,"reserve":g.water,"scrap":g.scrap,"stills":snaps,"ledger":ledger,
			"wave":wave,"start_s":(start-spans[wave])/60.,"seconds":length/float(fps),
			"engine":Engine.get_version_info().string,"recorded_frames":0}
		print("Measured ",site," selected W",wave," from ",proof.start_s," s, photos ",snaps)
		return write_proof()

	func record():
		print("Starting live dispatch")
		tree=get_tree()
		var args:=OS.get_cmdline_user_args()
		if args.size()!=5:return fail("Use film.sh STOP OUT final TAKE FPS")
		site=args[0]
		out=args[1]
		shot=args[3]
		fps=int(args[4])
		if site not in Gate.SITES or fps!=12 or args[2]!="final" or shot not in ["whole","stills","measure"]:
			return fail("Use a registered upper stop, automatic wave selection and 12 fps")
		if DirAccess.make_dir_recursive_absolute(out)!=OK or not measure():return fail("Missing complete GOOD run or marked convoy: "+site)
		if shot=="measure":
			tree.quit()
			return
		var window:Window=tree.root
		if window.size!=SIZE:return fail("Use a 1920 x 1080 window")
		window.unfocusable=true
		window.content_scale_size=Vector2i(1280,720)
		var scene=Gate._file(site,"play")
		if not scene:return fail("Missing detached visuals")
		tree.set_script(scene)
		tree.preset=1
		tree.prefs.auto_graphics=false
		tree.tilt=0
		tree.fade_hud=false
		tree._boot()
		tree.live=false
		tree.audio.set_levels(tree.prefs.music,tree.prefs.effects)
		# Stills can contain a discharge hundreds of seconds after the film.
		tree.audio.mute(true)
		tree.cursor=Vector2(-999,-999)
		tree.board.set_process(false)
		await tree.process_frame
		new_shift()
		for n in [1,mid,last]:
			if not advance_to(marks[n]-144):return fail("Lost campaign before photo")
			for i in 24:
				if not play(6):return fail("Unexpected end of convoy")
			var cab:=lead(game)
			if not cab or game.wave!=n:return fail("Marked vehicle missing on wave "+str(n))
			var label:String="Opening" if n==1 else "Midpoint" if n==mid else "Final"
			if not await snapshot(label,Vector2(cab.x,cab.z)*.76):return fail("Cannot write native frame")
			print(label," ",game.wave," ",cab.type,"   at ",cab.x," ",cab.z)
		if shot=="stills":
			print("Captured ",site," stills")
			tree.quit()
			return
		if Engine.get_write_movie_path().is_empty():return fail("Enable movie recording")
		tree._reset()
		new_shift()
		var preroll:int=mini(144,start-spans[wave])
		if not advance_to(start-preroll):return fail("Missing start of wave")
		# Let wakes, impact puffs and damage receipts develop before frame 1.
		if not play(preroll):return fail("Cold seek left the selected wave")
		focus=centre()
		lock_view(focus)
		tree.audio.mute(false)
		var stride:=60/fps
		for frame in length:
			if frame%(fps*5)==0:
				print("Film ",site," ",frame,"/",length," wave ",game.wave,"  ",Time.get_ticks_msec()," ms")
			focus=focus.lerp(centre(),1.-exp(-1.7/fps))
			tree.lens.goto(focus,ZOOM)
			if not play(stride) or game.wave!=wave or game.phase!="wave":return fail("Minute left selected wave")
			await tree.process_frame
		proof.recorded_frames=length
		if not write_proof():return fail("Cannot record film timing")
		print("Captured ",site," ",length," frames at ",fps," fps")
		tree.quit()

	func new_shift():
		game=tree.g
		pilot=Gate.new()
		pilot.plan=Gate.order(game,"good")
		tick=0
		now=0

	func centre()->Vector2:
		var priority:=lead(game)
		var p:=Vector2.ZERO
		for cab in game.enemies:p+=Vector2(cab.x,cab.z)
		if game.enemies:p=p/game.enemies.size()
		if priority:p=p.lerp(Vector2(priority.x,priority.z),.76)
		return p*.86

	func lock_view(point:Vector2):
		tree.goto(point,ZOOM)
		tree.rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		tree.board.snap_counters()
		tree.board.queue_redraw()

	func snapshot(label:String,point:Vector2)->bool:
		lock_view(point)
		await tree.process_frame
		await RenderingServer.frame_post_draw
		var png:Image=tree.root.get_texture().get_image()
		return png.get_size()==SIZE and png.save_png(out.path_join(label+".png"))==OK

	func begin()->bool:
		if game.phase=="build":
			if now!=spans.get(game.wave,-1):return false
			pilot.prepare(game,false)
			tree.gross=tree.earned()
			tick=0
			if not game.start_wave():return false
		if game.phase!="wave":return false
		if tick%6==0:pilot.act(game,tick/6)
		return pilot.failure.is_empty()

	func advance_to(target:int)->bool:
		while now<target:
			if not begin():return false
			var n:=mini(target-now,6-tick%6)
			game.step(n/60.)
			game.events.clear()
			tree.elapsed+=n/60.
			tick+=n
			now+=n
		tree.rigs.sync(game,tree.elapsed-.4)
		tree.rigs.sync(game,tree.elapsed)
		return true

	func play(ticks:int)->bool:
		while ticks:
			if not begin():return false
			var n:=mini(ticks,6-tick%6)
			tree.live=true
			tree._process(n/60.)
			tree.live=false
			tick+=n
			now+=n
			ticks-=n
		return true
