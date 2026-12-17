extends SceneTree
const Frame=preload("res://src/window_frame.gd")
## Regional shift with a local yard, traffic and equipment controller.
const Survey=preload("res://src/survey.gd")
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
		var node=travellers.live.get(id)
		# The transfer table supplies its own rig at Ropewalk.
		if not node and scenery and scenery.has_method("gang_eye"):return scenery.gang_eye(id)
		return node.socket(preload("res://src/regional/canal/sockets.gd").HEAD) if node else Vector3.INF

	func working_tip(fx:Dictionary)->Vector3:
		if fx.type!="nest":return super(fx)
		var post=travellers.live.get(fx.tower_id)
		if not post or post.revision!=fx.level:return Vector3.INF
		return post.muzzle(fx)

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
		if scenery and scenery.has_method("survey_foot"):scenery.survey_foot(valid and job!="",pos)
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

const Radius=preload("res://src/field_radius.gd")
const Offer=preload("res://src/field_offer.gd")
const Board=preload("res://src/regional/ledger.gd")
const Reserve=preload("res://src/reserve.gd")
var tutor:=preload("res://src/lesson.gd").new()
const Profile=preload("res://src/profile.gd")
var prefs:Dictionary=Profile.DEFAULTS.duplicate()
var quality=preload("res://src/quality.gd").new()
var title_scene=null
var return_to:="pause"
var speed:int:
	get:return pace
var aimed_spell:String:
	get:return chosen if chosen in Game.Spells.IDS else ""
var spilling:bool:
	get:return chosen=="spill"
var modal:String:
	get:
		if confirming_exit:return "leave"
		if guide:return "help"
		if hold:return "settings" if pause_settings else "pause"
		return g.phase if g and g.phase in ["won","lost"] else ""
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
var remember_plate:=Callable()
var remember_access:=Callable()
const AccessPrefs=preload("res://src/access/legibility.gd")
var line_next:=Callable()
var following_stop:=""
var confirming_exit:=false
var line_result:=Callable()
var line_issue:=Callable()
var line_continue:=Callable()
const LineShifts=preload("res://src/regional/line/shifts.gd")
var back:=false
const Relief=preload("res://src/regional/relief/duty.gd")
var relief:=false
var relief_fittings=preload("res://src/regional/relief/works.gd").new()

func contract_title()->String:
	if g and g.line_contract>=0:
		if g.line_contract==3:return "Ultra %d/3"%(g.map.equipment.ultra_leg+1)
		if g.challenge:return LineShifts.CHALLENGES[board.line_index]
		return "Infinite" if g.overtime else "Campaign"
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
	AccessPrefs.configure(prefs)
	prefs.safe=prefs.colorblind
	prefs.graphics=preset
	prefs.tilt=tilt
	prefs.fade_hud=fade_hud
	quality.configure(preset,prefs.auto_graphics)
	_mount_yard()
	audio=Audio.new(g.reserve_id)
	root.add_child(audio)
	live=true

func _mount_yard():
	root.title="Dustline    /    Regional Line"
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
	rigs.size=Frame.fit(root)
	Frame.place(curtain,rigs.size)
	board.queue_redraw()
	if rigs.plate and rigs.plate.resolution!=rigs.size:
		rigs.set_quality(preset)

func _reset():
	confirming_exit=false
	dispatch_save.forget()
	fittings.reset()
	relief_fittings.reset()
	g=make_game()
	air.set_stock(g.map.id,curtain.material)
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
	# A direct view jump can happen while the clock and board are
	# stopped. Reproject the retained stage tags and live firing cues.
	if is_instance_valid(air):air.queue_redraw()

func _process(delta:float)->bool:
	if live:
		var dt:=minf(delta,.15)
		if quality.automatic and preset>0 and DisplayServer.get_name()!="headless":
			if quality.sample(Time.get_ticks_usec(),not hold and not guide and g.phase=="wave"):
				_apply_preset()
				say("Graphics switched to "+quality.NAMES[preset])
		var moving:=lens.tilt_step(dt)
		if lens.advance(dt) or moving:rigs.set_view(lens.zoom,lens.offset,lens.tilting())
		if not hold and not guide and g.phase in ["wave","build"]:tick(dt*pace)
		elif moving or not lens.offset.is_equal_approx(lens.target_offset):tick(0.)
		var inspected:int=air._inspect if not chosen and selected<0 and over_ground() else -1
		board.track_cab(g,inspected,dt)
		var reading:bool=not modal.is_empty() or chosen!="" or selected>=0 or inspected>=0 or announcement>0. or signals.amount>0 or (life>0. and note!="")
		if fade_hud and not reading:reading=board.quiet.danger(g) or pending_order()!=""
		board.quiet.step(board,dt,fade_hud,cursor,1.,reading or board.key_survey.visible)
		board.queue_redraw()
		audio.sync_traffic(g.enemies,pace,hold or guide)
		audio.sync_music(g.phase,hold or guide,g.map.id)
	return false

func tick(dt:float):
	var old:=g.phase
	announcement=maxf(0.,announcement-dt/maxi(1,pace))
	if dt>0.:g.step(dt)
	elapsed+=dt
	if old!=g.phase:
		Books.advance(g)
		if aimed_spell or g.phase!="build":_cancel()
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
		if ev.kind in ["shot","shunt","act"]:rigs.animate(ev,elapsed)
		if ev.kind in ["shot","shunt","act","impact","leak","salvage","kill","build","upgrade","sell","spill","charge","blockade","drop","detonate","breach"]:
			ev.age=0.
			ev.keep={"repeater":.14,"comb":.22,"mortar":.42,"winch":.32,"sight":.16,"rack":.32,"standpipe":.38}.get(ev.type,.23) if ev.kind=="shot" else (preload("res://src/road_debris.gd").duration(ev.type) if ev.kind=="impact" else .75)
			if ev.kind=="detonate":ev.keep=preload("res://src/spell_fx.gd").SCORCH_LIFE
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
	g.tag_mode=prefs.get("tag_mode",0)
	g.tag_hover=_site_hover(Map.ground(cursor)) if g.tag_mode==1 and not chosen and not aimed_spell and over_ground() else {}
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

func _road_view()->Rect2:
	var z:=board.ui_zoom()
	return Rect2(0,52*z-Frame.extra,1280,720+2.*Frame.extra-152*z)

func over_ground()->bool:
	if hold or guide or not _road_view().has_point(cursor):return false
	for hit in buttons:
		if hit[0].has_point(cursor):return false
	return true

func refusal(at:Vector2)->String:
	var err:=g.site_reason(at,chosen)
	if err:return err
	var shortfall:int=g.tower_spec(chosen).cost-g.scrap
	return "Need %d more scrap"%shortfall if shortfall>0 else ""

func update_survey():
	var job:=chosen if chosen and not aimed_spell and over_ground() else ""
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

func _apply_preset():
	preset=quality.tier
	rigs.sun.shadow_enabled=preset==2 and prefs.shadows
	rigs.set_quality(preset)
	curtain.material.set_shader_parameter("detail",preset)

func _setting(id:String):
	if id=="keyboard":
		board.keyboard.open(board)
		return
	match id:
		"resume":key(KEY_ESCAPE)
		"sound":key(KEY_M)
		"fade_hud":key(KEY_F8)
		"tag_mode0","tag_mode1","tag_mode2":
			prefs.tag_mode=int(id.right(1))
			if remember_plate.is_valid():remember_plate.call(prefs.tag_mode)
		"shadows":key(KEY_L)
		"tilt0","tilt1","tilt2":
			tilt=int(id.right(1))
			prefs.tilt=tilt
			lens.tilt(tilt)
		"graphics0","graphics1","graphics2","auto_graphics":
			if id=="auto_graphics":prefs.auto_graphics=not prefs.auto_graphics
			else:prefs.graphics=int(id.right(1))
			quality.configure(prefs.graphics,prefs.auto_graphics)
			_apply_preset()
		"music","effects","music_up","music_down","effects_up","effects_down":
			var channel:=id.get_slice("_",0)
			if channel==id:prefs[channel]=board.volume_at(id,cursor)
			else:prefs[channel]=clampi(prefs[channel]+(5 if id.ends_with("up") else -5),0,100)
			audio.set_levels(prefs.music,prefs.effects)
		"scale_up","scale_down":
			var idx:=Profile.SCALES.find(int(prefs.scale))+(1 if id=="scale_up" else -1)
			prefs.scale=Profile.SCALES[clampi(idx,0,Profile.SCALES.size()-1)]
		"shake":prefs.shake=not prefs.shake
		"text_size0","text_size1","text_size2","story_captions0","story_captions1","story_captions2":
			prefs[id.left(-1)]=int(id.right(1))
		"colorblind":
			prefs.colorblind=not prefs.colorblind
			prefs.safe=prefs.colorblind
		"fullscreen":
			prefs.fullscreen=not prefs.fullscreen
			Board.WindowControls.set_mode(root,prefs.fullscreen)
	AccessPrefs.configure(prefs)
	if remember_access.is_valid():
		var setting:=id.left(-1) if id.begins_with("text_size") or id.begins_with("story_captions") else "scale" if id.begins_with("scale_") else id
		if setting in AccessPrefs.PREFS:remember_access.call(setting,prefs[setting])
	air.queue_redraw()
	board.queue_redraw()

func _navigate(event:InputEvent)->bool:
	if event is InputEventKey and event.pressed:
		var focus:String=board.menu_cursor.current if board.menu_cursor and board.menu_cursor.scope==modal else ""
		if not focus and event.keycode in [KEY_UP,KEY_DOWN]:
			var step:InputEventKey=event.duplicate()
			step.keycode=KEY_TAB
			step.shift_pressed=event.keycode==KEY_UP
			return board.navigate(step)
		if focus in ["music","effects"]:
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:return true
			if event.keycode in [KEY_LEFT,KEY_RIGHT]:
				_setting(focus+("_up" if event.keycode==KEY_RIGHT else "_down"))
				return true
	return board.navigate(event)

func command(event:InputEvent):
	if not live:return
	if modal=="settings" and board.keyboard.active:
		board.keyboard.input(board,event)
		return
	if not modal and g.line_contract>=0 and event is InputEventKey:
		event=Board.Bindings.road_input(event,prefs,true)
	if preload("res://src/window_controls.gd").matches(event):
		prefs.fullscreen=not prefs.get("fullscreen",false)
		preload("res://src/window_controls.gd").set_mode(root,prefs.fullscreen)
		return
	if event is InputEventKey and (event.ctrl_pressed or event.meta_pressed):return
	board.quiet.input(board,event,1.)
	if event is InputEventMouse:cursor=event.position
	if modal and board.drawn_modal==modal and _navigate(event):return
	if event is InputEventKey and event.pressed and event.keycode==KEY_TAB:
		if not event.echo:key(KEY_TAB)
		return
	if (board.key_survey.visible or (event is InputEventKey and event.shift_pressed)) and not modal and not board.drawn_modal and not hold and not guide and g.phase in ["build","wave"]:
		if board.key_survey.handle(event,cursor,_road_view()):
			lens.stop()
			cursor=board.key_survey.point
			if board.key_survey.submit and over_ground() and not board.hit(cursor):click(Map.ground(cursor))
			board.queue_redraw()
			return
	if not modal and event is InputEventKey and event.shift_pressed and event.keycode in [KEY_ENTER,KEY_KP_ENTER]:return
	if not modal and lens.handle(event,cursor,_road_view().has_point(cursor)):return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:key(KEY_ESCAPE)
		if event.button_index==MOUSE_BUTTON_LEFT:
			if modal and board.drawn_modal!=modal:return
			if modal in ["leave","pause","won","lost"] and menu_action(board.hit(cursor)):return
			if pause_settings:
				_setting(board.hit(cursor))
				return
			if not guide and not hold and g.phase in ["build","wave"] and board.controls.get("view_refit",Rect2()).has_point(cursor):
				var post:Dictionary=board.ready_refit()
				if post:
					_cancel()
					selected=post.id
					sound("select")
				return
			for b in buttons:
				if b[0].has_point(cursor):
					if not modal and b[1] in [KEY_Q,KEY_E,KEY_U,KEY_DELETE]:
						if board.drawn_selection!=selected or not board.current_offer("sell" if b[1]==KEY_DELETE else "upgrade"):return
					key(b[1])
					return
			if not hold and not guide and g.phase in ["wave","build"] and _road_view().has_point(cursor):click(Map.ground(cursor))
	if event is InputEventKey and event.pressed and not event.echo:key(event.keycode)

func _cancel():
	chosen=""
	selected=-1

func next_stop_name()->String:
	if modal!="won" or g.overtime or relief or back or not line_next.is_valid():return ""
	return following_stop

# Mouse and focused controls use these named actions. There is deliberately
# no keyboard binding for abandoning a live shift or confirming the loss.
func menu_action(id:String)->bool:
	if g.line_contract==3 and id in ["retry_wave","restart","keep_going"]:return false
	if confirming_exit:
		if id=="resume":confirming_exit=false
		elif id=="leave_now" and line_home.is_valid():line_home.call()
		board.queue_redraw()
		return true
	match id:
		"route" when line_home.is_valid():
			if modal=="pause":
				confirming_exit=true
				board.queue_redraw()
			elif modal in ["won","lost"]:line_home.call()
		"keep_going" when modal=="won" and line_continue.is_valid():
			if g.keep_going():
				line_continue.call()
				contract=2
				challenge=false
				extra_time=true
				dispatch_save.forget()
				_cancel()
				pace=1
				gross=earned()
				sound("clear")
				board.queue_redraw()
		"next_stop" when next_stop_name()!="":line_next.call()
		"retry_wave" when modal=="lost":key(KEY_Y)
		"help" when modal in ["won","lost"]:key(KEY_H)
		"restart" when modal in ["pause","won","lost"]:_reset()
		_:return false
	return true

func key(code:int):
	if confirming_exit:
		if code in [KEY_ESCAPE,KEY_P]:menu_action("resume")
		return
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
	if g.line_contract>=0 and code in [KEY_J,KEY_V,KEY_R] and not hold and not guide:return
	if code==KEY_F8 and not guide and g.phase in ["wave","build"]:
		fade_hud=not fade_hud
		prefs.fade_hud=fade_hud
		board.quiet.wake(board)
		board.queue_redraw()
		return
	if code==KEY_M:
		muted=not muted
		prefs.muted=muted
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
		prefs.tilt=tilt
		lens.tilt(tilt)
		return
	if code==KEY_G:
		_setting("graphics"+str((preset+1)%3))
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
		say("Wave %d restored. Adjust crews before starting."%board.wave_number(g))
		return
	if code==KEY_ENTER and (g.phase in ["lost","won"] or hold):
		if not line_home.is_valid():_reset()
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
	if line_issue.is_valid() and code in [KEY_C,KEY_D,KEY_N,KEY_K]:return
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
		KEY_F:
			if g.line_contract<0 or g.map.id=="dock":action(g)
		KEY_B,KEY_A,KEY_Z:
			var id:String=Game.Spells.IDS[[KEY_B,KEY_A,KEY_Z].find(code)]
			var cancel:bool=id==aimed_spell
			_cancel()
			note=""
			if cancel:return
			var err:=g.spell_reason(id)
			if err:say(err)
			else:
				chosen=id
				sound("select")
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
			if t and Offer.accepts(t,code):
				var price:int=t.upgrade_cost
				if g.upgrade(selected,Offer.branch(t,code in [KEY_E,KEY_I])):
					paint("upgrade",t)
					if t.has("stage"):say(Offer.receipt(g,t,price))
				elif price>g.scrap:say("Need %d more scrap"%(price-g.scrap))
		KEY_TAB:
			var t:=g.tower_at(selected)
			if g.can_change_priority(t):g.set_priority(t.id,Game.PRIORITIES[(Game.PRIORITIES.find(t.priority)+1)%Game.PRIORITIES.size()])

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

func spell_refusal(point:Vector2)->String:
	var err:=g.spell_reason(aimed_spell)
	if err:return err
	return "" if g.map.spill_site(point) else "Click the road"

func _preview_order(point:Vector2)->String:
	var reason:=spell_refusal(point)
	var height:=g.spill_height(point)
	var radius:=g.spell_radius(aimed_spell)
	if not reason and not spilling:
		var lane:=Game.Spells.site(g,point,height)
		if not lane:reason="Click the road"
		elif aimed_spell=="blockade":
			point=Vector2(lane.x,lane.z)
			var screen:=Map.actor(lane)
			var across:=Vector2.from_angle(lane.angle).orthogonal()*radius*Map.pixels()
			Survey.boundary(board,[screen-across,screen+across],Survey.PAPER,prefs.colorblind)
	var centre:=Map.projected_foot(Vector3(point.x,height,point.y))
	var ink:=Ochre if aimed_spell=="charge" else Survey.SEAL
	circle(centre,radius,Rust if reason else ink)
	return reason

func click(at:Vector2):
	note=""
	if aimed_spell:
		var point:=g.spill_aim(at)
		if g.cast_spell(aimed_spell,point):_cancel()
		else:
			var reason:=spell_refusal(point)
			say(reason if reason else "Click the road")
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
		if g.map.id=="beds" and g.rules.flooded(g,w):say("Wait for the apron to drain")
		elif not g.collect(w.id):say("Load already claimed")
		return
	selected=_site_hover(at).get("id",-1)

func _site_hover(at:Vector2)->Dictionary:
	for t in g.towers:
		if at.distance_to(Vector2(t.x,t.z))<1.21 or at.distance_to(Vector2(t.x,t.z)-Vector2(0.,1.15))<.88:
			return t
	return {}

func label(x:float,y:float,s:String,n:int,c:Color,width:float=-1):
	s=Board.Words.text(s)
	if width>0:
		while n>13 and Face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:n-=1
	board.menu_text(Face,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,n,c)

func button(at:Rect2,keycode:int,s:String,c:Color=Paper,active:=false):
	var region:=board._zone*at
	buttons.append([region,keycode])
	var hot:=region.has_point(cursor)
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

var placement_wash:=preload("res://src/site_wash.gd").new()

func draw_hud():
	if not g:return
	board.drawn_modal=modal
	buttons.clear()
	if modal and hud_visible:
		if board.showing_breach() and not guide:board._last_draw()
		else:panel()
		return
	if not hud_visible:return
	if chosen and not aimed_spell and g.line_contract>=0:placement_wash.paint(board,g,chosen,prefs.colorblind)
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
		elif e.type=="bladder" and e.get("unfolded",false) and cursor.distance_to(Map.actor(e))<25.:
			var draw:=g.take_at_gate(e.damage)
			marker="TAKES %d %s"%[draw,unit().to_upper()] if draw else ""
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
		var p:=Map.actor(rigs.scenery.wreck_view(w))
		Notes.tag(board,Rect2((p+Vector2(-36,7)).round(),Vector2(72,22)),"%d SCRAP"%w.value,Notes.Amber)
	var selected_post:=g.tower_at(selected)
	var message:String=dispatch_note()
	if chosen and not aimed_spell:
		var pos:Vector2=Notes.foot(g,cursor)
		var spec:=g.tower_spec(chosen)
		message=spec.description.replace("one water","one "+unit())
		if over_ground():
			var err:=refusal(pos)
			var at:Vector2=g.rules.snap(g.map,pos)
			Radius.draw(board,g.map,at,chosen,spec,Rust if err else Paper,prefs.colorblind,not err.is_empty())
			if err:message=Notes.order(g)
	if aimed_spell:
		message=board.spell_aim(aimed_spell)
		if over_ground():
			var point:=g.spill_aim(Map.ground(cursor))
			var err:=_preview_order(point)
			if err:message=err+"    /    Esc to cancel"
	var refit_hover:=""
	if selected_post:
		# Use the same transformed rectangles as command(). While the mouse
		# is on an upgrade, preview its new reach and cost in this district.
		refit_hover=board.refit_hover
		var stats:=Offer.preview(g,selected_post,refit_hover=="alternate") if refit_hover in ["upgrade","alternate"] else selected_post
		Radius.draw(board,g.map,Vector2(selected_post.x,selected_post.z),selected_post.type,stats,Paper,prefs.colorblind)
		var spec:=g.tower_spec(selected_post.type)
		var terms:="  /  %s  /  Tab changes target"%selected_post.priority if g.can_change_priority(selected_post) else ""
		message="%s%s     ·     %s"%[spec.name,terms,spec.description.replace("one water","one "+unit())]
	if g.phase=="build" and not selected_post and not chosen and (not note or life<=0.):
		message=Books.preview(g)
	if chosen and not aimed_spell and not guide and not hold:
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
	# District equipment is a second row under the top bar. Its pick
	# rectangles must move with the paint even when the dock is scaled.
	var top_y:=48.*(board.ui_zoom()-1.)-Frame.extra
	board._space()
	board._zone.origin.y=top_y
	board.draw_set_transform_matrix(board._zone)
	var grade:String=contract_title() if g.line_contract>=0 else Books.MODES[difficulty]+"    /    "+contract_title()
	var free_start:bool=g.phase=="build" and g.wave==1 and g.map.equipment.get("choose_opening",false)
	var initial:bool=free_start or (g.phase=="build" and g.wave==1 and not g.ledger.spent and not g.ledger.sales)
	if g.line_contract>=0 and g.map.id!="dock":
		var cycle:=local_status(g)
		board.slab(LOCAL_TOOL,board.WELL,3)
		label(16,75,cycle,board.fit_size(cycle,Face,18,237),Paper,237)
	else:button(LOCAL_TOOL,KEY_F,board.key_label("tool")+"    "+local_status(g),Jade,true)
	if free_start or (g.phase=="build" and not chosen and not selected_post):
		var road_text:String=board.foreman_label(g)
		if not road_text:road_text=dispatch_note()
		if initial and g.line_contract>=0:
			var tactic:=board.first_move(g)
			if tactic:road_text=tactic
			elif g.line_contract==3:road_text=g.map.equipment.ultra_note
			elif g.challenge:road_text=contract_title()+"    /    "+LineShifts.TWISTS[board.line_index]
			elif g.overtime:road_text="Hold the depot. Earn a stamp at Infinite waves 5, 10 and 15."
			var place:String={"siphon":"cistern","draw":"clinic","registry":"bore tank","ferry":"berth","beds":"clean-water tank","gallery":"boiler house","zero":"spring house","taps":"town tank"}.get(g.map.id,"depot")
			var target:="Hold as long as you can." if g.overtime else Board.Words.line("Defend the {place} for {waves} waves.",{"place":Board.Words.text(place),"waves":g.waves.size()})
			if free_start and not selected_post and chosen and not g.towers and not aimed_spell:
				message=target+" "+Board.Words.line("Place a crew. Raiders take {resource}. At zero you lose.",{"resource":Board.Words.text(unit())})
			elif not chosen and not selected_post and not aimed_spell:
				message=Board.Words.text(target)+" "+Board.Words.line("Raiders take {resource}. At zero you lose.",{"resource":Board.Words.text(unit())})
		elif initial:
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
		elif g.line_contract<0 and g.yard_ready():button(Rect2(264,53,193,33),KEY_V,"V   Take loose scrap",Ochre)
		if g.line_contract<0 and g.wave>=Game.REPAIR_WAVE and g.repairs<g.repair_limit():
			button(Rect2(1063,53,202,33),KEY_J,"J   +1 %s    −%d"%[unit(),g.repair_cost()],Jade)
		if announcement<=0.:
			var x:=(404 if back or relief or not contracts_open else 545) if initial and g.line_contract<0 else (465 if g.yard_ready() else 270)
			road_text=Board.Words.text(road_text)
			var span:=minf((1030 if initial else 1053)-x,Face.get_string_size(road_text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+22.)
			board.slab(Rect2(x,53,span,32),board.WELL)
			label(x+10,75,road_text,18,Paper,span-20)
	if not selected_post and not chosen and not guide and not hold and g.phase in ["build","wave"]:
		board.spend_receipt()
	board._space()
	signals.draw(self,selected_post)
	var hovered_spell:=""
	for id in Game.Spells.IDS:
		if board.controls.get(id,Rect2()).has_point(cursor):
			hovered_spell=id
			break
	if board.controls.get("reserve",Rect2()).has_point(cursor):
		message=board.reserve_hint()
	elif hovered_spell:message=board.spell_hint(hovered_spell)
	elif board.last_hover:
		var vehicle:Dictionary=board.last_hover
		message="%s    /    %s    /    %s"%[board.vehicle_name(vehicle),board.gate_terms(vehicle,g.water,g.reserve_id,g),board.hull_label(g,vehicle)]
	elif refit_hover=="sell":message="Sell this post for %d scrap."%selected_post.refund
	elif refit_hover:message=board.refit_hint(selected_post,refit_hover=="alternate")
	elif note and life>0. and not chosen:message=note
	elif selected_post and board.controls.get("surge",Rect2()).has_point(cursor):
		message=board.key_label("surge")+"    /    Surge costs 1 "+unit()+"    /    Push traffic into open road    /    "+board.surge_state(selected_post)
	elif not chosen and not selected_post:
		if g.phase=="wave" and board.cab_hint and over_ground():message=board.cab_hint
		for key in g.tower_types():
			if board.controls.get(key,Rect2()).has_point(cursor):
				message=g.tower_spec(key).description.replace("one water","one "+unit())
	board._space()
	board._zone.origin.y=70.*(1.-board.ui_zoom())+Frame.extra
	board.draw_set_transform_matrix(board._zone)
	board.box(0,622,1280,28,board.WELL)
	board.box(0,622,1280,1,board.EDGE)
	board.label(14,641,Board.Words.caps(g.map.title),16,board.CHALK,-1,board.heavy)
	var divider:=roundi(board.heavy.get_string_size(Board.Words.caps(g.map.title),HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)+28
	board.box(divider,628,1,16,board.RULE)
	var warning:="" if aimed_spell or hovered_spell else pending_order()
	label(divider+13,642,warning if warning else message,18,Ochre if warning else Paper,1018-divider)
	label(1050,642,grade,16,Jade,210)

# Commands use the same transformed rectangles for mouse, keyboard and tests.
func _choice(code:int,x:int,y:int,w:int,text:String,primary:=false):
	var id:="district_"+str(code)
	board.button(id,x,y,w,text,primary)
	buttons.append([board.controls[id],code])

func panel():
	buttons.clear()
	board.controls.clear()
	board.drawn_selection=selected
	board.drawn_scale=prefs.scale
	board._space()
	board.draw_rect(Frame.bounds(),Color("080f12ac"))
	board._space(board.CENTER,board.menu_zoom())
	if confirming_exit:board.leave_confirm(true,"route")
	elif guide:_guide()
	elif pause_settings:
		board.settings()
		if board.keyboard.active:return
		# Preserve the district shortcuts for cycling the graphics and camera.
		var keys:={"resume":KEY_ESCAPE,"fade_hud":KEY_F8,"shadows":KEY_L}
		keys["graphics"+str((preset+1)%3)]=KEY_G
		keys["tilt"+str((tilt+1)%3)]=KEY_T
		for id in keys:
			if board.controls.has(id):buttons.append([board.controls[id],keys[id]])
	elif hold:_pause()
	else:_results()
	board._space()

func _guide():
	board._fascia(Rect2(136,8,1008,704),"FIELD GUIDE",Board.Words.caps(g.map.title))
	var salvage:="Loose wrecks pay at wave clear." if g.line_contract>=0 else "Click wrecks for scrap." if "winch" not in g.tower_types() else "Click wrecks or press R on a Tow hook to reel them in."
	var loss_note:String=board.limit_note() if g.limited() else "Each arrival costs "+unit()+"."
	label(176,112,("Hold as long as you can. " if g.overtime else "Hold %d waves. "%g.waves.size())+loss_note+" "+salvage,19,Jade,928)
	var pages:=entries()
	if relief:pages.merge(Relief.CARDS[g.map.id])
	elif back:pages.merge(Duty.CARDS[g.map.id])
	var pitch:=mini(44,4*floori(384./pages.size()/4.))
	var y:=152
	for name_ in pages:
		board.box(176,y-24,928,1,board.RULE)
		label(176,y,name_,20,Ochre,164)
		label(352,y,pages[name_],19,Paper,752)
		y+=pitch
	board.box(176,520,928,1,board.EDGE)
	label(176,548,board.objective_line() if g.line_contract>=0 else "Stars    /    Hold the depot    ·    Keep %d %s    ·    %s"%[g.map.star_water,unit(),g.map.objective.to_lower()],19,Jade,928)
	var spells:=preload("res://src/spell_notes.gd").actions(g,prefs.get("bindings",{}) if g.line_contract>=0 else {})
	var repairs:="" if back or relief else "       J    Buy "+unit()+" from wave 5"
	label(176,576,"Optional    /    Press a key and click the road.       "+spells,18,Paper,928)
	var scrap:="Click wrecks to lock in the price." if g.line_contract>=0 else "V    Collect between waves"+repairs
	label(176,600,scrap+"       "+board.key_label("priority")+"    Change target       "+board.key_label("sell")+"    Sell",18,Paper,928)
	var controls:="G    Graphics       %s    Tilt       %s    Audio       %s    Pause       %s    Speed       "%[board.key_label("tilt"),board.key_label("sound"),board.key_label("pause"),board.key_label("speed")]
	label(176,624,controls+(board.key_label("tool")+"    Lift brake       " if g.map.id=="dock" else "")+"Esc    Cancel",18,Paper,928)
	board.box(176,640,928,1,board.EDGE)
	_choice(KEY_H,544,656,192,"ESC    /    BACK",true)

func _pause():
	board._fascia(Rect2(280,112,720,496),"PAUSED",Board.Words.caps(g.map.title))
	board.label(320,230,"WAVE  %02d     /     %s"%[board.wave_number(g),contract_title().to_upper() if g.line_contract>=0 else Books.MODES[difficulty].to_upper()],18,Paper,256)
	var title_:String=Board.Words.caps(g.dispatch().name)
	board.label(320,264,title_,board.fit_size(title_,board.heavy,28,252),board.CHALK,256,board.heavy)
	board._gauge(Vector2(448,360),g.water,1.)
	board.nut(376,464,11,board.GOLD)
	board.label(400,472,"%d   SCRAP"%g.scrap,22,board.GOLD)
	board.box(600,208,1,296,board.EDGE)
	_choice(KEY_P,624,208,336,"P   /   RESUME",true)
	if dispatch_save.ready(g):_choice(KEY_Y,624,256,336,"Y   /   RETRY WAVE %02d"%board.wave_number(g))
	elif g.overtime and g.wave>1 and g.phase=="build":_choice(KEY_O,624,256,336,"O   /   STAND DOWN")
	else:board.label(624,282,"PLANNING WAVE %02d"%board.wave_number(g),17,board.SUB,336)
	_choice(KEY_S,624,304,336,"S   /   SETTINGS")
	_choice(KEY_H,624,352,336,"H   /   FIELD GUIDE")
	board.box(624,404,336,1,board.EDGE)
	if line_home.is_valid():board.button("route",624,432,336,"LEAVE FOR "+board.route_name())
	else:_choice(KEY_ENTER,624,416,336,"RESTART STOP")
	board.box(320,536,640,1,board.EDGE)
	var copy:="Leaving ends this attempt and clears the wave backup." if line_home.is_valid() else "Restarting ends this attempt."
	board.label(320,560,board.objective_line() if g.line_contract>=0 else contract_title()+"    /    "+g.map.objective,17,board.GOLD,640)
	board.label(320,584,copy,17,board.SUB,640,board.book)

func _results():
	var won:=g.phase=="won"
	var title_:="STOOD DOWN" if g.overtime and won else "DEPOT HELD" if won else "DEPOT DRY"
	board._fascia(Rect2(200,56,880,608),title_,board.wave_stamp(g.mode,g.wave,g.waves.size()),board.IVORY if won else board.RUST)
	var result:=g.run_summary()
	var detail:="%d of 3 stars    /    %s"%[result.stars,g.map.objective.to_lower()]
	if g.challenge:detail="Dry shift    /    No Spillway"
	if g.overtime:detail="Overtime    /    %d waves held"%(g.wave-1)
	if g.line_contract>=0:
		detail=contract_title() if g.challenge or g.line_contract==3 else "Infinite    /    %d waves held"%g.infinite_held() if g.overtime else "%s    /    %d of 3 stars"%[contract_title(),result.stars]
	if not won:detail=board.loss_reason()
	label(240,168,g.map.title+"    /    "+detail,21,Paper,800)
	board.box(240,184,800,1,board.EDGE)
	board.report_columns(result.best)
	board._gauge(Vector2(368,312),g.water,1.)
	board.label(240,424,"Reserve left",17,board.SUB,256,board.book)
	if result.best:
		board.glyph(result.best.type,Vector2(640,304),96,1.)
		board.label(512,400,Board.Words.caps(g.tower_spec(result.best.type).name),18,Paper,256,board.heavy)
		board.label(512,424,"Most impact this shift",17,board.SUB,256,board.book)
	board._earnings()
	board.box(240,440,800,1,board.EDGE)
	if g.line_contract>=0:board._contract_result(won)
	elif not g.challenge and not g.overtime:board._rating(won)
	board.result_actions(dispatch_save.ready(g) and not won,next_stop_name(),"CAMPAIGN" if line_home.is_valid() else "","help")
	# The standalone desk still binds Enter to restart the same contract.
	# Campaign shifts require an explicit choice from the results panel.
	if not line_home.is_valid():buttons.append([board.controls.restart,KEY_ENTER])
