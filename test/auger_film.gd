extends SceneTree
## The first Auger in the Cut's sixth wave is hit by the real Ratchet.
## No edits to health, visibility or movement. See test/dispatch_film.sh.
const Stage=preload("res://src/regional/line/linked.gd")
const Pilot=preload("res://test/frontier/line/pass_pilot.gd")
const Issue=preload("res://src/regional/line/commission.gd")
const SIZE:=Vector2i(1920,1080)
var roll:=preload("res://test/film_clock.gd").new(7)
const LEAD_TICKS:=62
const FOCUS:=Vector2(-4.25,-7.25)
var app:=Stage.new()
var frame:=-1
var bad:=false
var drill:Dictionary={}
var dug:=false
var surfaced:=false

func _initialize():
	call_deferred("_record")

func _issue(shift,short:bool):
	var book:=Issue.Book.new(false)
	book.results.deadwater={"Standard":Vector2i(2,15)}
	if not Issue.issue(shift,book,1,short):
		push_error("Missing Cut dispatch")
		bad=true

func _approach()->bool:
	var g:=app.game
	var pilot:=Pilot.new()
	while g.phase=="build":
		pilot.prepare(g,true)
		if not g.start_wave():return false
		var shoot:=g.wave==6
		for i in (LEAD_TICKS if shoot else 2000):
			if g.phase!="wave":break
			pilot.act(g,true,i)
			g.step(.1)
			app.clock+=.1
			g.events.clear()
		if shoot:
			for cab in g.enemies:
				if cab.type=="crawler" and cab.grade==0:
					drill=cab
					return drill.hp==drill.max_hp and not drill.burrowed
			return false
	return false

func _record():
	root.unfocusable=true
	root.content_scale_size=Vector2i(1280,720)
	if root.size!=SIZE or Engine.get_write_movie_path().is_empty():
		push_error("Run in a native 1920x1080 movie window.")
		quit(1)
		return
	root.add_child(app)
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.profile.set_lesson_complete(1)
	app.quality.configure(roll.quality,false)
	app._apply_graphics()
	app.stop=1
	app.mode=1
	app.commission=_issue
	app.new_run(false,[1,1,0])
	if bad or not _approach():
		push_error("No drill in the sixth wave")
		quit(1)
		return
	app.surveyor.goto(FOCUS,2.)
	for i in 14:app.surveyor.advance(.15)
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app.overlay.snap_counters()
	app.cursor=Vector2(-999,-999)
	app._process(0.)
	frame=0

func _process(_dt:float)->bool:
	if frame<0:return false
	if frame==roll.until:
		print("Captured auger ",frame," frames   dig ",dug,"   surfaced ",surfaced)
		app.sound.mute(true)
		app.commission=Callable()
		quit(int(not (dug if roll.front else surfaced)))
		return false
	if app.game.phase!="wave" or app.rigs.size!=SIZE or not is_equal_approx(app.surveyor.zoom,2.):
		push_error("Clip left the wave, framing or native output")
		quit(1)
		return false
	roll.lens(app.rigs,frame)
	app._process(1./roll.fps)
	app.overlay._process(1./roll.fps)
	if drill.burrowed and not dug:
		print("Dive ",frame,"   ",drill.hp," / ",drill.max_hp," HP")
		dug=true
	if dug and not drill.burrowed and not surfaced:
		print("Resurface ",frame,"   ",drill.hp," / ",drill.max_hp," HP")
		surfaced=true
	frame+=1
	return false
