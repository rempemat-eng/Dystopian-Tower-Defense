extends "res://test/season/yard.gd"
## Native working stills from the GOOD orders. No spawning or posing.
## ... -s test/season/siege_frame.gd -- draw /tmp/screens [minimum wave]
var args:=OS.get_cmdline_user_args()
var job:String

func make_game()->Game:
	return Gate.issue(args[0])

func local_status(state:Game)->String:return state.rules.tool_status(state)

func instructions(state:Game)->String:
	return state.dispatch().get("brief","Cover the route into the depot.")

func _boot():
	if args.size()<2 or args[0] not in ["draw","ferry"] or not args[1].is_absolute_path():
		quit(2)
		return
	job="ball" if args[0]=="draw" else "ferry_hand"
	super()
	live=false
	audio.mute(true)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.unfocusable=true
		root.mode=Window.MODE_WINDOWED
		root.borderless=true
		root.size=Vector2i(1920,1080)
		root.position=Vector2i.ZERO
		await RenderingServer.frame_post_draw
		_size()
	if DirAccess.make_dir_recursive_absolute(args[1])!=OK:
		quit(3)
		return
	var pilot:=Gate.new()
	pilot.plan=Gate.order(g,"good")
	var minimum:=maxi(1,int(args[2])) if args.size()>2 else 1
	var sample:=0
	for tick_i in 260000:
		if g.phase=="build":
			pilot.prepare(g,false)
			gross=earned()
			sample=0
			if not g.start_wave():break
		if g.phase!="wave":break
		if sample%6==0:pilot.act(g,sample/6)
		g.step(Game.TICK)
		sample+=1
		elapsed=tick_i*Game.TICK
		var post:={}
		for t in g.towers:
			if t.type==job:post=t
		if post and g.wave>=minimum:
			var hit:=false
			for ev in g.events:
				if ev.kind=="shot" and ev.type==job:
					# Keep a visible recipient in the still, rather than a
					# killing shot at an already departed rider.
					for cab in g.enemies:
						if cab.id==ev.target_id and cab.hp>0:hit=true
			if hit:
				_take(post,sample)
				return
		g.events.clear()
	push_error("No %s impact on %s at wave %d+"%[job,args[0],minimum])
	quit(4)

func _take(post:Dictionary,sample:int):
	var at:=Vector2(post.x,post.z)
	var stem:="Ball" if job=="ball" else "Quay"
	print("%s  W%d  %.3f s  post %d %s %d/%d"%[stem,g.wave,sample*Game.TICK,post.id,at,post.level,post.branch])
	goto(at,1.65)
	# A fast seek skips all early installation frames. Present both ends
	# of the build mask without moving any vehicle or shooter.
	rigs.sync(g,elapsed-.4)
	rigs.sync(g,elapsed)
	board.snap_counters()
	show_step(0.)
	for i in 2:
		g.step(Game.TICK)
		elapsed+=Game.TICK
		show_step(Game.TICK)
	if DisplayServer.get_name()=="headless":
		quit()
		return
	for key in ["Play","Close","Refit"]:
		selected=post.id if key=="Refit" else -1
		var zoom:=3. if key=="Close" else 1.65
		goto(at,zoom)
		show_step(0.)
		board.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		if image.get_size()!=Vector2i(1920,1080) or image.save_png(args[1].path_join(stem+key+".png"))!=OK:
			push_error("Native still failed for "+stem)
			quit(5)
			return
	quit()
