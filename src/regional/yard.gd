extends SceneTree
## Regional shift with a local yard, traffic and equipment controller.
const Notes=preload("res://src/field_notes.gd")
const Duty=preload("res://src/regional/return/duty.gd")
const Books=preload("res://src/regional/books.gd")
const Audio=preload("res://src/regional/feel/chimes.gd")
var signals=preload("res://src/regional/feel/signals.gd").new()
const Game=preload("res://src/game.gd")
const Map=preload("res://src/map.gd")
const Face=preload("res://art/fonts/barlow-condensed.ttf")
const Grade=preload("res://src/ink.gdshader")
const Ink:=Color("141e20")
const Paper:=Color("d7d0b7")
const Ochre:=Color("e4ac58")
const Jade:=Color("85c4b5")
const Rust:=Color("f18c69")
const HD:=Vector2i(1920,1080)
const LOCAL_TOOL:=Rect2(9,53,251,33)

class Stage extends "res://src/line_rigs.gd":
	const Issue=preload("res://src/regional/regions/issue.gd")
	var climate:=""
	var travellers=preload("res://src/regional/line/posts.gd").new()
	var commissioned:=false
	func travelling_eye(id:int)->Vector3:
		if not travellers.live.has(id):return Vector3.INF
		return travellers.live[id].socket(preload("res://src/regional/canal/sockets.gd").HEAD)

	func sync(game:Game,time:float):
		super.sync(game,time)
		commissioned=game.postings!=null
		if commissioned:travellers.sync(world,game,time,_quality)
		elif travellers.session>=0:
			travellers.reset(game)
			travellers.session=-1

	func footing_offset(job:String,at:Vector2)->Vector3:
		if scenery and scenery.has_method("footing_offset"):return scenery.footing_offset(job,at)
		return Vector3.ZERO

	func preview(job:String,pos:Vector2,valid:bool,strip:Dictionary={}):
		if commissioned:
			var standard:=job in Game.TYPES
			super(job if standard else "",pos,valid,strip)
			mark_post(travellers,travellers.map,"" if standard else job,pos,valid)
		else:super(job,pos,valid,strip)
		if scenery and scenery.has_method("preview_footing"):
			scenery.preview_footing(job if valid else "",pos)
			if ghost_type and valid:ghost.position+=footing_offset(job,pos)

	# Local posts have their own foundations and zoom-independent scale.
	# Keep them separate from the campaign rig pool and its scaling rules.
	var stake:Node3D
	var trade:=""
	var approved:=false
	func mark_post(shop,map,job:String,at:Vector2,valid:bool):
		var fresh:=trade!=job
		if fresh:
			if stake:stake.free()
			trade=job
			if job:
				stake=shop.post_model(job)
				world.add_child(stake)
		if not job:return
		if fresh or approved!=valid:
			approved=valid
			for part in stake.find_children("*","MeshInstance3D",true,false):
				part.material_override=green if valid else red
				part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var point:=Vector3(at.x,.02,at.y)
		if fresh or point!=stake.position:
			stake.position=point
			stake.rotation.y=shop.post_yaw(map,at)
		green.no_depth_test=valid and masked_site(at)

	func _obtain(id:int,key:String,serial:int)->Delivery:
		var rig:=super._obtain(id,key,serial)
		if climate!="" and key in ["bike","hauler","scrapper"] and not rig.has_meta("district"):
			if Issue.fit(rig.van,climate):rig.set_meta("district",climate)
			else:push_error("Cannot fit %s to %s" % [climate,key])
		return rig
	func _tower(game:Game,t:Dictionary,time:float,dt:float,joining:=false)->void:
		if t.type in Game.TYPES:super._tower(game,t,time,dt,joining)
	func _vehicle(e:Dictionary,time:float,dt:float)->void:
		if e.get("machine","")!="dredger" and e.type in ["bike","buggy","kite","hauler","crawler","scrapper","boss","tipper","flatbed","tender"]:super._vehicle(e,time,dt)
	func _wreck(w:Dictionary,key:int,time:float,joining:bool):
		if not w.get("cart",false):super._wreck(w,key,time,joining)
	func stage_local(game:Game):
		climate={"dock":"coast","thaw":"snow"}.get(game.map.id,"")
		# The production instrument knows only surveyed campaign depots.
		# Keep a detached meter for its animation API. Each trial draws
		# the actual local store in its own scenery.
		receiving=Receiving.new(Map.new(),game.reserve_id)
		receiving.site=game.map.id
		receiving.visible=false
		world.add_child(receiving)

const Board=preload("res://src/regional/ledger.gd")
const Reserve=preload("res://src/reserve.gd")
var tutor:=preload("res://src/lesson.gd").new()
var prefs:={"scale":100,"safe":false}
var speed:int:
	get:return pace
var spilling:bool:
	get:return chosen=="spill"
var modal:String:
	get:return g.phase if g and g.phase in ["won","lost"] else ("pause" if hold else "help" if guide else "")
var announcement:=0.
var gross:=0
var receipt:=0

func unit()->String:return Books.unit(g)

func earned()->int:
	var book:=g.ledger
	return book.bounty+book.salvage+book.tags+book.waves

var air=preload("res://src/regional/works_fx.gd").new()
var game:Game:
	get:return g
var effects:Array:
	get:return slips
var audio:Audio
var muted:=false
var guide:=false
var fade_hud:=false
var hud_visible:=true
# Supplied when a shift is dispatched by Main 06.
var line_home:=Callable()
var line_result:=Callable()
var line_issue:=Callable()
var back:=false
const Relief=preload("res://src/regional/relief/duty.gd")
var relief:=false
var relief_fittings=preload("res://src/regional/relief/works.gd").new()

func contract_title()->String:
	if relief:return "Second call"
	return "Back shift" if back else Books.TERMS[contract]

func dispatch_note()->String:
	if relief:return Relief.LESSONS[g.map.id][g.wave-1]
	if back:return Duty.LESSONS[g.map.id][g.wave-1]
	return instructions(g)

var fittings=preload("res://src/regional/return/works.gd").new()
var contracts_open:=true
var contract:=0
var preset:=2
var tilt:=0
var last_cue:=0.
var rigs:=Stage.new()
var board:=Board.new()
var dispatch_save:=preload("res://src/wave_start.gd").new()
var lens:=preload("res://src/surveyor.gd").new()
var difficulty:=1
var challenge:=false
var extra_time:=false
var g:Game
var elapsed:=0.
var live:=false
var hold:=false
var pause_settings:=false
var pace:=1
var cursor:=Vector2(-40,-40)
var chosen:=""
var selected:=-1
var curtain:=Sprite2D.new()
var slips:Array=[]
var note:=""
var life:=0.
var buttons:Array=[]

func make_game()->Game:return Game.new()
func entries()->Dictionary:return {}
func instructions(_game:Game)->String:return ""
func local_status(_game:Game)->String:return ""
func action(_game:Game)->void:pass

func _initialize():
	call_deferred("_boot")

func _boot():
	_mount_yard()
	audio=Audio.new(g.reserve_id)
	root.add_child(audio)
	live=true

func _mount_yard():
	root.title="Dustline   /   Main 06"
	root.add_child(rigs)
	curtain.texture=rigs.get_texture()
	curtain.centered=false
	curtain.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var varnish:=ShaderMaterial.new()
	varnish.shader=Grade
	varnish.set_shader_parameter("detail",preset)
	curtain.material=varnish
	root.add_child(curtain)
	root.add_child(air)
	board.driver=self
	tutor.hide()
	board.add_child(tutor)
	root.add_child(board)
	root.size_changed.connect(_size)
	_size()
	rigs.set_quality(preset)
	rigs.sun.shadow_enabled=preset==2 and prefs.get("shadows",true)
	_reset()

func _size():
	if not root.size.x or not root.size.y:return
	rigs.size=preload("res://src/quality.gd").native_size(root.size)
	curtain.scale=Vector2(1280,720)/Vector2(rigs.size)
	if rigs.plate and rigs.plate.resolution!=rigs.size:
		rigs.set_quality(preset)

func _reset():
	dispatch_save.forget()
	fittings.reset()
	relief_fittings.reset()
	g=make_game()
	signals.reset()
	if relief:Relief.commission(g)
	elif back:Duty.commission(g)
	Books.start(g,contract)
	if line_issue.is_valid():line_issue.call(g,back or relief)
	announcement=0.
	receipt=0
	gross=earned()
	board.reset_order()
	if audio:audio.reset_traffic()
	guide=false
	pause_settings=false
	last_cue=-1.
	if not rigs.receiving:rigs.stage_local(g)
	elapsed=0.
	pace=1
	hold=false
	selected=-1
	chosen=""
	note=""
	slips.clear()
	lens.tilt(tilt,true)
	lens.reset()
	goto(Vector2.ZERO,clampf(prefs.get("zoom",100)/100.,1.,3.))
	tick(0.)

func goto(site:Vector2,zoom:float):
	lens.goto(site,zoom)
	for i in 14:lens.advance(.15)
	rigs.set_view(lens.zoom,lens.offset)

func _process(delta:float)->bool:
	if live:
		var dt:=minf(delta,.15)
		var moving:=lens.tilt_step(dt)
		if lens.advance(dt) or moving:rigs.set_view(lens.zoom,lens.offset,lens.tilting())
		if not hold and not guide and g.phase in ["wave","build"]:tick(dt*pace)
		elif moving or not lens.offset.is_equal_approx(lens.target_offset):tick(0.)
		var inspected:int=air._inspect if not chosen and selected<0 and over_ground() else -1
		board.track_cab(g,inspected,dt)
		var reading:bool=not modal.is_empty() or chosen!="" or selected>=0 or inspected>=0 or announcement>0. or signals.amount>0 or (life>0. and note!="")
		if fade_hud and not reading:reading=board.quiet.danger(g) or pending_order()!=""
		board.quiet.step(board,dt,fade_hud,cursor,1.,reading)
		board.queue_redraw()
		audio.sync_traffic(g.enemies,pace,hold or guide)
		audio.sync_music(g.phase,hold or guide,{"dock":"coast","thaw":"salt","mill":"limekiln"}.get(g.map.id,g.map.id))
	return false

func tick(dt:float):
	var old:=g.phase
	announcement=maxf(0.,announcement-dt/maxi(1,pace))
	if dt>0.:g.step(dt)
	elapsed+=dt
	if old!=g.phase:
		Books.advance(g)
		if chosen=="spill" or g.phase!="build":_cancel()
	show_step(dt)
	if old!=g.phase:
		if g.phase=="build":
			receipt=earned()-gross
			announcement=1.95
			sound("clear")
		else:
			sound(g.phase)
			if line_result.is_valid():line_result.call(g)

func sound(cue:String):
	if audio:audio.play(cue)

func show_step(dt:float):
	signals.advance(dt/maxi(1,pace))
	air.queue_redraw()
	life-=dt
	for i in range(slips.size()-1,-1,-1):
		slips[i].age+=dt
		if slips[i].age>=slips[i].keep:slips.remove_at(i)
	for ev in g.events:
		if audio:audio.event(ev)
		if ev.kind in ["shot","shunt"]:rigs.animate(ev,elapsed)
		if ev.kind in ["shot","shunt","act","impact","leak","salvage","kill","build","upgrade","sell","spill","drop"]:
			ev.age=0.
			ev.keep={"repeater":.14,"comb":.22,"mortar":.42,"winch":.32,"sight":.16,"rack":.32}.get(ev.type,.23) if ev.kind=="shot" else (preload("res://src/road_debris.gd").duration(ev.type) if ev.kind=="impact" else .75)
			ev.duration=ev.keep
			preload("res://src/effect_pool.gd").place_on_cab(ev)
			slips.append(ev)
		if ev.kind=="leak":
			var debit:int=ev.get("lost",ev.value)
			board.pressure_loss(debit,ev.get("unit","Raider"),ev.get("forfeit",0))
			if debit:
				last_cue=elapsed
				signals.debit(debit)
				say(board.breach_receipt()+"    /    %d left"%g.water)
		if ev.kind=="salvage" and (last_cue<0 or elapsed-last_cue>1.1):say("Salvaged    +%d scrap"%ev.value)
	rigs.sync(g,elapsed)
	rigs.scenery.sync_local(g,elapsed)
	signals.sync(rigs.scenery,g)
	if rigs.climate!="":Stage.Issue.furnish(rigs,g,preset)
	g.events.clear()
	if relief:relief_fittings.sync(rigs.world,g,elapsed,preset)
	elif back:fittings.sync(rigs.world,g,elapsed,preset)
	rigs.survey(g.tower_at(selected),false)
	update_survey()
	board.queue_redraw()

func over_ground()->bool:
	if hold or guide or LOCAL_TOOL.has_point(cursor) or not Rect2(0,52,1280,568).has_point(cursor):return false
	for hit in buttons:
		if hit[0].has_point(cursor):return false
	return true

func refusal(at:Vector2)->String:
	var err:=g.site_reason(at,chosen)
	if err:return err
	var shortfall:int=g.tower_spec(chosen).cost-g.scrap
	return "Need %d more scrap"%shortfall if shortfall>0 else ""

func update_survey():
	var job:=chosen if chosen and chosen!="spill" and over_ground() else ""
	var point:Vector2=Notes.foot(g,cursor) if job else Vector2.ZERO
	var at:Vector2=g.rules.snap(g.map,point) if job else Vector2.ZERO
	var valid:=not job.is_empty() and not refusal(point)
	if rigs.commissioned:
		rigs.preview(job,at,valid,g.comb_site(at) if job=="comb" else {})
		return
	var standard:=job in Game.TYPES
	rigs.preview(job if standard else "",at,valid,g.comb_site(at) if job=="comb" else {})
	var shop=relief_fittings if job in Relief.EXTRA else (fittings if job in Duty.EXTRA else rigs.scenery)
	rigs.mark_post(shop,g.map,"" if standard else job,at,valid)

func say(msg:String):
	note=msg
	life=1.6

func command(event:InputEvent):
	if not live:return
	if preload("res://src/window_controls.gd").matches(event):
		prefs.fullscreen=not prefs.get("fullscreen",false)
		preload("res://src/window_controls.gd").set_mode(root,prefs.fullscreen)
		return
	if event is InputEventKey and (event.ctrl_pressed or event.meta_pressed):return
	board.quiet.input(board,event,1.)
	if event is InputEventMouse:cursor=event.position
	if event is InputEventKey and event.pressed and event.keycode==KEY_TAB:
		if not event.echo:key(KEY_TAB)
		return
	if not guide and lens.handle(event,cursor,cursor.y>52. and cursor.y<620.):return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:key(KEY_ESCAPE)
		if event.button_index==MOUSE_BUTTON_LEFT:
			if not guide and not hold and g.phase in ["build","wave"] and board.controls.get("view_refit",Rect2()).has_point(cursor):
				var post:Dictionary=board.ready_refit()
				if post:
					_cancel()
					selected=post.id
					sound("select")
				return
			for b in buttons:
				if b[0].has_point(cursor):
					key(b[1])
					return
			if not hold and not guide and g.phase in ["wave","build"] and cursor.y>52. and cursor.y<620.:click(Map.ground(cursor))
	if event is InputEventKey and event.pressed and not event.echo:key(event.keycode)

func _cancel():
	chosen=""
	selected=-1

func key(code:int):
	if hold and not guide:
		if code==KEY_S or (pause_settings and code==KEY_ESCAPE):
			pause_settings=not pause_settings
			return
		if pause_settings and code==KEY_L:
			if preset==2:
				prefs.shadows=not prefs.get("shadows",true)
				rigs.sun.shadow_enabled=prefs.shadows
			return
		if pause_settings and code not in [KEY_M,KEY_G,KEY_F8,KEY_T,KEY_P]:return
	if code==KEY_F8 and not guide and g.phase in ["wave","build"]:
		fade_hud=not fade_hud
		board.quiet.wake(board)
		board.queue_redraw()
		return
	if code==KEY_B and not guide and line_home.is_valid() and (hold or g.phase in ["won","lost"]):
		line_home.call()
		return
	if code==KEY_M:
		muted=not muted
		if audio:audio.mute(muted)
		return
	if code==KEY_H or (guide and code==KEY_ESCAPE):
		guide=not guide
		lens.stop()
		update_survey()
		return
	if guide:return
	if code==KEY_T:
		tilt=(tilt+1)%3
		lens.tilt(tilt)
		return
	if code==KEY_G:
		preset=(preset+1)%3
		# Match the campaign. Let a parked Medium or Low lens cache native
		# colour plus depth. Full dynamic shadows invalidate it every frame.
		rigs.sun.shadow_enabled=preset==2 and prefs.get("shadows",true)
		rigs.set_quality(preset)
		curtain.material.set_shader_parameter("detail",preset)
		return
	if code==KEY_X:pace=3-pace
	if code==KEY_Y and (hold or g.phase=="lost") and dispatch_save.restore(g):
		hold=false
		_cancel()
		slips.clear()
		signals.reset()
		announcement=0.
		last_cue=-1.
		gross=earned()
		receipt=0
		elapsed=dispatch_save.clock
		pace=1
		board._run_id=-1
		board.snap_counters()
		if audio:audio.reset_traffic()
		rigs._session=-1
		show_step(0.)
		say("Wave %d restored. Adjust crews before starting."%g.wave)
		return
	if code==KEY_ENTER and (g.phase in ["lost","won"] or hold):
		_reset()
		return
	if g.phase in ["won","lost"]:return
	if not hold and code==KEY_ESCAPE and (chosen or selected>=0):
		_cancel()
		return
	if code in [KEY_P,KEY_ESCAPE]:
		hold=not hold
		pause_settings=false
		lens.stop()
		update_survey()
		return
	if hold:
		if code==KEY_O and g.overtime and g.stand_down():
			hold=false
			sound("won")
		return
	if code==KEY_N and not g.map.id in Duty.LESSONS:return
	if code==KEY_C and not contracts_open:
		say("Hold this stop first to open challenges and Overtime.")
		return
	if code in [KEY_D,KEY_C,KEY_N,KEY_K] and g.phase=="build" and g.wave==1:
		if g.ledger.spent or g.ledger.sales:
			say("Pause and restart to change the contract")
			return
		if code==KEY_D:difficulty=(difficulty+1)%3
		elif code==KEY_N or code==KEY_K:
			back=code==KEY_N and not back
			relief=code==KEY_K and not relief
			contract=0
		elif back or relief:
			say("Press "+("K" if relief else "N")+" for a full shift before choosing a contract")
			return
		else:contract=(contract+1)%3
		challenge=contract==1
		extra_time=contract==2
		_reset()
		return
	var keys:=g.tower_types()
	if code>=KEY_1 and code<KEY_1+keys.size():
		_cancel()
		chosen=keys[code-KEY_1]
		sound("select")
	match code:
		KEY_SPACE:
			if g.phase=="build":dispatch_save.take(g,elapsed)
			if g.start_wave():
				announcement=1.55
				gross=earned()
				_cancel()
				note=""
				sound("start")
		KEY_L:
			say("Scrap    /    Traffic +%d     Marks +%d     Salvage +%d     Waves +%d"%[g.ledger.bounty,g.ledger.tags,g.ledger.salvage,g.ledger.waves])
		KEY_V:
			var total:=g.clear_yard()
			if not total:say("Take loose wrecks between waves")
		KEY_J:
			if g.repair():
				say("Depot refilled    /    +1 "+unit())
				sound("build")
			else:say("No repair window on a four-wave shift" if back or relief else "Repairs from wave 5 while short of "+unit())
		KEY_F:action(g)
		KEY_W:
			_cancel()
			if challenge:say("Dry shift    /    No Spillway")
			elif g.phase!="wave":say("Open the Spillway during a wave")
			elif g.water<=g.spill_cost():say("Keep the last "+unit()+" in the depot")
			elif g.exposure()<g.spill_cost():say("No spare supply in this wave")
			elif g.charged:chosen="spill"
			else:say("Spillway resets next wave")
		KEY_S:
			if g.tower_at(selected).get("type","")!="standpipe":return
			if g.use_surge(selected):
				say("Surge    /    1 "+unit()+" used")
				sound("spill")
			else:say("Needs a target, a ready valve and 2 "+unit())
		KEY_R:
			if g.toggle_reel(selected):
				var active:bool=g.tower_at(selected).reel
				say("Reel on    /    Pull loose wrecks within reach" if active else "Reel off    /    Collect wrecks by hand")
				sound("select")
		KEY_DELETE,KEY_BACKSPACE:
			var post:=g.tower_at(selected)
			if post and g.sell(selected):
				paint("sell",post)
				_cancel()

		KEY_Q,KEY_E,KEY_U,KEY_I:
			var t:=g.tower_at(selected)
			if t:
				if g.upgrade(selected,int(code in [KEY_E,KEY_I]) if t.level==1 else t.branch):
					paint("upgrade",t)
				else:say("Check scrap and crew level")
		KEY_TAB:
			var t:=g.tower_at(selected)
			if t:g.set_priority(t.id,Game.PRIORITIES[(Game.PRIORITIES.find(t.priority)+1)%Game.PRIORITIES.size()])

func paint(kind:String,t:Dictionary):
	g.events.append({"kind":kind,"x":t.x,"z":t.z,"value":0})

func wreck_at(point:Vector2)->Dictionary:
	var best:={}
	var distance:=INF
	for w in g.wrecks:
		var view:Dictionary=rigs.scenery.wreck_view(w)
		var offset:=point-Map.actor(view)
		var score:=Map.wreck_score(view,offset)
		# The local ticket is wider and slightly lower than the route stamp.
		if Rect2(-14,2,37,20).has_point(offset):score=offset.length_squared()
		if score<distance:
			distance=score
			best=w
	return best

func spill_refusal(point:Vector2)->String:
	if g.water<=g.spill_cost():return "Keep the last "+unit()+" in the depot"
	if g.exposure()<g.spill_cost():return "No spare supply in this wave"
	if not g.map.spill_site(point):return "Choose a road or drain"
	return ""

func click(at:Vector2):
	note=""
	if chosen=="spill":
		if g.use_spill(at):_cancel()
		else:say(spill_refusal(at))
		return
	if chosen:
		at=Notes.foot(g,Map.screen(at))
		if g.build(at,chosen):
			paint("build",g.towers.back())
			selected=g.towers.back().id
			chosen=""
		else:
			say(refusal(at))
		return
	var w:=wreck_at(Map.screen(at))
	if w:
		if not g.collect(w.id):say("Load already claimed")
		return
	selected=-1
	for t in g.towers:
		if at.distance_to(Vector2(t.x,t.z))<1.21 or at.distance_to(Vector2(t.x,t.z)-Vector2(0.,1.15))<.88:
			selected=t.id
			break

func label(x:float,y:float,s:String,n:int,c:Color,width:float=-1):
	if width>0:
		while n>13 and Face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:n-=1
	board.draw_string(Face,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,n,c)

func button(at:Rect2,keycode:int,s:String,c:Color=Paper,active:=false):
	buttons.append([at,keycode])
	var hot:=at.has_point(cursor)
	var face:=board.ENAMEL if active else board.IRON
	board._enamel(at,face.lightened(.11) if hot else face,4)
	var key_name:=s.get_slice(" ",0)
	var body:=s.trim_prefix(key_name).strip_edges()
	var w:=maxf(23.,Face.get_string_size(key_name,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+9.)
	board.slab(Rect2(at.position+Vector2(5,5),Vector2(w,at.size.y-11)),board.WELL,3)
	board.label(at.position.x+5,at.get_center().y+5,key_name,15,c,w)
	var room:=floori(at.size.x-w-21)
	board.label(at.position.x+12+w,at.get_center().y+6,body,board.fit_size(body,Face,19,room),board.CHALK)

func circle(pos:Vector2,r:float,ink:Color):
	var step:=TAU/80
	for i in range(0,80,2):
		board.draw_line(Map.screen(pos+Vector2.from_angle(i*step)*r),Map.screen(pos+Vector2.from_angle((i+1)*step)*r),ink,1.4,true)

static func valve_tag(job:String)->String:
	return "VENT" if job=="flush" else "THAW"

func pending_order()->String:
	# A brief chance to interrupt a machine takes precedence over routine receipts.
	if g.phase=="wave" and not (back or relief):
		for cab in g.enemies:
			if cab.get("valve",0.)>0. or (cab.type=="shop" and cab.get("warning",0.)>0.):
				return instructions(g)
	return ""

func draw_hud():
	if not g:return
	buttons.clear()
	if g.spill:circle(Vector2(g.spill.x,g.spill.z),g.spill.radius,Jade)
	if not hud_visible:return
	for e in g.enemies:
		var p:=Map.actor(e)-Map.lift(2.58 if e.get("windborne",false) else 1.28)
		if e.get("windborne",false) and p.y<82. and p.y> -80.:p.y=82.
		if e.type=="kite":
			p=Map.actor(e)-Vector2(0,air._gauge_lift(e,rigs.instances.get(e.id)))
		if e.hp<e.max_hp or e.type in ["boss","press","boiler","shop"]:
			board.draw_line(p-Vector2(10,0),p+Vector2(10,0),Ink,4)
			board.draw_line(p-Vector2(10,0),p+Vector2(20.*e.hp/e.max_hp-10,0),Paper,1.6)
		var urgent:float=e.get("service_left",0.)
		var marker:="PATCH" if urgent>0. else ""
		if e.get("valve",0.)>0.:
			urgent=e.valve
			marker=valve_tag(e.type)
		if e.type=="shop" and e.warning>0.:
			urgent=e.warning
			marker="HOLD"
		if urgent>0.:marker+="  %.1f s"%urgent
		elif e.get("cover",0.)>0.:marker="FELT"
		elif e.get("bolt",0.)>0.:marker="SPRINT"
		elif e.type=="bladder" and e.get("unfolded",false):marker="−4"
		elif e.get("shielded",false):marker="HULL"
		elif e.type=="sled" and e.speed>7.:marker="SKATE"
		if marker:
			var span:=maxf(40.,Face.get_string_size(marker,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+12.)
			Notes.tag(board,Rect2((p-Vector2(span*.5,25)).round(),Vector2(span,21)),marker,Notes.Loss if urgent else Notes.Amber)
		if e.get("called",0.)>0.:
			# A short stroke beside the cab marks a shared sighting.
			var tag:=p+Vector2(14,0)
			board.draw_line(tag,tag+Vector2(4,-7),Ink,4.)
			board.draw_line(tag,tag+Vector2(4,-7),Jade,2.)
	for w in g.wrecks:
		var p:=Map.actor(rigs.scenery.wreck_view(w))+Vector2(-10,18)
		Notes.tag(board,Rect2((p-Vector2(8,16)).round(),Vector2(38,22)),"+%d"%w.value,Notes.Amber)
	var selected_post:=g.tower_at(selected)
	var message:String=dispatch_note()
	if chosen and chosen!="spill":
		var pos:Vector2=Notes.foot(g,cursor)
		var spec:=g.tower_spec(chosen)
		message=spec.description.replace("one water","one "+unit())
		if over_ground():
			var err:=refusal(pos)
			var at:Vector2=g.rules.snap(g.map,pos)
			circle(at,spec.range,Rust if err else Paper)
			if err:message=err
	if chosen=="spill":
		message="Choose a road or drain. Keep the last "+unit()+" in reserve."
		if over_ground():
			var point:=Map.ground(cursor)
			var err:=spill_refusal(point)
			if err:message=err
			else:
				var slot:=g.map.valve(point)
				var drain:=slot>=0
				var radius:=g.spill_radius(drain)
				circle(g.map.road[slot] if drain else point,radius,Paper)
				message="%s    /    %s radius    /    %d seconds    /    −%d %s"%[
					"Drain" if drain else "Road",board.reach_text(radius),g.spill_seconds(drain),g.spill_cost(),unit()]
	if selected_post:
		circle(Vector2(selected_post.x,selected_post.z),selected_post.range,Paper)
		var spec:=g.tower_spec(selected_post.type)
		var terms:="  /  %s  /  Tab changes target"%selected_post.priority if not selected_post.get("detector",false) else ""
		message="%s%s     ·     %s"%[spec.name,terms,spec.description.replace("one water","one "+unit())]
	if g.phase=="build" and not selected_post and not chosen and (not note or life<=0.):
		message=Books.preview(g)
	if chosen and chosen!="spill" and not guide and not hold:
		Notes.pads(board,g,chosen,cursor)
		if over_ground():
			var why:=refusal(Notes.foot(g,cursor))
			if why:
				var width:=ceilf(Face.get_string_size(why,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)+16.
				var offset:=Vector2(clampf(cursor.x-width*.5,6.,1274.-width),clampf(cursor.y+23.,98.,583.))
				Notes.tag(board,Rect2(offset,Vector2(width,22)),why,Notes.Loss)
	if not live:board.snap_counters()
	board.top_bar()
	board.dock()
	var grade:String=Books.MODES[difficulty]+"    /    "+contract_title()
	var initial:bool=g.phase=="build" and g.wave==1 and not g.ledger.spent and not g.ledger.sales
	button(LOCAL_TOOL,KEY_F,"F    "+local_status(g),Jade,true)
	if g.phase=="build" and not chosen and not selected_post:
		var road_text:String=dispatch_note()
		if initial:
			button(Rect2(270,53,123,33),KEY_D,"D   "+Books.MODES[difficulty],Paper)
			if contracts_open and not (back or relief):button(Rect2(400,53,135,33),KEY_C,"C   "+Books.TERMS[contract],Ochre)
			if g.map.id in Duty.LESSONS and not relief:
				button(Rect2(1036,53,112,33),KEY_N,"N   Full shift" if back else "N   Back shift",Jade,back)
			if not back:
				var all_room:=relief or not g.map.id in Duty.LESSONS
				button(Rect2(1036 if all_room else 1152,53,230 if all_room else 117,33),KEY_K,
					"K   Return to full duty" if relief else ("K   Second call   /   4 waves" if all_room else "K  Second call"),Jade,relief)
			if challenge:road_text="Dry shift. No Spillway for all ten waves. Guard the "+unit()+" supply."
			elif extra_time:road_text="Overtime. Hold out as long as you can. Pause between waves to stand down."
			message="Defend the depot for %d waves. Raiders take %s. At zero you lose."%[g.waves.size(),unit()]
		elif g.yard_ready():button(Rect2(264,53,193,33),KEY_V,"V   Take loose scrap",Ochre)
		if g.wave>=Game.REPAIR_WAVE and g.repairs<g.repair_limit():
			button(Rect2(1063,53,202,33),KEY_J,"J   +1 %s    −%d"%[unit(),g.repair_cost()],Jade)
		if announcement<=0.:
			var x:=(404 if back or relief or not contracts_open else 545) if initial else (465 if g.yard_ready() else 270)
			var span:=minf((1030 if initial else 1053)-x,Face.get_string_size(road_text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+22.)
			board.slab(Rect2(x,53,span,32),board.WELL)
			label(x+10,75,road_text,18,Paper,span-20)
	if not selected_post and not chosen and not guide and not hold and g.phase in ["build","wave"]:
		board.spend_receipt()
	signals.draw(self,selected_post)
	if board.controls.get("reserve",Rect2()).has_point(cursor):
		message=board.reserve_hint()
	elif board.last_hover:
		var vehicle:Dictionary=board.last_hover
		message="%s    /    %s    /    %d HP"%[board.vehicle_name(vehicle),board.gate_terms(vehicle,g.water,g.reserve_id,g),roundi(vehicle.hp*g.dispatch().scale)]
	elif note and life>0. and not chosen:message=note
	elif selected_post and board.controls.get("surge",Rect2()).has_point(cursor):
		message="S    /    Surge costs 1 "+unit()+"    /    Push traffic into open road    /    "+board.surge_state(selected_post)
	elif not chosen and not selected_post:
		if g.phase=="wave" and board.cab_hint and over_ground():message=board.cab_hint
		for key in g.tower_types():
			if board.controls.get(key,Rect2()).has_point(cursor):
				message=g.tower_spec(key).description.replace("one water","one "+unit())
	board.box(0,622,1280,28,board.WELL)
	board.box(0,622,1280,1,board.EDGE)
	board.label(14,641,g.map.title.to_upper(),16,board.CHALK,-1,board.heavy)
	var divider:=roundi(board.heavy.get_string_size(g.map.title.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)+28
	board.box(divider,628,1,16,board.RULE)
	var warning:=pending_order()
	label(divider+13,642,warning if warning else message,18,Ochre if warning else Paper,1018-divider)
	label(1050,642,grade,16,Jade,210)
	if board.showing_breach() and not guide:board._last_draw()
	elif guide or hold or g.phase in ["won","lost"]:panel()

func panel():
	buttons.clear()
	board.draw_rect(Rect2(0,0,1280,720),Color("0d121597"))
	if guide:
		board._fascia(Rect2(143,73,992,570),"FIELD GUIDE",g.map.title.to_upper())

		button(Rect2(970,562,132,41),KEY_H,"H   Close",Ochre)
		var salvage:="Click wrecks for scrap." if "winch" not in g.tower_types() else "Click wrecks or press R on a Tow hook to reel them in."
		var loss_note:String=board.limit_note() if g.limited() else "Each arrival costs "+unit()+"."
		label(178,169,("Hold four waves. " if back or relief else "Hold ten waves. ")+loss_note+" "+salvage+" Del sells the selected post.",21,Jade,913)
		var y:=206
		var pages:=entries()
		if relief:pages.merge(Relief.CARDS[g.map.id])
		elif back:pages.merge(Duty.CARDS[g.map.id])
		var pitch:=mini(36,roundi(308./pages.size()))
		for name_ in pages:
			label(178,y,name_,20,Ochre,160)
			label(355,y,pages[name_],19,Paper,743)
			y+=pitch
		label(178,520,"Stars     /     Hold the depot     ·     Keep %d %s     ·     %s"%[g.map.star_water,unit(),g.map.objective.to_lower()],20,Jade)
		var spill_hint:="Dry shift    No Spillway" if challenge else "W    Spill on a road once per wave"
		var repairs:="" if back or relief else "       J    Buy "+unit()+" from wave 5"
		label(178,559,spill_hint+"       V    Collect between waves"+repairs+"       Tab    Change target",19,Paper,919)
		label(178,588,"G    Graphics      T    Tilt      M    Audio      P    Pause      X    Speed      F    Local equipment      Esc    Cancel",19,Paper,760)
		return

	var title:="SETTINGS" if pause_settings else "PAUSED" if hold else ("DEPOT HELD" if g.water else "DEPOT DRY")
	if g.overtime and g.phase=="won":title="STOOD DOWN"
	board._fascia(Rect2(313,185,654,350),title,g.map.title.to_upper(),board.RUST if not g.water else board.IVORY)
	label(353,287,"%s    /    %s    /    Wave %02d    /    %d %s"%[contract_title(),Books.MODES[difficulty],g.wave,g.water,unit()],22,Jade)
	if pause_settings:
		button(Rect2(353,318,170,44),KEY_G,"G  "+["Low","Medium","High"][preset],Ochre)
		button(Rect2(533,318,191,44),KEY_T,"T  "+["Standard","Overhead","Low"][tilt],Jade)
		button(Rect2(734,318,188,44),KEY_M,"M  Audio off" if muted else "M  Audio on")
		button(Rect2(353,375,276,43),KEY_F8,"F8   Fade HUD "+("on" if fade_hud else "off"),Jade,fade_hud)
		if preset==2:button(Rect2(641,375,281,43),KEY_L,"L   Cast shadows "+("on" if rigs.sun.shadow_enabled else "off"),Paper)
		else:label(650,402,"Shadows on High only",20,Paper,270)
		button(Rect2(353,445,569,46),KEY_ESCAPE,"Esc   Back to pause",Jade,true)
		return
	if hold:
		button(Rect2(353,313,280,46),KEY_P,"P   Resume",Jade,true)
		if dispatch_save.ready(g):button(Rect2(646,313,276,46),KEY_Y,"Y   Retry from this wave",Ochre)
		elif g.overtime and g.wave>1 and g.phase=="build":
			button(Rect2(646,313,276,46),KEY_O,"O   Stand down",Rust)
		else:label(665,342,"Planning wave %02d"%g.wave,20,Paper,249)
		button(Rect2(353,371,280,46),KEY_S,"S   Settings")
		button(Rect2(646,371,276,46),KEY_H,"H   Field guide")
		button(Rect2(353,429,280,46),KEY_ENTER,"Enter   Restart stop",Paper)
		if line_home.is_valid():
			button(Rect2(646,429,276,46),KEY_B,"B   Leave for the line",Jade)
			label(353,510,"Leaving ends this attempt and clears its wave backup.",19,Paper,569)
		return
	else:
		var result:=g.run_summary()
		var outcome:="%d of 3 stars   /   %s"%[result.stars,g.map.objective.to_lower()]
		if g.challenge:outcome="Dry shift   /   No Spillway"
		if g.overtime:outcome="Overtime   /   %d waves held"%(g.wave-1)
		if not g.water:outcome=board.loss_reason()
		label(353,334,outcome,23,Ochre,570)
		label(353,373,"%d %s left    /    %d scrap recovered"%[g.water,unit(),g.ledger.salvage],21,Paper)
		if result.best:label(353,405,"Best crew    /    "+g.tower_spec(result.best.type).name,20,Paper)
		button(Rect2(353,445,280,46),KEY_H,"H   Field guide",Jade)
	if dispatch_save.ready(g):
		button(Rect2(646,445,276,46),KEY_Y,"Y   Retry from this wave",Ochre)
		button(Rect2(353,497,569,30),KEY_ENTER,"Enter   Restart shift",Paper)
	else:button(Rect2(646,445,276,46),KEY_ENTER,"Enter   Restart shift",Ochre)
	if line_home.is_valid():
		button(Rect2(470,546,340,42),KEY_B,"B   Leave shift for the regional line" if hold else "B   Back to the line",Jade)
