extends Node2D
## First-run prompts on the road. The wave-two exercise borrows the real
## suspension, salvage, cable and water rules without touching the run.
const Game=preload("res://src/game.gd")
const Map=Game.Map
const COAST_TOWER:="repeater"
const OBJECTIVE:="KEEP RAIDERS OUT OF THE RESERVOIR"
const LAUNCH:="Press Space or click Start wave when you’re ready."
# Surveyed positions that can see both passes, both grades, the approach
# to the train crossing or the bank under the bridge, respectively.
const FIRST_SITE:={"deadwater":2,"limekiln":10,"salt":8,"coast":6}
const HEAD=preload("res://art/fonts/barlow-900.ttf")
const BODY=preload("res://art/fonts/barlow-condensed.ttf")
const HUD=preload("res://src/hud.gd")
const INK=HUD.INK
const GOLD=HUD.GOLD
const PAPER=HUD.PAPER
const PIPE=HUD.AQUA
@onready var app=get_parent()
var step:=""
var live:Game
var driver:Dictionary
var age:=0.
var _aim_ground:Vector2
var aim:Vector2:
	get:return _project(_aim_ground)
var _focus_area:=Rect2()
var warn:=0.
var ticks:=0

func _project(point:Vector2) -> Vector2:
	return Map.screen(point)+app.layer.position

# The first prompt follows the signed-out crew. A pad recommended for
# Long sight may be legal but useless for Pitch pot or Cloudburst.
const Chalk:=preload("res://src/site_survey.gd")
var _survey:=Chalk.new()

static func suggestion(g:Game)->String:
	var preferred:String={"deadwater":"mortar","coast":"repeater","limekiln":"repeater","salt":"sight"}[g.map.id]
	if preferred in g.loadout and g.scrap>=g.tower_spec(preferred).cost:return preferred
	for key in g.loadout:
		if key not in ["flak","watch"] and g.scrap>=g.tower_spec(key).cost:return key
	for key in g.loadout:
		if g.scrap>=g.tower_spec(key).cost:return key
	return ""

func first_site(map:Map) -> Vector2:
	var anchor:Vector2=map.sites[FIRST_SITE[map.id]]
	if not app or step!="place" or map!=app.game.map:return anchor
	var key:String=app.chosen if app.chosen else suggestion(app.game)
	if key.is_empty():return anchor
	return working_site(app.game,key)

func working_site(g:Game,key:String)->Vector2:
	var anchor:Vector2=g.map.sites[FIRST_SITE[g.map.id]]
	_survey.prepare(g,key)
	var best:=Vector2.INF
	var cost:=INF
	for q:Vector2 in _survey.spots:
		if _survey.quiet(g,q):continue
		var gap:=anchor.distance_squared_to(q)
		if gap<cost:
			best=q
			cost=gap
	return best if best.is_finite() else anchor

func begin():
	if app.game.reserve_id!="water" or app.game.challenge or app.game.overtime or practicing() or app.profile.lesson_complete(app.game.stop):return
	if app.game.wave==1:
		step="place" if app.game.towers.size()==1 else "launch"
	elif app.game.wave==2:
		match app.game.map.id:
			"limekiln":_quarry()
			"salt":_exchange()
			"coast":_coast()

func practicing() -> bool:
	return live!=null

func placed():
	if step=="place": step="launch"

func launched():
	step=""
	if app.game.challenge or app.game.overtime or app.game.map.id!="deadwater" or app.profile.lesson_complete(app.game.stop) or app.game.wave!=2:return
	live=app.game
	var g:=Game.new(0,live.mode,live.fitting)
	g.loadout=live.loadout.duplicate()
	g.wave=2
	g.towers=live.towers.duplicate(true)
	g.water=maxi(1+g.spill_cost(),live.water)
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
	_aim_ground=app.game.map.road[app.game.map.SPILL_SITES[1]]
	app.effects.clear()
	step="hook"
	age=0.
	warn=0.


# Rehearse on a spare copy of the board before dispatching train two.
# Never move, fire or spend resources on the saved board.
func _practice_board() -> Game:
	app._overview()
	live=app.game
	var g:=Game.new(live.stop,live.mode,live.fitting)
	g.loadout=live.loadout.duplicate()
	g.wave=2
	g.towers=live.towers.duplicate(true)
	g.water=live.water
	g.free_spill=live.free_spill
	app.effects.clear()
	app.cancel()
	app.dragging=false
	app.game=g
	age=0.
	ticks=0
	warn=0.
	return g

func _quarry():
	var g:=_practice_board()
	g.scrap=live.scrap
	g.ledger=live.ledger.duplicate()
	g.aim_fan(-PI/2)
	driver=g._make_enemy(g.convoy.t,g.convoy.t.hp)
	driver.distance=g.map.merge-7.7
	g._position(driver)
	step="chalk"

func _exchange():
	var g:=_practice_board()
	# Even a run on its last water can try the spill.
	g.water=maxi(1+g.spill_cost(),g.water)
	g.start_wave()
	var load:=g._make_enemy(g.convoy.h,1)
	load.distance=g.map.distances[g.map.SPILL_SITES[1]]
	g._position(load)
	g._kill(load)
	g.events.clear()
	g.scrap=live.scrap
	g.ledger=live.ledger.duplicate()
	driver=g._make_enemy(g.convoy.d,g.convoy.d.hp)
	driver.distance=load.distance-4.2
	g._position(driver)
	_aim_ground=Vector2(load.x,load.z)
	step="repair"

# One continuous train. The first Tender takes the flooded shoulder. At
# the pump cue the second is still approaching the mouth of pocket one.
func _coast():
	var g:=_practice_board()
	g.scrap=live.scrap
	g.ledger=live.ledger.duplicate()
	g.start_wave()
	g.rules.ticks=g.rules.START
	var mouth:float=g.map.distances[g.map.equipment.pockets[0].x]
	# One Bowser braking ahead of two nose-to-tail Buggies.
	var lead:=g._make_enemy(g.convoy.h,g.convoy.h.hp)
	lead.distance=mouth+4.58
	g._position(lead)
	Game._slow(lead,.5,7.)
	for key in ["r","r","t"]:
		var rear:=g._make_enemy(g.convoy[key],g.convoy[key].hp)
		rear.distance=lead.distance-Game._gap(rear,lead)
		g._position(rear)
		lead=rear
	driver=lead
	# Point to unobstructed water. The grate is under the front truck.
	var bank:int=g.map.equipment.pockets[0].x+8
	var outward:=g.map.road[bank].direction_to(g.map.road[bank+1]).orthogonal()
	_aim_ground=g.map.road[bank]+outward*1.72*g.map.equipment.sides[0]
	step="flood"

func _pump(point:Vector2):
	var g:Game=app.game
	var pocket:int=app.pump_target(point)
	if pocket!=0 or not g.rules.pump(g,pocket):
		warn=1.
		app.sound.play("error")
		return
	app.cancel()
	driver=g.enemies.back()
	step="dry"
	age=0.
	ticks=0
	warn=0.

func _release(point:Vector2):
	var g:Game=app.game
	var p:=Map.ground(point-app.layer.position)
	# A miss is retryable. Accept any real spill covering the crew,
	# including one snapped to the grate under the wreck.
	var site:=g.map.valve(p)
	var center:Vector2=g.map.road[site] if site>=0 else p
	if not Game._in_range(driver,{"x":center.x,"z":center.y},g.spill_radius(site>=0)) or not g.use_spill(p):
		warn=1.
		app.sound.play("error")
		return
	g._move() # The repair crew checks for water on its next movement tick.
	app.cancel()
	step="lift"
	age=0.
	warn=0.

func advance(dt:float):
	age+=dt
	warn=maxf(0.,warn-dt)
	if step in ["flood","dry"]:
		# Use the real queue and tide without spawning the regular train
		# or letting a tower destroy either example during the comparison.
		var stop:=118 if step=="flood" else 210
		while ticks<mini(floori(age/Game.TICK),stop):
			if step=="flood" and ticks==33:
				var spec:Dictionary=app.game.convoy.t
				var second:Dictionary=app.game._make_enemy(spec,spec.hp)
				var start:int=app.game.map.equipment.pockets[0].x
				second.distance=maxf(0.,app.game.map.distances[start]-5.8)
				app.game._position(second)
			app.game._move()
			ticks+=1
		if ticks==stop:
			if step=="flood":step="pump"
			else:finish()
	elif step=="repair":
		# Movement alone runs the recovery simulation. Freeze mid-repair
		# to give the player unlimited time to inspect and interrupt it.
		while ticks<floori(age/Game.TICK):
			app.game._move()
			ticks+=1
			if driver.working and driver.repair>=1.1:
				step="release"
				break
	elif step=="banked":
		while ticks<floori(age/Game.TICK):
			app.game._move()
			ticks+=1
		if age>=2.25:finish()
	elif step=="chalk":
		while ticks<mini(floori(age/Game.TICK),192):
			app.game._move()
			ticks+=1
		if ticks==192:
			var cloud:Dictionary=app.game.dust.back()
			_aim_ground=Vector2(cloud.x,cloud.z)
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
	if step=="pump" and app.lifting:
		_pump(point)
	elif step=="release" and app.spilling:
		_release(point)
	elif step=="lift" and app.lifting:
		var w:Dictionary=app.wreck_at(point)
		if w and g.rules.call("bank",g,w.id):
			app.cancel()
			step="banked"
			age=0.
			ticks=0
		else:
			warn=1.
			app.sound.play("error")
	elif step=="vent" and app.aiming:
		var bearing:float=app.wind.angle(point)
		if not g.fan_covers(_aim_ground,bearing):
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
			_aim_ground=Vector2(g.wrecks[0].x,g.wrecks[0].z)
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
	if not step:return
	var restart:=practicing()
	close()
	app.profile.set_lesson_complete(app.game.stop)
	if app.game.fan:app.checkpoint()
	app.profile.save()
	if restart:app._play_view()
	if restart and app.game.phase=="wave":
		app.wave_intro=1.55
		app.sound.play("start")
	app.training_finished.emit()

func skip_rect() -> Rect2:
	return Rect2(1116,73,124,33)

func _focus(p:Vector2,r:float,paint:Color):
	_focus_area=Rect2(p,Vector2.ZERO).grow(r+10)
	var pulse:=sin(app.clock*5.)*3.
	for i in 4:
		var a:=PI*.5*i+.15
		draw_arc(p,r+pulse,a,a+1.27,14,INK,6,true)
		draw_arc(p,r+pulse,a,a+1.27,14,paint,3,true)

func _card(key:String):
	if not app.overlay.controls.has(key): return
	var r:Rect2=app.overlay.controls[key]
	draw_rect(r.grow(-3),INK,false,5)
	draw_rect(r.grow(-3),GOLD,false,3)
	var p:=r.get_center()
	var dir:=1 if p.y<360 else -1
	p.y=(r.end.y if dir>0 else r.position.y)+dir*(6+3*sin(app.clock*6.))
	draw_colored_polygon([p,p+Vector2(-13,dir*14),p+Vector2(13,dir*14)],INK)
	draw_colored_polygon([p+Vector2(0,dir*3),p+Vector2(-8,dir*12),p+Vector2(8,dir*12)],GOLD)

var _visible_plates:Array[ArrayMesh]=[]

func showing_ring()->bool:
	if step!="place":return false
	var at:=_project(first_site(app.game.map))
	return Rect2(22,70,1236,505).has_point(at) and app.on_board(at)

# A placement drill owns the only available hint line. Use the same
# refusal as the shop while leaving the original ring and goal visible.
func refused_site()->String:
	if step!="place" or not app.chosen or not app.on_board(app.cursor):return ""
	var point:=Map.ground(app.cursor-app.layer.position)
	var reason:String=app.game.site_reason(point,app.chosen)
	if not reason:
		var at:Vector2=app.game.rules.snap(app.game.map,point)
		var strip:Dictionary=app.game.comb_site(at) if app.chosen=="comb" else {}
		reason=Chalk.caution(app.game,app.chosen,at,strip)
	if not reason:return ""
	var line:=reason+". Try the ring."
	return line if BODY.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x<=398 else reason

# Reserve both the first order and the painted gate. A left/right flip
# alone put the card directly across the entrance at the play camera.
func briefing_anchor(anchor:Vector2,size:Vector2)->Vector2:
	if Rect2(anchor,size).intersects(_focus_area):
		anchor.x=55 if _focus_area.get_center().x>640 else 795
	if live:return anchor
	var gate:=_project(app.game.map.DEPOT)
	var approach:=Rect2(gate-Vector2(95,150),Vector2(190,185))
	if Rect2(anchor,size).intersects(approach):
		for alternate:Vector2 in [Vector2(260,510),Vector2(598,510),Vector2(55,135),Vector2(795,135)]:
			var box:=Rect2(alternate,size).grow(8)
			if not box.intersects(approach) and not box.intersects(_focus_area):
				return alternate
	return anchor

func _draw():
	_visible_plates.clear()
	if not step or app.modal: return
	_focus_area=Rect2()
	var header:=""
	var task:=""
	var cue:=GOLD
	var anchor:=Vector2(791,383)
	var salt:bool=app.game.map.id=="salt"
	var coast:bool=app.game.map.id=="coast"
	match step:
		"place":
			var site:=first_site(app.game.map)
			var at:=_project(site)
			var key:String=app.chosen
			if not key:
				header=OBJECTIVE if app.game.stop==0 else "PROTECT THE WATER DEPOT"
				key=suggestion(app.game)
				if not key:task="Sell a post or save scrap for a crew."
				else:
					task="Try %s at the marked site."%Game.TYPES[key].name
					if key=="mortar" and app.game.stop==0:task="Try Stovepipe. Hit both roads at the crossing."
					elif salt and key=="sight":task="Try Long sight before the train gates."
					elif app.game.fan and key=="repeater":task="Try a Ratchet between the two grades."
					elif coast and key==COAST_TOWER:task="Try a second Ratchet by the bridge."
					_card(key)
			else:
				header="01   /   "+Game.TYPES[key].name.to_upper()
				if key=="flak":task="Only hits Gliders. Cover the dashed flight path."
				elif key=="comb":task="Set the shed by the road. The strip slows traffic."
				elif key=="standpipe" and app.game.map.equipment.has("pressure"):
					task="Twin chalk strokes mark a water connection."
				elif salt:task="Use pad %02d. Faint marks miss the lane centre."%(app.game.map.sites.find(site)+1)
				elif key=="watch":task="Marks targets. It needs another crew to hit them."
				elif key=="pitch":task="Cover a tight bend. Burnt wrecks pay less."
				elif key=="winch":task="Slow a heavy and reel in nearby wrecks."
				elif coast and key==COAST_TOWER:task="The ring covers bank 2 and the deck above."
				elif app.game.fan:task="Cover the two roads before they meet."
				elif key=="mortar":task="Click the ring to cover both trips through the X."
				else:task="Place at the ring to cover the road."
			if showing_ring():
				_focus(at,34,GOLD)
				var refusal:=refused_site()
				if refusal:task=refusal
			else:
				task="Press Home or 0 to bring the ring back into view."
		"launch":
			header=OBJECTIVE if app.game.stop==0 else "PROTECT THE WATER DEPOT"
			task=LAUNCH
			_card("launch")
		"flood":
			header="02   /   HIGH WATER"
			task="Watch the Tender slip past the queue on its floats."
			cue=PIPE
			_focus(_project(Vector2(driver.x,driver.z))-Vector2(0,8),38,PIPE)
		"pump":
			header="03   /   DRAIN BANK 1"
			if app.lifting:
				task="Click bank 1 or the water in the ring." if not warn else "Try the ring on the flooded left bank."
			else:
				task="Press C or select Pump to close the passing lane."
				_card("tool")
			_focus(aim,27,GOLD)
		"dry":
			header="04   /   DRY SHOULDER"
			task="One Tender is stranded. The next joins the queue."
			_focus(_project(Vector2(driver.x,driver.z))-Vector2(0,8),38,GOLD)
		"repair":
			header="02   /   RECOVERY FLATBED"
			task="In 2.5 seconds it turns that wreck into a Buggy."
			if driver.working:_focus(aim-Vector2(10,8),85,GOLD)
			else:_focus(_project(Vector2(driver.x,driver.z)),42,GOLD)
		"release":
			header="02   /   STOP THE REPAIR"
			cue=PIPE
			if app.spilling:
				task="Click the grate to soak the flatbed." if not warn else "Aim inside the blue ring to reach the flatbed."
			else:
				task="Press B or select Spillway to free the wreck."
				_card("spill")
			_focus(aim-Vector2(10,8),85,PIPE)
		"lift":
			header="03   /   YARD CRANE"
			if app.lifting:
				task="Click the loose wreck to bank %d scrap."%Game.WRECK_CAP if not warn else "Click the wreck inside the gold ring."
			else:
				task="Press C or select Crane for a full payout."
				_card("tool")
			_focus(aim,26,GOLD)
		"banked":
			header="04   /   +%d SCRAP"%Game.WRECK_CAP
			task="Lift once per wave. Keep jams near closed gates."
		"chalk":
			header="02   /   LIME TIPPER"
			task="Its dust cuts direct ground fire beyond 3 m."
			_focus(_project(Vector2(driver.x,driver.z)),34,GOLD)
		"vent":
			header="03   /   CLEAR THE SCALES"
			task="Press G or select Fan. Aim before dispatch."
			if app.aiming:
				task="Click the ring to blow the dust off the bridge." if not warn else "Cover the ring with the fan’s wedge."
				_focus(aim,32,PIPE)
			else:
				_card("aim")
				_focus(_project(Vector2(app.game.fan.x,app.game.fan.z)),45,PIPE)
			cue=PIPE
		"swept":
			header="04   /   FAN SET"
			task="In chalk, the crew works only inside the fan arc."
		"hook":
			header="02   /   TOW DRILL"
			task="Watch the Picker hook a wreck at the grate."
			_focus(aim,55,GOLD)
		"rescue":
			header="02   /   CUT THE LINE"
			if app.spilling:
				task="Click the blue grate by the Picker." if not warn else "Aim for the blue grate inside the ring."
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
	if salt:anchor=Vector2(762,450)
	if coast:anchor=Vector2(747,384)
	var size:=Vector2(422,104)
	anchor=briefing_anchor(anchor,size)
	var rect:=Rect2(anchor,size)
	draw_mesh(app.overlay.plate_mesh(rect.grow(3),INK,8,_visible_plates),null)
	draw_mesh(app.overlay.plate_mesh(Rect2(anchor,Vector2(422,37)),cue,6,_visible_plates),null)
	draw_rect(Rect2(anchor+Vector2(3,40),Vector2(4,56)),cue)
	draw_string(HEAD,anchor+Vector2(19,25),header,HORIZONTAL_ALIGNMENT_LEFT,-1,22,INK)
	draw_string(BODY,anchor+Vector2(19,62),task,HORIZONTAL_ALIGNMENT_LEFT,398,19,PAPER)
	var foot:String="Practice only    /    No water spent" if live else HUD.entry_goal(app.game)
	if step=="hook":foot="Practice    /    A wreck in the crossing slows both passes."
	if live and app.game.fan:foot="Practice    /    Keep this aim or adjust before wave 2"
	if coast and live:
		if step=="flood":foot="Practice    /    Tenders pass on flooded shoulders."
		elif step=="pump":foot="Practice paused    /    Dry one bank for 16 seconds."
		else:foot="Stranded Tenders rejoin the road at the first gap."
	if salt:
		if step=="release":foot="Practice paused    /    The flatbed has locked this wreck."
		elif live:foot="Practice    /    Water, scrap and crane charges reset."
	draw_string(BODY,anchor+Vector2(19,87),foot,HORIZONTAL_ALIGNMENT_LEFT,-1,16,HUD.SUB)
	if step not in ["clear","swept","banked","dry"]:
		var skip:=skip_rect()
		draw_mesh(app.overlay.plate_mesh(skip,PAPER if skip.has_point(app.cursor) else HUD.RUST,5,_visible_plates),null)
		draw_string(BODY,skip.position+Vector2(0,23),"SKIP TRAINING",HORIZONTAL_ALIGNMENT_CENTER,skip.size.x,17,INK if skip.has_point(app.cursor) else PAPER)
