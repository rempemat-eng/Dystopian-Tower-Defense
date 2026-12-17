extends "res://src/regional/canal/play.gd"
## Three independent plays of the same convoy. Keep the lead-in and
## camera identical to make the effect of each individual cast clear.
## test/dispatch_film.sh spill|charge|blockade /tmp/film
const Issue=preload("res://src/regional/line/commission.gd")
const Pilot=preload("res://test/frontier/line/inland_pilot.gd")
const SIZE:=Vector2i(1920,1080)
var roll:=preload("res://test/film_clock.gd").new(10)
const CLIP_WAVE:=8
const LEAD_TICKS:=154
const ORDERS:={
	# key, aim frame, release frame, release position on the west approach
	"spill":[KEY_B,27,86,Vector2(-10.9,-4.95)],
	"charge":[KEY_A,49,123,Vector2(-6.35,-5.)],
	"blockade":[KEY_Z,26,80,Vector2(-9.2,-5.)]}
const START:=Vector2(-13.5,-4.60)
const FOCUS:=Vector2(-10.1,-4.15)
var frame:=-1
var bad:=false
var spell:String
var witnessed:=false
var armed:=false
var cleared:=false

func _initialize():
	call_deferred("_record")

func _issue(shift,short:bool):
	var book:=Issue.Book.new(false)
	for index in 4:book.results[book.IDS[index]]={"Standard":Vector2i(2,15)}
	if not Issue.issue(shift,book,4,short):
		push_error("Missing Regional Line order")
		bad=true

func _approach()->bool:
	# Bank enough real salvage to buy any of the three orders.
	var pilot:=Pilot.new()
	while g.phase=="build":
		if g.wave<=5:pilot.prepare(g,true)
		else:g.clear_yard()
		print("Wave ",g.wave,"  ",g.scrap," scrap  ",g.water," water")
		if not g.start_wave():return false
		var shoot:=g.wave==CLIP_WAVE
		for i in (LEAD_TICKS if shoot else 2000):
			if g.phase!="wave":break
			if not shoot:
				if g.wave<=5:pilot.act(g,true,i)
				else:
					if g.rules.prize(g):g.rules.wind(g)
					for w in g.wrecks.duplicate():g.collect(w.id)
			g.step(.1)
			elapsed+=.1
			g.events.clear()
		if shoot:return g.phase=="wave" and g.scrap>=g.spell_cost(spell)
	return false

func _record():
	root.unfocusable=true
	root.content_scale_size=Vector2i(1280,720)
	spell=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args() else "spill"
	if not ORDERS.has(spell) or root.size!=SIZE or Engine.get_write_movie_path().is_empty():
		push_error("Run spill, charge or blockade in a native 1920x1080 movie window.")
		quit(1)
		return
	prefs.auto_graphics=false
	preset=roll.quality
	line_issue=_issue
	_boot()
	if bad or not _approach():
		push_error("No funded dispatch")
		quit(1)
		return
	goto(FOCUS,2.)
	board.snap_counters()
	tick(0.)
	frame=0

func _control():
	var order:Array=ORDERS[spell]
	var point:Vector2=order[3]
	var aim:=roundi(order[1]*roll.fps/30.)
	var release:=roundi(order[2]*roll.fps/30.)
	if frame>=aim and frame<=release:
		var slide:=smoothstep(aim+.13*roll.fps,release-.4*roll.fps,frame)
		cursor=Map.screen(START.lerp(point,slide))
		if frame==aim:key(order[0])
	if frame!=release:return
	if aimed_spell!=spell:
		push_error("No spell selected at frame "+str(frame))
		bad=true
		return
	var money:=g.scrap
	click(Map.ground(cursor))
	print("Release ",frame,"    ",spell,"    ",money," -> ",g.scrap)
	if g.scrap!=money-g.spell_cost(spell) or aimed_spell:bad=true
	cursor=Vector2(-999,-999)

func _observe():
	var object:Dictionary=g.get(spell)
	if object:
		armed=true
		if spell=="blockade" and object.strength<16.:witnessed=true
		if spell=="spill":
			for e in g.enemies:
				if g._wet(e):witnessed=true
	elif armed:cleared=true
	if spell=="charge":
		for ev in slips:
			if ev.kind=="detonate":witnessed=true

func _process(_delta:float)->bool:
	if frame<0:return false
	if frame==roll.until:
		var passed:bool=not bad and (roll.front or witnessed and cleared) and g.spell_casts.get(spell,0)==1
		print("Captured ",spell," ",frame," frames   ",g.spell_casts,"   outcome ",witnessed,"   resolved ",cleared)
		audio.mute(true)
		line_issue=Callable()
		quit(int(not passed))
		return false
	if g.phase!="wave" or rigs.size!=SIZE or not is_equal_approx(lens.zoom,2.):
		push_error("Clip left the wave, framing or native output")
		quit(1)
		return false
	roll.lens(rigs,frame)
	_control()
	frame+=1
	var done:=super(1./roll.fps)
	_observe()
	return done
