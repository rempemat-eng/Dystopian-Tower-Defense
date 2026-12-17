extends SceneTree
## Campaign footage from the exact GOOD orders, with normal HUD, clock,
## terrain, effects and mixer. No saved profile, purchases or fabricated units.
## See test/frontier/line/film.sh. "measure" also works with --headless.
const SIZE:=Vector2i(1920,1080)
const ZOOM:=1.65

func _initialize():
	# East yards install their own SceneTree script on departure. Keep the
	# controller on a child, just like the campaign station itself.
	var reel:=Director.new()
	root.add_child.call_deferred(reel)
	reel.record.call_deferred()

class Director extends Node:
	var Runs
	var site:String
	var out:String
	var shot:String
	var wave:int
	var fps:int
	var at:int
	var east:bool
	var tree
	var station
	var app
	var lens
	var game
	var board
	var pilot
	var focus:=Vector2.ZERO
	var spans:={}
	var marks:={}
	var last:int
	var mid:int
	var start:int
	var length:int

	func fail(reason:String):
		push_error(reason)
		get_tree().quit(1)

	static func lead(g,half:bool)->Dictionary:
		for cab in g.enemies:
			if cab.get("foreman",false) if half else cab.type in ["boss","press","shop","boiler"]:
				return cab
		return {}

	func measure()->bool:
		var g=Runs.issue(at,0)
		if not g:return false
		var order=Runs.pilot(g,at)
		last=g.waves.size()
		mid=last/2
		if not wave:wave=last
		if wave<1 or wave>last:return false
		# Count six ticks per order. Find a genuine exposed approach to
		# each marked machine, not an empty lead-in or a victory screen.
		var clock:=0
		while g.phase=="build" and g.wave<=last:
			order.prepare(g,true)
			var number:int=g.wave
			spans[number]=clock
			if not g.start_wave():return false
			var best:=-INF
			for i in 2000:
				if g.phase!="wave":break
				order.act(g,true,i)
				g.step(.1)
				g.events.clear()
				clock+=6
				if number not in [1,mid,last] or g.phase!="wave":continue
				var cab:Dictionary=lead(g,number==mid) if number!=1 else (g.enemies.front() if g.enemies else {})
				if not cab:continue
				var score:float=-absf(cab.age-(6. if number==1 else 9.))+.26*mini(g.enemies.size(),12)
				if score>best:
					best=score
					marks[number]=clock
			if g.phase=="wave":return false
		if g.phase!="won" or marks.size()!=3:return false
		spans[last+1]=clock
		var end:int=spans[wave+1]-30
		var ticks:=60/fps
		# One continuous minute, including the marked machine if this
		# is a boss wave. Keep the lead-in when a convoy runs short.
		length=60*fps
		start=end-length*ticks
		if marks.has(wave):
			start=mini(start,marks[wave]-2*60)
		if start<0:
			start=0
			length=mini(length,clock/ticks)
		print("Measured ",site," wave ",wave,"   frames ",length,"   seconds ",length/float(fps),"   openings ",spans,"   marks ",marks)
		return true

	func record():
		print("Starting live dispatch")
		tree=get_tree()
		var args:PackedStringArray=OS.get_cmdline_user_args()
		if args.size()!=5:return fail("Use film.sh STOP OUT WAVE TAKE FPS")
		site=args[0]
		out=args[1]
		wave=0 if args[2]=="final" else int(args[2])
		shot=args[3]
		fps=int(args[4])
		Runs=load("res://test/frontier/line/modes_runs.gd")
		at=Runs.Book.IDS.find(site)
		east=at>=4
		if at<0 or fps not in [12,15,20] or not measure():return fail("Missing complete GOOD dispatch or marked convoy: "+site)
		if shot=="measure":
			tree.quit()
			return
		var window:Window=tree.root
		if window.size!=SIZE:return fail("Use a 1920 x 1080 window")
		window.unfocusable=true
		window.content_scale_size=Vector2i(1280,720)
		station=load("res://src/regional/line/station.gd").new(false)
		window.add_child(station)
		station.set_process(false)
		for i in 2:await tree.process_frame
		for i in at:station.records.results[Runs.Book.IDS[i]]={Runs.Book.CAMPAIGN:Vector2i(1,4)}
		station.records.teach(site)
		station.desk.selected_stop(at)
		station.desk.issue()
		for i in 10:
			await tree.process_frame
			if station.active or station.district:break
		if east:
			if not station.district:return fail("No eastern dispatch")
			app=tree
			app.live=false
			app.quality.configure(2 if shot=="brief" else 1,false)
			app._apply_preset()
			game=app.g
			board=app.board
			lens=app.lens
		else:
			app=station.active
			if not app:return fail("No western dispatch")
			app.set_process(false)
			app.set_process_input(false)
			app.quality.configure(2 if shot=="brief" else 1,false)
			app._apply_graphics()
			game=app.game
			board=app.overlay
			lens=app.surveyor
		app.cursor=Vector2(-999,-999)
		board.set_process(false)
		pilot=Runs.pilot(game,at)
		if shot=="brief":
			if at!=0:return fail("Briefing comparison uses Deadwater Pass")
			# Reproduce the original wave-nine photo after a cold replay seek.
			if not advance_to(spans[mid],false):return fail("Missing start of briefing")
			if game.phase!="build" or game.wave!=mid:return fail("Expected a pre-wave briefing")
			pilot.prepare(game,true)
			if not settle():return fail("Incomplete post in briefing")
			if not await snapshot("Brief",Vector2(-4.,-.5)):return fail("Briefing photo")
			tick=0
			if not game.start_wave() or not advance_to(marks[mid]-30):return fail("Missing convoy")
			for i in 5:play(6)
			var mid_cab:=lead(game,true)
			if not mid_cab or not checked_posts():return fail("Incomplete foreman photo")
			if not await snapshot("Foreman",Vector2(mid_cab.x,mid_cab.z)*.76):return fail("Foreman photo")
			print("Captured ",site," brief")
			tree.quit()
			return
		if shot in ["whole","front","stills"]:
			for n in [1,mid,last]:
				if not advance_to(marks[n]-18):return fail("Lost campaign before photo")
				for i in 3:play(6)
				var cab:Dictionary=lead(game,n==mid) if n!=1 else (game.enemies.front() if game.enemies else {})
				if not cab:return fail("Marked vehicle missing on wave "+str(n))
				var label:String="Opening" if n==1 else "Midpoint" if n==mid else "Final"
				if not checked_posts():return fail("Post still under construction at "+label)
				if not await snapshot(label,Vector2(cab.x,cab.z)*.76):return fail("Cannot write native frame")
				if label=="Midpoint" and shot=="stills":
					if not await grade_pair():return fail("Could not expose both world grades")
				print(label," ",game.wave," ",cab.type,"   at ",cab.x," ",cab.z)
			if shot=="stills":
				print("Captured ",site," stills")
				tree.quit()
				return
			# Start a fresh dispatch so no particles or receipts from a later
			# photo appear in the film. Use the original registered callbacks.
			if east:
				app._reset()
				game=app.g
			else:
				app.new_run(false,[at,station.desk.mode,0,false])
				game=app.game
			pilot=Runs.pilot(game,at)
			now=0
			tick=0
		if Engine.get_write_movie_path().is_empty():return fail("Enable movie recording")
		if not advance_to(start):return fail("Missing start of wave")
		lock_view(centre())
		board.snap_counters()
		var first:int=length/2 if shot=="back" else 0
		var end:int=length/2 if shot=="front" else length
		var stride:=60/fps
		for frame in end:
			if frame%(fps*5)==0:
				print("Film ",site," ",frame,"/",end," wave ",game.wave,"  ",Time.get_ticks_msec()," ms")
			focus=focus.lerp(centre(),1.-exp(-1.7/fps))
			lens.goto(focus,ZOOM)
			if not play(stride):return fail("Dispatch ended too soon")
			if frame>=first:await tree.process_frame
		print("Captured ",site," ",end-first," frames at ",fps," fps")
		tree.quit()

	var now:=0
	var tick:=0

	func centre()->Vector2:
		var priority:=lead(game,game.wave==mid)
		var p:=Vector2.ZERO
		for cab in game.enemies:p+=Vector2(cab.x,cab.z)
		if game.enemies:p=p/game.enemies.size()
		if priority:p=p.lerp(Vector2(priority.x,priority.z),.76)
		return p*.86

	func lock_view(point:Vector2):
		focus=point
		lens.goto(focus,ZOOM)
		for i in 14:lens.advance(.15)
		app.rigs.set_view(lens.zoom,lens.offset)
		if not east:
			app.navigation.refresh()
			app.ground.queue_redraw()
		app.rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE

	func begin()->bool:
		if game.phase=="build":
			if now!=spans.get(game.wave,-1):return false
			pilot.prepare(game,true)
			if east:app.gross=app.earned()
			else:app.wave_income=app.earned()
			tick=0
			if not game.start_wave():return false
		if game.phase!="wave":return false
		if tick%6==0:pilot.act(game,true,tick/6)
		return true

	func snapshot(label:String,point:Vector2)->bool:
		lock_view(point)
		board.snap_counters()
		board.queue_redraw()
		await tree.process_frame
		await RenderingServer.frame_post_draw
		var png:Image=tree.root.get_texture().get_image()
		return png.get_size()==SIZE and png.save_png(out.path_join(label+".png"))==OK

	func grade_pair()->bool:
		# Resolve both looks against one retained render target. No simulation
		# ticks, camera changes, exposure correction or image resampling.
		var layer:ShaderMaterial=app.curtain.material if east else app.ink
		var impacts:ShaderMaterial=app.air.material if east else app.effects_layer.material
		var updates=app.rigs.render_target_update_mode
		app.rigs.render_target_update_mode=SubViewport.UPDATE_DISABLED
		var strip:=Image.create(3840,1080,false,Image.FORMAT_RGB8)
		for j in 2:
			for m in [layer,impacts]:m.set_shader_parameter("print_strength",float(j))
			await tree.process_frame
			await RenderingServer.frame_post_draw
			var img:Image=tree.root.get_texture().get_image()
			if img.get_size()!=SIZE:return false
			img.convert(Image.FORMAT_RGB8)
			strip.blit_rect(img,Rect2i(Vector2i.ZERO,SIZE),Vector2i(j*1920,0))
		app.rigs.render_target_update_mode=updates
		return strip.save_png(out.path_join("Colour.png"))==OK

	func checked_posts()->bool:
		if east:return true # Eastern yards use complete assemblies on spawn.
		for post in game.towers:
			var rig=app.rigs.instances.get(-post.id)
			if not rig or rig.level!=post.level or not rig.head or not rig.head.is_visible_in_tree():return false
			if rig.temporary or rig.head.material_override.shader==app.rigs.INSTALL:return false
		return true

	func settle()->bool:
		if east:
			# Visiting crews use the same install mask as the first four yards.
			app.rigs.sync(game,app.elapsed-.4)
			app.rigs.sync(game,app.elapsed)
			return true
		# The simulation can skip eight waves without submitting one frame.
		# First sight of a post starts its .324 s construction mask. Submit
		# both endpoints before photographing, without advancing the game,
		# skipping real purchases or changing the player's animations.
		app.rigs.sync(game,app.clock-.4)
		app.rigs.sync(game,app.clock)
		return checked_posts()

	func advance_to(target:int,settled:=true)->bool:
		while now<target:
			if not begin():return false
			var n:=mini(target-now,6)
			game.step(n/60.)
			game.events.clear()
			if east:app.elapsed+=n/60.
			else:app.clock+=n/60.
			tick+=n
			now+=n
		return not settled or settle()

	func play(ticks:int)->bool:
		while ticks:
			if game.phase=="build" and now<int(spans.get(game.wave,-1)):
				var wait:=mini(ticks,spans[game.wave]-now)
				now+=wait
				ticks-=wait
				continue
			if not begin():return false
			var n:=mini(ticks,6-tick%6)
			if east:app.live=true
			app._process(n/60.)
			if east:app.live=false
			tick+=n
			now+=n
			ticks-=n
		return true
