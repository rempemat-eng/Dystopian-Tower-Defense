extends Node2D
## The Pass starts with two live waves. In separate training and the
## local equipment lessons the player can practise on a borrowed board.
const Game=preload("res://src/game.gd")
const Map=Game.Map
const COAST_TOWER:="repeater"
const OBJECTIVE:="PROTECT THE WATER DEPOT"
const LAUNCH:="Press Space or click Start wave when you’re ready."
# Surveyed positions for the crossing, quarry merge and rail approach.
# The Works uses a separate off-grid firing position below the flyover.
const FIRST_SITE:={"deadwater":2,"limekiln":10,"salt":8}
const HEAD=preload("res://art/fonts/barlow-900.ttf")
const BODY=preload("res://art/fonts/barlow-condensed.ttf")
const HUD=preload("res://src/hud.gd")
const INK=HUD.INK
const GOLD=HUD.GOLD
const PAPER=HUD.PAPER
const PIPE=HUD.AQUA
@onready var app=get_parent()
var step:=""
var spill_intro:=false
var live:Game
var driver:Dictionary
var age:=0.
var _aim_ground:Vector2
var aim:Vector2:
	get:
		# Follow the moving driver while aiming the lesson's spill. Once
		# freed the next lesson cue can point to the wreck itself again.
		if step in ["release","rescue"]:return _project(Vector2(driver.x,driver.z))
		return _project(_aim_ground)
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
	var preferred:String={"deadwater":"mortar","coast":COAST_TOWER,"limekiln":"repeater","salt":"sight"}[g.map.id]
	if preferred in g.loadout and g.scrap>=g.tower_spec(preferred).cost:return preferred
	for key in g.loadout:
		if key not in ["flak","watch"] and g.scrap>=g.tower_spec(key).cost:return key
	for key in g.loadout:
		if g.scrap>=g.tower_spec(key).cost:return key
	return ""

# Stand slightly upstream under the return deck. With smart tracking,
# the old centre lost a Tender as the light vehicles drew the first shot.
static func _lesson_site(map:Map)->Vector2:
	return Vector2(5.12,-2.53) if map.id=="coast" else map.sites[FIRST_SITE[map.id]]

func first_site(map:Map) -> Vector2:
	var anchor:Vector2=_lesson_site(map)
	if not app or step!="place" or map!=app.game.map:return anchor
	var key:String=app.chosen if app.chosen else suggestion(app.game)
	if key.is_empty():return anchor
	return working_site(app.game,key)

func working_site(g:Game,key:String)->Vector2:
	var anchor:Vector2=_lesson_site(g.map)
	if g.map.id=="coast" and key==COAST_TOWER and g.legal_site(anchor,key) and Chalk.covers(g,key,anchor):return anchor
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
	if app.game.line_contract==3 or app.game.reserve_id!="water" or app.game.challenge or app.game.overtime or practicing() or app.profile.lesson_complete(app.game.stop):return
	if app.game.wave==1:
		step="place" if app.game.towers.size()==1 else "launch"
	elif app.game.wave==2:
		match app.game.map.id:
			"deadwater":step="forecast"
			"limekiln":_quarry()
			"salt":_exchange()
			"coast":_coast()

func practicing() -> bool:
	return live!=null

func placed():
	if step=="place": step="launch"

# Preserve issued variants on the loan board. A traveller may have
# brought a crew that is absent from the original four-stop roster.
func _issued_copy()->Game:
	var copy:=Game.new(live.stop,live.mode,live.fitting)
	copy.loadout=live.loadout.duplicate()
	copy.spell_count=1
	copy.spell_levels=live.spell_levels.duplicate()
	copy.postings=live.postings
	if live._practices:copy.train_crews(live._practices)
	copy.waves=live.waves.duplicate(true)
	copy.convoy=live.convoy.duplicate(true)
	copy.wave=2
	copy.towers=live.towers.duplicate(true)
	return copy

func launched():
	# The campaign uses a real wreck in live traffic. Preserve the
	# loan-board practice for a requested standalone rehearsal.
	if app.game.line_contract==3:return
	if app.game.postings and app.game.map.id=="deadwater" and app.game.wave==2 and step=="forecast":
		finish()
		return
	# Keep the skip target on watch while normal play takes over.
	step="traffic" if step in ["place","launch"] and app.game.map.id=="deadwater" else ""
	if app.game.challenge or app.game.overtime or app.game.map.id!="deadwater" or app.profile.lesson_complete(app.game.stop) or app.game.wave!=2:return
	live=app.game
	var g:=_issued_copy()
	g.water=live.water
	g.scrap=live.scrap+g.spill_cost()
	g.ledger=live.ledger.duplicate()
	g.start_wave()
	g._spawn_in=300
	for tower in g.towers: tower.cooldown=300.
	app.game=g
	# The return leg runs through the centre of the crossing. Put the
	# load a little upstream to keep the Picker on the first approach.
	var bowser:=g._make_enemy(g.convoy.h,1)
	bowser.distance=g._distances[Map.Pass.CROSSING.x-8]
	g._position(bowser)
	g._kill(bowser)
	g.events.clear()
	driver=g._make_enemy(g.convoy.s,g.convoy.s.hp)
	driver.distance=bowser.distance-1.5
	g._position(driver)
	_aim_ground=Vector2(bowser.x,bowser.z)
	app.effects.clear()
	step="hook"
	age=0.
	warn=0.


# Rehearse on a spare copy of the board before dispatching train two.
# Never move, fire or spend resources on the saved board.
func _practice_board() -> Game:
	app._overview()
	live=app.game
	var g:=_issued_copy()
	g.water=live.water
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
	if live.line_contract>=0:
		g.line_contract=live.line_contract
		g.rules.commission_cycle(g)
	else:g.aim_fan(-PI/2)
	driver=g._make_enemy(g.convoy.t,g.convoy.t.hp)
	driver.distance=g.map.merge-7.7
	g._position(driver)
	step="watch_fan" if live.line_contract>=0 else "chalk"

func _exchange():
	var g:=_practice_board()
	g.start_wave()
	var load:=g._make_enemy(g.convoy.h,1)
	load.distance=g.map.distances[g.map.equipment.crossings[1]]-8.
	g._position(load)
	g._kill(load)
	g.events.clear()
	# The exercise funds its own cast, even when the player has no scrap.
	g.scrap=live.scrap+g.spill_cost()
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
	# Keep the pump cue in open water, clear of the first truck.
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

func _covers_driver(g:Game,p:Vector2)->bool:
	return Game._in_range(driver,{"x":p.x,"z":p.y},g.spill_radius())

func _release(point:Vector2):
	var g:Game=app.game
	var p:=Map.ground(point-app.layer.position)
	# Check coverage before spending the practice release.
	if not _covers_driver(g,p) or not g.use_spill(p):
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
	elif step=="watch_fan":
		# The same movement clock drives the loan-board extractor,
		# both tipper trails and the hand-off between benches.
		while ticks<floori(age/Game.TICK):
			if ticks==roundi(3.2/Game.TICK):
				var tip:Dictionary=app.game.convoy.t
				driver=app.game._make_enemy(tip,tip.hp,1)
				driver.distance=app.game.map.merge-9.
				app.game._position(driver)
			app.game._move()
			ticks+=1
		if age>=6.8:finish()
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
	elif step=="clear" and age>1.:
		_refit()
	elif step=="paid" and age>1.8:
		finish()

# This watch belongs to the workshop. Even a player who sold or
# upgraded the issued Ratchet can try both transactions without
# touching the waiting wave, its reserve, branch book or salvage.
var refund:=0
func _refit():
	var copy:=Game.new(0,live.mode)
	copy.wave=2
	copy.loadout=["repeater","comb","mortar","winch"]
	copy.issue_field_tiers()
	app.game=copy
	app.cancel()
	app.effects.clear()
	app._play_view(165)
	_aim_ground=copy.map.start_site
	app.overlay.snap_counters()
	step="inspect"

func refit_action(key:String)->bool:
	if step not in ["refit","trade"] or app.selected!=1:return false
	var g:Game=app.game
	var post:=g.tower_at(1)
	if step=="refit" and key in ["upgrade","alternate"]:
		if key=="alternate" and post.stage!=3:return true
		var cost:int=post.upgrade_cost
		if g.upgrade(1,int(key=="alternate")):
			app.transaction("upgrade",post,-cost)
			if post.stage==4:
				refund=post.refund
				step="trade"
			g.sightings.clear()
		return true
	if step=="trade" and key=="sell" and g.sell(1):
		app.transaction("sell",post,refund)
		app.cancel()
		age=0.
		step="paid"
		return true
	if key=="close":
		app.cancel()
		return true
	return false

func click(point:Vector2):
	var g:Game=app.game
	if step in ["inspect","refit","trade"]:
		if app.tower_at_pixel(point)==1:
			app.selected=1
			if step=="inspect":step="refit"
			app.sound.play("select")
		return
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
		if _covers_driver(g,hit) and g.use_spill(hit):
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
	spill_intro=false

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

func short_prompts()->bool:
	return app.game.postings!=null and not app.has_method("end_rehearsal")

func _draw():
	_visible_plates.clear()
	if not step or app.modal: return
	_focus_area=Rect2()
	_skip()
	if step=="traffic":return
	var header:=""
	var task:=""
	var note:=""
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
				header=OBJECTIVE
				key=suggestion(app.game)
				if not key:task="Sell a post or save scrap for a crew."
				else:
					task=HUD.Words.line("Try {crew} at the marked site.",{"crew":HUD.Words.text(app.game.tower_spec(key).name)})
					if key=="mortar" and app.game.stop==0:task="Try Stovepipe or Ratchet at the crossing."
					elif salt and key=="sight":task="Try Long sight on the bank by the tracks."
					elif app.game.fan and key=="repeater":task="Try a Ratchet where the quarry roads meet."
					elif coast and key==COAST_TOWER:task="Cover the lower road beside the bridge."
					_card(key)
			else:
				header="01   /   "+app.game.tower_spec(key).name.to_upper()
				if key=="flak":task="Cover the flight path to hit Gliders."
				elif key=="comb":task="Put the shed by the road to slow passing trucks."
				elif key=="standpipe" and app.game.map.equipment.has("pressure"):
					task="Build where a pipe can reach the main."
				elif salt and app.game.map.equipment.has("free_ground"):task="Place the crew on a marked salt bank."
				elif salt:task="Put the crew on pad %02d to cover the lane."%(app.game.map.sites.find(site)+1)
				elif key=="watch":task="Mark vehicles where another crew can hit them."
				elif key=="pitch":task="Burn a group at a bend before it reaches a wreck."
				elif key=="winch":task="Hold the truck with the biggest load."
				elif coast and key==COAST_TOWER:task="The ring covers bank 2 and the deck above."
				elif app.game.fan:task="Cover the two roads before they meet."
				elif key=="mortar":
					task="Place it in the ring to cover both passes."
					note="Stovepipe hits groups. Ratchet tracks fast Runners."
				else:task="Place at the ring to cover the road."
			if showing_ring():
				_focus(at,34,GOLD)
				var refusal:=refused_site()
				if refusal:task=refusal
			else:
				task="Press Home or 0 to bring the ring back into view."
		"launch":
			header=OBJECTIVE
			task=HUD.Words.line("Press {key} or click Start wave when you’re ready.",{"key":app.overlay.key_label("launch")})
			_card("launch")
			if app.game.stop==0:
				var orders:String=app.game.dispatch().formation
				header="INBOUND   /   %d RUNNERS    %d BUGGIES"%[orders.count("b"),orders.count("r")]
				note="Top row shows water taken. Runner  −%d    Buggy  −%d"%[app.game.convoy.b.damage,app.game.convoy.r.damage]
				_card("enemy0")
		"forecast":
			header="WAVE 02   /   %d BOWSERS"%app.game.dispatch().formation.count("h")
			task="Each tanker that gets through takes %d water."%app.game.convoy.h.damage
			note=HUD.Words.line("Press {key} to practise saving a wreck from a Picker.",{"key":app.overlay.key_label("launch")})
			_card("enemy2")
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
				task=HUD.Words.line("Press {key} or select Pump to close the passing lane.",{"key":app.overlay.key_label("tool")})
				_card("tool")
			_focus(aim,27,GOLD)
		"dry":
			header="04   /   DRY SHOULDER"
			task="The next Tender has to join the queue."
			_focus(_project(Vector2(driver.x,driver.z))-Vector2(0,8),38,GOLD)
		"repair":
			header="02   /   RECOVERY FLATBED"
			task="In 2.5 s it turns that wreck into a Buggy."
			if driver.working:_focus(aim-Vector2(10,8),85,GOLD)
			else:_focus(_project(Vector2(driver.x,driver.z)),42,GOLD)
		"release":
			header="02   /   STOP THE REPAIR"
			cue=PIPE
			if app.spilling:
				task="Click the road under the flatbed to stop the repair." if not warn else "Aim inside the blue ring to reach the flatbed."
			else:
				task=HUD.Words.line("Try {key} to free the wreck with practice scrap.",{"key":app.overlay.key_label("spill")})
				_card("spill")
			_focus(aim-Vector2(10,8),85,PIPE)
		"lift":
			header="03   /   YARD CRANE"
			if app.lifting:
				task="Click the loose wreck to bank %d scrap."%Game.WRECK_CAP if not warn else "Click the wreck inside the gold ring."
			else:
				task=HUD.Words.line("Press {key} or select Crane for a full payout.",{"key":app.overlay.key_label("tool")})
				_card("tool")
			_focus(aim,26,GOLD)
		"banked":
			header="04   /   +%d SCRAP"%Game.WRECK_CAP
			task="Leave wrecks by closed gates to hold the queue."
		"watch_fan":
			header="LIME TIPPER   /   AUTO FAN"
			task="Chalk slows tracking until the fan sweeps it away."
			cue=PIPE
			_focus(_project(Vector2(app.game.fan.x,app.game.fan.z)),48,PIPE)
		"chalk":
			header="02   /   LIME TIPPER"
			task="Dust hides the convoy from distant crews."
			_focus(_project(Vector2(driver.x,driver.z)),34,GOLD)
		"vent":
			header="03   /   CLEAR THE SCALES"
			task="Press G to aim the fan before the wave starts."
			if app.aiming:
				task="Click the ring to blow the dust off the bridge." if not warn else "Cover the ring with the fan’s wedge."
				_focus(aim,32,PIPE)
			else:
				_card("aim")
				_focus(_project(Vector2(app.game.fan.x,app.game.fan.z)),45,PIPE)
			cue=PIPE
		"swept":
			header="04   /   FAN SET"
			task="Only clear ground lets crews collect scrap for you."
		"hook":
			header="02   /   TOW DRILL"
			task="The Picker is hooking a wreck to steal its scrap."
			_focus(aim,55,GOLD)
		"rescue":
			header="02   /   CUT THE LINE"
			if app.spilling:
				task="Click the road under the Picker to cut its tow." if not warn else "Aim inside the ring to reach the Picker."
				cue=PIPE
			else:
				task=HUD.Words.line("Try {key} to free the wreck with practice scrap.",{"key":app.overlay.key_label("spill")})
				_card("spill")
			_focus(aim,48,PIPE)
		"take":
			header="03   /   SALVAGE"
			task="Click the loose wreck to bank its scrap."
			_focus(aim,32,GOLD)
		"clear":
			header="04   /   LOAD RECOVERED"
			task="Spend scrap to upgrade the spare Ratchet."
		"inspect","refit","trade":
			header="PRACTICE   /   SPARE RATCHET"
			note="Your real posts and scrap are safe. Wave 2 is waiting."
			if app.selected!=1:
				task="Select the Ratchet inside the ring."
				_focus(aim-Vector2(0,13),39,GOLD)
			elif step=="refit":
				var post:Dictionary=app.game.tower_at(1)
				_card("upgrade")
				if post.stage<3:
					task=HUD.Words.line("Press {key} to buy {step} for {cost} scrap.",{"key":app.overlay.key_label("upgrade"),"step":app.game.stage_label(post.stage+1,0),"cost":post.upgrade_cost})
					note="These upgrades last one shift. Training stamps are separate." if post.stage==1 else "After III, pick one path for this post."
				else:
					task=HUD.Words.line("{left} for longer bursts or {right} to track Gliders faster.",{"left":app.overlay.key_label("left"),"right":app.overlay.key_label("right")})
					note="Pick one path. U buys its last two upgrades."
					_card("alternate")
			else:
				task="Click Sell to get %d scrap back."%refund
				note="Selling returns 65% and frees the site. Try it here."
				_card("sell")
		"paid":
			header="PRACTICE COMPLETE   /   +%d SCRAP"%refund
			task="Back to wave 2 with your original posts and scrap." if not app.has_method("end_rehearsal") else "Training ends here. Your campaign is unchanged."
			note="Keep at least 1 water through the final wave."
	if live: anchor=Vector2(698,438) if app.game.fan else Vector2(370,424)
	if step in ["inspect","refit","trade","paid"]:anchor=Vector2(418,429)
	if salt:anchor=Vector2(762,450)
	if coast:anchor=Vector2(747,384)
	var brief:=short_prompts()
	if brief and app.game.map.id=="deadwater":
		if step=="place" and not app.chosen:
			header="PROTECT THE DEPOT   /   ZERO WATER LOSES"
			if suggestion(app.game)=="mortar":task="Put Stovepipe by the crossing to hit groups of raiders."
		elif step=="launch":
			header=app.overlay.key_label("launch")+"   /   START WAVE"
			task="Raiders at the depot take the water shown above."
			if spill_intro:
				brief=false
				note=HUD.Words.line("Optional   /   {key}   Spillway slows a queue for {cost} scrap.",{"key":app.overlay.key_label("spill"),"cost":app.game.spill_cost()})
		elif step=="forecast":
			header="WAVE 2   /   WATER TANKERS"
			task="Click a wreck for scrap before a truck crushes it."
		elif step=="place" and app.chosen=="mortar" and showing_ring() and not refused_site():
			task="Place it by the crossing to hit the same group twice."
	var size:=Vector2(422,78 if brief else 104)
	anchor=briefing_anchor(anchor,size)
	var rect:=Rect2(anchor,size)
	draw_mesh(app.overlay.plate_mesh(rect.grow(3),INK,8,_visible_plates),null)
	draw_mesh(app.overlay.plate_mesh(Rect2(anchor,Vector2(422,37)),cue,6,_visible_plates),null)
	draw_rect(Rect2(anchor+Vector2(3,40),Vector2(4,size.y-48)),cue)
	header=HUD.Words.text(header)
	task=HUD.Words.text(task)
	draw_string(HEAD,anchor+Vector2(19,25),header,HORIZONTAL_ALIGNMENT_LEFT,-1,HUD.fit_size(header,HEAD,22,389),INK)
	draw_string(BODY,anchor+Vector2(19,62),task,HORIZONTAL_ALIGNMENT_LEFT,-1,HUD.fit_size(task,BODY,19,389),PAPER)
	if brief:return
	var foot:String="Practice only    /    Your scrap is safe." if live else HUD.entry_goal(app.game)
	if step=="hook":foot="Practice    /    A wreck in the crossing slows both passes."
	if live and app.game.fan:
		foot="Watch the fan turn towards the rail grade." if step=="watch_fan" else "Practice    /    Keep this aim or adjust before wave 2"
	if coast and live:
		if step=="flood":foot="Practice    /    Tenders pass on flooded shoulders."
		elif step=="pump":foot="Practice paused    /    Dry one bank for 16 s."
		else:foot="Stranded Tenders rejoin the road at the first gap."
	if salt:
		if step=="release":foot="Practice only    /    The Union covers the Spillway cost."
		elif live:foot="Practice    /    Water, scrap and crane charges reset."
	if note:foot=note
	foot=HUD.Words.text(foot)
	draw_string(BODY,anchor+Vector2(19,87),foot,HORIZONTAL_ALIGNMENT_LEFT,-1,HUD.fit_size(foot,BODY,16,389),HUD.SUB)

func _skip():
	var skip:=skip_rect()
	draw_mesh(app.overlay.plate_mesh(skip,PAPER if skip.has_point(app.cursor) else HUD.RUST,5,_visible_plates),null)
	var caption:=HUD.Words.text("SKIP TRAINING")
	draw_string(BODY,skip.position+Vector2(0,23),caption,HORIZONTAL_ALIGNMENT_CENTER,skip.size.x,HUD.fit_size(caption,BODY,17,skip.size.x-6),INK if skip.has_point(app.cursor) else PAPER)
