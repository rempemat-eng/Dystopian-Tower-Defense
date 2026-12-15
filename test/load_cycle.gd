extends "res://test/work_cycle.gd"
## Capture only presentation. An intact Buggy, a nearly spent Bowser and
## a plated Toll collector each receive one real hit from a valid post.
const SAMPLE:=Vector2i(422,294)
const TIMES:=[-1,2,11,15,22,41]
var marks:Array[Vector2]=[]
var movers:Array[Dictionary]=[]

func setup_board()->bool:
	g=Game.new()
	app.game=g
	app.effects.clear()
	g.scrap=5000
	var station:int=g.map.road.rfind(Vector2.ZERO)
	if not check(station>0,"Second visit"):return false
	for i in 3:
		var site:Vector2=g.map.sites[[3,2,4][i]]
		if not check(g.build(site,"sight"),g.site_reason(site,"sight")):return false
		var t:Dictionary=g.towers.back()
		posts.append(t)
		var order:Dictionary=g.convoy[["r","h","X"][i]]
		var e:=g._make_enemy(order,order.hp)
		if i==1:e.hp=t.damage
		if i==2:e.armor=3
		e.distance=g.map.distances[station]+4.95*(1.-i)
		e.prior=e.distance-.046 if i==1 else e.distance
		g._position(e)
		if not check(g._valid(t,e),e.type+" target"):return false
		t.angle=atan2(e.z-t.z,e.x-t.x)
		movers.append(e)
		marks.append(Vector2(e.x,e.z))
	g.phase="wave"
	app.clock=1.
	app._process(0.)
	app.clock=1.27
	app._process(0.)
	return true

func expose(frame:int):
	if not folder:return
	app.effects_layer.queue_redraw()
	await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	if not check(image.get_size()==SIZE and app.rigs.size==SIZE and app.quality.tier==2,"Expected native High"):return
	image.convert(Image.FORMAT_RGB8)
	for i in 3:
		var name_:String=movers[i].type
		var at:=Road.screen(marks[i])-Road.lift(.46 if i<2 else .72)
		var bounds:=Rect2i(Vector2i((at*1.5-Vector2(SAMPLE)*.5).round()),SAMPLE)
		if not check(Rect2i(Vector2i.ZERO,SIZE).encloses(bounds),"Offscreen load"):return
		var sink:=FileAccess.open(folder.path_join(name_+"-%d.rgb"%frame),FileAccess.WRITE)
		if not check(sink!=null,"Output unavailable"):return
		var shot:=image.get_region(bounds)
		check(shot.get_pixel(20,20)!=shot.get_pixel(142,125),name_+" live picture")
		sink.store_buffer(shot.get_data())
		sink.close()
	print("Fleet frame ",frame)
	await process_frame

func exercise():
	if not setup_board():return
	if folder:
		for n in 3:await process_frame
	await expose(0)
	for i in 3:
		var t:=posts[i]
		t.cooldown=1./t.rate
		g._hit(t,movers[i],t.damage)
	for tick in TIMES.back()+1:
		app.clock+=Game.TICK
		app.effect_pool.advance(Game.TICK,app.quality.tier)
		for t in posts:t.cooldown=maxf(0.,t.cooldown-Game.TICK)
		app._process(0.)
		if tick in TIMES:await expose(TIMES.find(tick))
	check(movers[0].hp==movers[0].max_hp-posts[0].damage,"One impact")
	check(g.wrecks.size()==1 and g.wrecks.front().id==movers[1].id,"Real wreck")
	check(movers[2].armor==2 and movers[2].hp==movers[2].max_hp,"Single plate")
