extends "res://src/regional/canal/play.gd"
## Native game capture with sound, using the normal Regional Line dispatch.
## godot --windowed --resolution 1280x720 --fixed-fps 24 --write-movie /tmp/Ropewalk.avi -s test/spell_film.gd
const Issue=preload("res://src/regional/line/commission.gd")
const Pilot=preload("res://test/frontier/line/inland_pilot.gd")
const SIZE:=Vector2i(1280,720)
const FPS:=24
const CLIP_WAVE:=8
const LEAD_TICKS:=134
const ORDERS:=[
	# Aim frame, release frame, key and road point.
	[5,21,KEY_B,Vector2(-5.4,-5.)],
	[57,75,KEY_Z,Vector2(-11.1,-4.94)],
	[95,111,KEY_A,Vector2(-13.77,-4.53)]]
var frame:=-1
var bad:=false

func _initialize():
	call_deferred("_record")

func _issue(shift,short:bool):
	var book:=Issue.Book.new(false)
	for index in 4:book.results[book.IDS[index]]={"Standard":Vector2i(2,15)}
	if not Issue.issue(shift,book,4,short):
		push_error("Missing Regional Line order")
		bad=true

func _approach()->bool:
	# Stop buying after the fifth wave to pay for all three orders.
	# Every purchase, wreck and handover uses the campaign economy.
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
		if shoot:return g.phase=="wave" and g.scrap>=210
	return false

func _record():
	root.unfocusable=true
	if root.size!=SIZE or Engine.get_write_movie_path().is_empty():
		push_error("Run in a native 1280x720 movie window.")
		quit(1)
		return
	prefs.auto_graphics=false
	preset=1
	line_issue=_issue
	_boot()
	if bad or not _approach():
		push_error("No funded dispatch")
		quit(1)
		return
	goto(Vector2(-10.,-1.5),1.65)
	board.snap_counters()
	tick(0.)
	frame=0

func _process(delta:float)->bool:
	if frame<0:return false
	if frame==9*FPS:
		for id in ["spill","blockade","charge"]:
			if g.spell_casts.get(id,0)!=1:bad=true
		print("Recorded ",frame," frames    ",g.spell_casts,"    ",g.scrap," scrap left")
		quit(int(bad))
		return false
	if frame==0:print("Recording ",g.phase," ",rigs.size," movie dt ",delta)
	if g.phase!="wave" or rigs.size!=SIZE:
		push_error("Clip left the wave or native output")
		quit(1)
		return false
	for order in ORDERS:
		var point:Vector2=order[3]
		if frame==order[0]:
			cursor=Map.screen(point)
			key(order[2])
		if frame==order[1]:
			var id:=aimed_spell
			if not id:
				push_error("No spell selected at frame "+str(frame))
				bad=true
				continue
			var money:=g.scrap
			click(point)
			print("Frame ",frame,"    ",id,"    ",money," -> ",g.scrap)
			if g.scrap!=money-g.spell_cost(id) or aimed_spell:bad=true
			cursor=Vector2(-999,-999)
	if frame%FPS==0:print("Second ",frame/FPS,"    ",g.enemies.size()," moving")
	frame+=1
	return super(1./FPS)
