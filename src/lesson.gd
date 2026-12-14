extends Node2D
## First-run prompts on the road. The wave-two exercise borrows the real
## suspension, salvage, cable and water rules without touching the run.
const Game=preload("res://src/game.gd")
const Map=Game.Map
const HEAD=preload("res://art/fonts/barlow-900.ttf")
const BODY=preload("res://art/fonts/barlow-condensed.ttf")
const INK=Color("291d23")
const RUST=Color("853d31")
const GOLD=Color("ffc552")
const PAPER=Color("ffe7b5")
const PIPE=Color("93ede9")
@onready var app=get_parent()
var step:=""
var live:Game
var driver:Dictionary
var age:=0.
var aim:Vector2
var warn:=0.
var ticks:=0

func begin():
	if app.game.fan:
		if not app.profile.kiln_complete:
			if app.game.wave==1:step="place" if app.game.towers.size()==1 else "launch"
			elif app.game.wave==2:_quarry()
	elif not app.profile.tutorial_complete and app.game.wave==1:
		step="place" if app.game.towers.size()==1 else "launch"

func practicing() -> bool:
	return live!=null

func placed():
	if step=="place": step="launch"

func launched():
	step=""
	if app.game.fan or app.profile.tutorial_complete or app.game.wave!=2: return
	live=app.game
	var g:=Game.new(0,live.mode,live.fitting)
	g.wave=2
	g.towers=live.towers.duplicate(true)
	g.water=maxi(2,live.water)
	g.scrap=live.scrap
	g.ledger=live.ledger.duplicate()
	g.start_wave()
	g._spawn_in=300
	for tower in g.towers: tower.cooldown=300.
	app.game=g
	# Place the practice load on the same center valve used in battle.
	var bowser:=g._make_enemy(g.convoy.h,1)
	bowser.distance=g._distances[app.game.map.SPILL_SITES[1]]
	g._position(bowser)
	g._kill(bowser)
	g.events.clear()
	driver=g._make_enemy(g.convoy.s,g.convoy.s.hp)
	driver.distance=bowser.distance-1.5
	g._position(driver)
	aim=Map.screen(app.game.map.road[app.game.map.SPILL_SITES[1]])
	app.effects.clear()
	step="hook"
	age=0.
	warn=0.

# Rehearse on a spare copy of the board before dispatching train two.
# Only the bearing transfers. The player can still build or turn it again.
func _quarry():
	live=app.game
	var g:=Game.new(live.stop,live.mode,live.fitting)
	g.wave=2
	g.towers=live.towers.duplicate(true)
	g.water=live.water
	g.scrap=live.scrap
	g.ledger=live.ledger.duplicate()
	g.aim_fan(-PI/2)
	driver=g._make_enemy(g.convoy.t,g.convoy.t.hp)
	driver.distance=g.map.merge-7.7
	g._position(driver)
	app.effects.clear()
	app.cancel()
	app.game=g
	step="chalk"
	age=0.
	ticks=0
	warn=0.

func advance(dt:float):
	age+=dt
	warn=maxf(0.,warn-dt)
	if step=="chalk":
		while ticks<mini(floori(age/Game.TICK),192):
			app.game._move()
			ticks+=1
		if ticks==192:
			var cloud:Dictionary=app.game.dust.back()
			aim=Map.screen(Vector2(cloud.x,cloud.z))
			step="vent"
	elif step=="swept":
		if age>=1.45:finish()
	elif step=="hook":
		app.game.step(dt)
		if driver.tow>=0:
			step="rescue"
			age=0.
	elif step=="rescue" and age<1.15:
		app.game.step(dt)
	elif step=="take" and age<1.0:
		app.game.step(dt)
	elif step=="clear" and age>1.25:
		finish()

func click(point:Vector2):
	var g:Game=app.game
	if step=="vent" and app.aiming:
		var bearing:float=app.wind.angle(point)
		if not g.fan_covers(Map.ground(aim),bearing):
			warn=1.
			app.sound.play("error")
			return
		g.aim_fan(bearing)
		live.aim_fan(bearing)
		app.cancel()
		app.sound.play("aim_fan")
		for cloud in g.dust.duplicate():
			if g.fan_covers(Vector2(cloud.x,cloud.z),bearing):
				g.events.append({"kind":"scour","x":cloud.x,"z":cloud.z})
				g.dust.erase(cloud)
		step="swept"
		age=0.
	elif step=="rescue" and app.spilling:
		var hit:=Map.ground(point-app.layer.position)
		if app.game.map.valve(hit)==app.game.map.SPILL_SITES[1] and g.use_spill(hit):
			app.cancel()
			step="take"
			age=0.
			aim=Map.screen(Vector2(g.wrecks[0].x,g.wrecks[0].z))
		else:
			warn=1.
			app.sound.play("error")
	elif step=="take":
		var w:Dictionary=app.wreck_at(point)
		if w and g.collect(w.id):
			step="clear"
			age=0.
			app.sound.play("select")

func close():
	if live:
		app.game=live
		live=null
		app.effects.clear()
		app.cancel()
		app.overlay.snap_counters()
	driver={}
	step=""

func finish():
	var restart:=practicing()
	close()
	if app.game.fan:
		app.profile.kiln_complete=true
		app.checkpoint()
	else:app.profile.tutorial_complete=true
	app.profile.save()
	if restart and not app.game.fan:
		app.wave_intro=1.55
		app.sound.play("start")

func skip_rect() -> Rect2:
	return Rect2(1116,73,124,33)

func _focus(p:Vector2,r:float,paint:Color):
	var pulse:=sin(app.clock*5.)*3.
	for i in 4:
		var a:=PI*.5*i+.15
		draw_arc(p,r+pulse,a,a+1.27,14,INK,6)
		draw_arc(p,r+pulse,a,a+1.27,14,paint,3)

func _card(key:String):
	if not app.overlay.controls.has(key): return
	var r:Rect2=app.overlay.controls[key]
	draw_rect(r.grow(-3),INK,false,5)
	draw_rect(r.grow(-3),GOLD,false,3)
	var p:=r.get_center()
	p.y=r.position.y-6+3*sin(app.clock*6.)
	draw_colored_polygon([p,p+Vector2(-10,-12),p+Vector2(10,-12)],GOLD)

func _draw():
	if not step or app.modal: return
	var header:=""
	var task:=""
	var cue:=GOLD
	var anchor:=Vector2(791,383)
	match step:
		"place":
			if app.game.fan:
				header="01   /   HOLD THE WEIGHBRIDGE"
				if not app.chosen:
					task="Choose Spark gap to bunch the two lines of traffic."
					_card("arc")
				else:task="The marked pad reaches both grades before they join."
				_focus(Map.screen(app.game.map.sites[1]),34,GOLD)
			else:
				header="01   /   COVER THE BEND"
				if not app.chosen:
					task="Pick Stovepipe below or choose another tower."
					_card("mortar")
				else:
					task="Click open sand. The marked spot covers two turns."
				_focus(Map.screen(app.game.map.sites[2]),34,GOLD)
		"launch":
			header="01   /   FIRST SHIFT"
			task="Press Space or start the wave to meet the convoy."
			_card("launch")
		"chalk":
			header="02   /   LIME TIPPER"
			task="Its dust cuts direct ground fire beyond 3 m."
			_focus(Map.screen(Vector2(driver.x,driver.z)),34,GOLD)
		"vent":
			header="03   /   CLEAR THE SCALES"
			task="Press G or click the fan to turn it before dispatch."
			if app.aiming:
				task="Click the ring to blow the dust off the bridge." if not warn else "Cover the ring with the fan’s wedge."
				_focus(aim,32,PIPE)
			else:_focus(Map.screen(Vector2(app.game.fan.x,app.game.fan.z)),45,PIPE)
			cue=PIPE
		"swept":
			header="04   /   FAN SET"
			task="The wind also stops shoulder sprints inside the arc."
		"hook":
			header="02   /   TOW DRILL"
			task="Watch the Picker attach its cable."
			_focus(aim,55,GOLD)
		"rescue":
			header="02   /   CUT THE LINE"
			if app.spilling:
				task="Click the blue valve below the Picker." if not warn else "Aim for the pulsing valve under the Picker."
				cue=PIPE
			else:
				task="Press B or select Spillway to break the tow."
				_card("spill")
			_focus(aim,48,PIPE)
		"take":
			header="03   /   SALVAGE"
			task="Click the loose wreck to bank its scrap."
			_focus(aim,32,GOLD)
		"clear":
			header="04   /   LOAD RECOVERED"
			task="Training complete. Your water and scrap are restored."
	if live: anchor=Vector2(698,438) if app.game.fan else Vector2(370,424)
	var rect:=Rect2(anchor,Vector2(422,104))
	draw_rect(rect.grow(3),INK)
	draw_rect(rect.grow(1),RUST)
	draw_rect(rect,INK)
	draw_rect(Rect2(anchor,Vector2(7,104)),cue)
	draw_rect(Rect2(anchor+Vector2(7,0),Vector2(415,35)),cue)
	draw_string(HEAD,anchor+Vector2(19,25),header,HORIZONTAL_ALIGNMENT_LEFT,-1,22,INK)
	draw_string(BODY,anchor+Vector2(19,62),task,HORIZONTAL_ALIGNMENT_LEFT,398,19,PAPER)
	var foot:String="Practice only    /    No water spent" if live else Game.MODES[app.game.mode]+"    /    Protect the water depot through 10 waves"
	if live and app.game.fan:foot="Practice    /    Keep this aim or adjust before wave 2"
	draw_string(BODY,anchor+Vector2(19,87),foot,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("d2b29a"))
	if step not in ["clear","swept"]:
		var skip:=skip_rect()
		draw_rect(skip.grow(2),INK)
		draw_rect(skip,PAPER if skip.has_point(app.cursor) else Color("623637"))
		draw_string(BODY,skip.position+Vector2(0,23),"SKIP TRAINING",HORIZONTAL_ALIGNMENT_CENTER,skip.size.x,17,INK if skip.has_point(app.cursor) else PAPER)
