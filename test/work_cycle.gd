extends SceneTree
## A controlled proving run at the Deadwater weighbridge. Buy the posts
## normally, hold the Bowser on the scale, run the real dispatch functions
## and draw from the game's own viewport. Optional folder for RGB tiles.
const Scene=preload("res://main.tscn")
const Game=preload("res://src/game.gd")
const Road=Game.Map
const SIZE:=Vector2i(1920,1080)
const TILE:=Vector2i(348,264)
const DUTY:=[["repeater","mortar","sight"],["pitch","standpipe","watch"],["comb","flak"],["rack","winch"]]
const SHUTTER:=[-1,2,8,28,43,70]
var app
var folder:=""
var only:=-1
var g:Game
var held:Dictionary
var wing:Dictionary
var posts:Array[Dictionary]=[]
var checks:=0
var failed:=0

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func check(ok:bool,why:String)->bool:
	checks+=1
	if not ok:
		push_error(why)
		failed+=1
	return ok

func issue(roster:Array)->bool:
	g=Game.new()
	app.game=g
	app.effects.clear()
	posts.clear()
	var slots:=roster.duplicate()
	for key in g.loadout:
		if key not in slots and slots.size()<5:slots.append(key)
	if not check(g.set_loadout(slots,true),"Invalid duty"):return false
	g.scrap=6000
	for i in roster.size():
		var call:String=roster[i]
		var site:Vector2=g.map.sites[4 if call=="flak" else [2,3,4][i]]
		if not check(g.build(site,call),call+" / "+g.site_reason(site,call)):return false
		var t:Dictionary=g.towers.back()
		if call in ["repeater","pitch","sight","flak"]:
			if not check(g.upgrade(t.id) and g.upgrade(t.id),"Refit "+call):return false
		posts.append(t)
	g.phase="wave"
	held=g._make_enemy(g.convoy.h,1700)
	held.distance=g.comb_site(Vector2.ZERO).distance
	if "comb" in roster:
		posts[0].teeth=1
		held.distance=posts[0].strip.distance+.01
		held.prior=held.distance-.042
	g._position(held)
	wing={}
	if "flak" in roster:
		for unit in g.convoy.values():
			if unit.type=="kite":wing=g._make_enemy(unit,200)
		if not check(not wing.is_empty(),"Missing flight"):return false
		var best:=INF
		var near:=Vector2(.11,.26)
		for j in g.map.sky.size():
			var d:=near.distance_squared_to(g.map.sky[j])
			if d<best:
				best=d
				wing.distance=g.map.sky_distances[j]*g.map.glide_ratio(g.wave)
		g._position(wing)
	for t in posts:
		if t.type=="comb":continue
		var mark:Dictionary=g._target(t)
		if not check(not mark.is_empty(),"Missing target "+t.type):return false
		t.angle=atan2(mark.z-t.z,mark.x-t.x)
	app.clock=1.25
	app._process(0.)
	return true

func step(i:int):
	for t in posts:
		match t.type:
			"comb":g.Crews.strip(g,t)
			"winch":
				g.Crews.line(g,t)
				g._shoot(t)
			_:g._shoot(t)
	if wing:
		held.prior=held.distance
		held.distance+=.052
		g._position(held)
	if i>0:g._delayed()
	app.clock+=Game.TICK
	app.effect_pool.advance(Game.TICK,app.quality.tier)
	app._process(0.)

func sample(frame:int):
	if not folder:return
	app.effects_layer.queue_redraw()
	await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	if not check(image.get_size()==SIZE and app.rigs.size==SIZE and app.quality.tier==2,"Expected native High"):return
	image.convert(Image.FORMAT_RGB8)
	for t in posts:
		var at:=Road.screen(Vector2(t.x,t.z))-Road.lift(.58)
		var tile:=TILE
		if t.type in ["comb","flak"]:
			tile=Vector2i(544,264)
			if t.type=="comb":
				at=at.lerp(Road.screen(Vector2(t.strip.x,t.strip.z)),.43)
			else:
				at=at.lerp(Road.screen(Vector2(wing.x,wing.z))-Road.lift(2.16),.39)
		var bounds:=Rect2i(Vector2i((at*1.5-Vector2(tile)*.5).round()),tile)
		if not check(Rect2i(Vector2i.ZERO,SIZE).encloses(bounds),"Offscreen sample"):return
		var sink:=FileAccess.open(folder.path_join(t.type+"-%d.rgb"%frame),FileAccess.WRITE)
		if not check(sink!=null,"Output unavailable"):return
		var shot:=image.get_region(bounds)
		check(shot.get_pixel(20,20)!=shot.get_pixel(114,94),t.type+" live picture")
		sink.store_buffer(shot.get_data())
		sink.close()
	print("Duty ",posts[0].type," frame ",frame)
	await process_frame

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()>0:
		folder=args[0]
		if args.size()>1:only=int(args[1])
		if not check(DirAccess.make_dir_recursive_absolute(folder)==OK,"Output folder"):quit(1);return
	app=Scene.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.cursor=Vector2(-999,-999)
	app.prefs.graphics=2
	app.prefs.shadows=true
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app.new_run(false,[0,1,0])
	app.overlay.hide()
	app.navigation.hide()
	if folder:
		root.size=SIZE
		await process_frame
	app._apply_graphics()
	app.surveyor.goto(Vector2.ZERO,3.)
	for i in 15:app.surveyor.advance(.15)
	app.rigs.set_view(3.,app.surveyor.offset)
	check(is_equal_approx(Road.magnification,3.),"300 percent")
	await exercise()
	app.sound._music.stop()
	print("Working poses: ",checks," checks, ",failed," failed")
	quit(int(failed>0))

func exercise():
	for index in DUTY.size():
		if only>=0 and index!=only:continue
		if not issue(DUTY[index]):break
		if folder and index==maxi(only,0):
			for n in 3:await process_frame
		await sample(0)
		for i in SHUTTER.back()+1:
			step(i)
			if i==0:
				for t in posts:check(t.shots>=1,t.type+" released")
			if i in SHUTTER:await sample(SHUTTER.find(i))
		for t in posts:
			check(app.rigs.instances[-t.id].head.transform.is_finite(),t.type+" finite joint")
		if index==0:check(held.hp<held.max_hp and g.pending.is_empty(),"Completed delayed impact")
		if index==2:check(posts[0].teeth==0 and posts[0].deploy<.01,"Empty comb pulls clear")
