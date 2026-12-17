extends Node2D
const Offer=preload("res://src/field_offer.gd")
const Frame=preload("res://src/window_frame.gd")

signal training_finished
var remember_plate:=Callable()
var remember_access:=Callable()
const AccessPrefs=preload("res://src/access/legibility.gd")
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
const Profile=preload("res://src/profile.gd")
const SCALES:=Profile.SCALES
const Notes=preload("res://src/field_notes.gd")
var profile_path:=Profile.PATH
var profile:Profile
var prefs:Dictionary
var record:Dictionary
var has_save:bool:
	get: return profile!=null and profile.has_run()
var save_wave:int:
	get: return int(profile.checkpoint.wave) if has_save else 0
var return_to:=""
var dispatch_save:=preload("res://src/wave_start.gd").new()
var tutor:=preload("res://src/lesson.gd").new()
var diagnostics:=preload("res://src/diagnostics.gd").new()
var lesson:String:
	get:return tutor.step
const Reserve=preload("res://src/reserve.gd")
var game := Game.new()
var stop:=0
var mode:=1
var challenge:=false
var overtime:=false
var reserve_id:="water"
var fitting:=0
var crew_slot:=0
var reserve:=""
var launch_setup:=[0,1,0]
var preview_game:Game
const DryTicket=preload("res://src/dry_ticket.gd")
const DryGame=preload("res://src/trial_game.gd")
var trial_ticket:=DryTicket.new()
var guide:Control
var ending:Control
var guide_origin:=""

func _discover():
	if DryTicket.active(game):
		game.sightings.clear()
		return
	if game.line_contract<0 and game.wave>=Game.REPAIR_WAVE and not profile.knows("e:REPAIR"):game.sightings["e:REPAIR"]=true
	if game.restriction!="manual" and not profile.knows("e:CREW"):game.sightings["e:CREW"]=true
	var changed:=false
	for key in game.sightings:
		if profile.discover(key):changed=true
	game.sightings.clear()
	# Save discoveries independently. Never replace a live checkpoint with
	# the temporary practice board or a half-complete wave.
	if changed:profile.save()

func _log_loadout():
	game.sightings["e:Spillway"]=true
	if game.fan:game.sightings["e:FAN"]=true
	if game.map.equipment.has("tool"):game.sightings["e:"+game.map.equipment.tool.label]=true
	for t in game.towers:
		game.sightings["t:"+t.type]=true
		if t.branch>=0:game.sightings["b:%s:%d"%[t.type,t.branch]]=true
	_discover()

func show_guide():
	if guide or ending or modal not in ["","menu","pause","help","route"]:return
	if not modal or modal=="pause":_discover()
	dragging=false
	surveyor.stop()
	guide_origin=modal
	modal="help"
	guide=preload("res://src/catalog.gd").new()
	guide.finished.connect(close_guide)
	add_child(guide)
	overlay.queue_redraw()

func close_guide():
	if not guide:return
	guide.queue_free()
	guide=null
	modal=guide_origin
	overlay.queue_redraw()

func show_ending(credits_only:=false):
	if ending:return
	ending=preload("res://src/ending.gd").new()
	ending.configure(prefs)
	ending.finished.connect(close_ending)
	add_child(ending)
	if credits_only:ending.show_credits()
	sound.sync_music("ending",false)

func close_ending():
	if not ending:return
	ending.queue_free()
	ending=null
	if modal=="won":overlay._summary_time=0.


func checkpoint_preview()->Game:
	return preview_game if preview_game else game

var surveyor:=preload("res://src/surveyor.gd").new()
var navigation:=preload("res://src/navigation.gd").new()
const RoadRenderer=preload("res://src/line_rigs.gd")
var rigs:=_create_rig()
var sound := preload("res://src/audio.gd").new()
var ground := preload("res://src/ground.gd").new()
var overlay := preload("res://src/hud.gd").new()
var effects_layer := preload("res://src/fx.gd").new()
var aiming:=false
var wind:=preload("res://src/wind.gd").new()
var aimed_spell:=""
var spilling:bool:
	get:return aimed_spell=="spill"
	set(value):aimed_spell="spill" if value else ""
var lifting:=false
var chosen := ""
var selected := -1
var modal := "menu"
var title_scene:Node2D
var wave_intro := 0.0
var wave_income := 0
var wave_clear := 0.0
var paid := 0
var muted := false
var dragging := false
var speed := 1
var clock := 0.0
var layer := Sprite2D.new()
var ink := ShaderMaterial.new()
var kick_age := 1.0
var cursor := Vector2(-10,-10)
var notice := ""
var duration := 0.0
var effect_pool := preload("res://src/effect_pool.gd").new()
var effects: Array[Dictionary] = effect_pool.active
var quality := preload("res://src/quality.gd").new()
var _applied := -1
var _world_live := false
var _last_modal := ""
const SHOT_LIFE = {"repeater":.14,"comb":.22,"mortar":.42,"winch":.32,"sight":.16,
	"pitch":.37,"flak":.29,"rack":.32,"watch":.36,"standpipe":.38}

func _create_rig()->RoadRenderer:
	return RoadRenderer.new()

func _ready():
	profile=Profile.new(profile_path,Profile.ORIGINAL if profile_path==Profile.PATH else "")
	stop=profile.stop
	reserve_id=profile.reserve_id
	mode=profile.mode
	fitting=profile.fitting
	if fitting_blocked(fitting):fitting=0
	prefs=profile.prefs
	surveyor.tilt(prefs.tilt,true)
	quality.configure(prefs.graphics,prefs.auto_graphics)
	record=profile.record
	_mount_shift()
	_apply_settings(true)
	show_title()

# A one-off benchmark needs the same live effects, camera and controls,
# without loading a profile or changing the size or mode of the window.
func _mount_shift():
	add_child(rigs)
	rigs.sync(game,0)
	layer.centered = false
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	layer.texture = rigs.get_texture()
	ink.shader = preload("res://src/ink.gdshader")
	layer.material = ink
	add_child(layer)
	add_child(ground)
	add_child(wind)
	add_child(effects_layer)
	add_child(overlay)
	add_child(navigation)
	add_child(sound)
	add_child(tutor)
	add_child(diagnostics)
	get_window().size_changed.connect(_apply_graphics)

func _apply_settings(window_change:=false):
	AccessPrefs.configure(prefs)
	if not prefs.get("shake",false):
		kick_age=1.
		_camera(0.)
	muted=prefs.muted
	sound.set_levels(prefs.music,prefs.effects)
	sound.mute(muted)
	_apply_graphics()
	if window_change:preload("res://src/window_controls.gd").set_mode(get_window(),prefs.fullscreen)

func _apply_graphics():
	var tier := quality.tier
	var cast:bool=tier==2 and prefs.shadows
	var pixels:=Frame.fit(get_window())
	if _applied==tier and rigs.sun.shadow_enabled==cast and rigs.size==pixels:return
	_applied=tier
	rigs.sun.shadow_enabled=cast
	rigs.size=pixels
	Frame.place(layer,pixels)
	ink.set_shader_parameter("detail",tier)
	rigs.set_quality(tier)
	effects_layer.tier=tier
	effect_pool.advance(0.,tier)
	if title_scene:title_scene.set_quality(tier,cast,pixels)
	elif modal!="":rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	if diagnostics.visible:
		diagnostics.refresh()
		diagnostics.queue_redraw()
	overlay.queue_redraw()

func set_tilt(choice:int,instant:=false):
	if choice<0 or choice>=Map.TILTS.size():return
	prefs.tilt=choice
	surveyor.tilt(choice,instant or title_scene!=null)
	if not surveyor.tilting():_tilt_view()
	overlay.queue_redraw()

func _tilt_view():
	rigs.set_view(surveyor.zoom,surveyor.offset,surveyor.tilting())
	if modal!="" and not title_scene:rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
	overlay.queue_redraw()

func _update_pref(key:String):
	if key=="keyboard":
		overlay.keyboard.open(overlay)
		return
	match key:
		"tag_mode0","tag_mode1","tag_mode2":
			prefs.tag_mode=int(key.right(1))
			if remember_plate.is_valid():remember_plate.call(prefs.tag_mode)
		"tilt0","tilt1","tilt2": set_tilt(int(key.right(1)))
		"sound": prefs.muted=not prefs.muted
		"graphics0","graphics1","graphics2":
			prefs.graphics=int(key.right(1))
			quality.configure(prefs.graphics,prefs.auto_graphics)
		"auto_graphics":
			prefs.auto_graphics=not prefs.auto_graphics
			quality.configure(prefs.graphics,prefs.auto_graphics)
		"shadows":
			if quality.tier<2:return
			prefs.shadows=not prefs.shadows
		"colorblind","fullscreen","dry_road","fade_hud","shake": prefs[key]=not prefs[key]
		"text_size0","text_size1","text_size2","story_captions0","story_captions1","story_captions2":
			prefs[key.left(-1)]=int(key.right(1))
		"music","effects": prefs[key]=overlay.volume_at(key,cursor)
		"music_up","music_down","effects_up","effects_down":
			var channel:=key.get_slice("_",0)
			prefs[channel]=clampi(prefs[channel]+(5 if key.ends_with("up") else -5),0,100)
		"scale_up","scale_down":
			var i:=SCALES.find(int(prefs.scale))+(1 if key.ends_with("up") else -1)
			prefs.scale=SCALES[clampi(i,0,SCALES.size()-1)]
		_: return
	_apply_settings(key=="fullscreen")
	if remember_access.is_valid():
		var setting:=key.left(-1) if key.begins_with("text_size") or key.begins_with("story_captions") else "scale" if key.begins_with("scale_") else key
		if setting in AccessPrefs.PREFS:remember_access.call(setting,prefs[setting])
	overlay.queue_redraw()
	if not profile.save(): push_warning("Could not save preferences")
	sound.play("select")

func checkpoint():
	if DryTicket.active(game):return
	_discover()
	if game.phase=="build" and not tutor.practicing() and not profile.save_run(game):
		note("Could not save this checkpoint","error")

func _overview():
	navigation.reset()
	surveyor.reset()
	rigs.set_view(1.,Vector2.ZERO)

func _play_view(force_percent:=0):
	navigation.reset()
	surveyor.reset()
	var zoom:=clampf((force_percent if force_percent else prefs.get("zoom",100))/100.,1.,3.)
	if zoom>1.:
		surveyor.goto(Map.MAPS[game.stop].PLAY_FOCUS,zoom)
		for i in 14:surveyor.advance(.15)
	rigs.play_offset=surveyor.offset
	rigs.set_view(surveyor.zoom,surveyor.offset)
	overlay.queue_redraw()

func _exit_tree():
	surveyor.reset()
	Map.pitch=Map.PITCH

func show_title():
	dispatch_save.forget()
	_overview()
	tutor.close()
	sound.reset_traffic()
	cancel()
	dragging = false
	modal = "menu"
	title_scene = preload("res://src/title.gd").new()
	add_child(title_scene)
	title_scene.set_quality(quality.tier,rigs.sun.shadow_enabled,rigs.size)
	move_child(title_scene,overlay.get_index())
	rigs.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_world_live=false
	if DisplayServer.get_name()!="headless": sound.play("menu")

func new_run(resume:=false,setup:=[0,1,0],field_trial:=false):
	if field_trial and (resume or not prefs.dry_road or setup.size()!=5 or setup[0]!=0 or setup[1] not in range(3) or not Game.Stock.valid(0,setup[4],true)):
		sound.play("error")
		return
	if not resume and setup.size()>6:
		if not profile.can_reserve(setup[0],setup[6]) or (setup[6]!="water" and (setup[3] or setup[5])):
			sound.play("error")
			return
	dispatch_save.forget()
	_overview()
	tutor.close()
	sound.reset_traffic()
	if title_scene:
		title_scene.queue_free()
		title_scene = null
		rigs.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	cancel()
	dragging = false
	if resume:
		game=profile.restore()
	elif field_trial:
		game=DryGame.new(setup[1])
		game.set_loadout(setup[4],true)
	else:
		var trial:bool=setup.size()>3 and setup[3]
		var extended:bool=setup.size()>5 and setup[5] and not trial and profile.can_challenge(setup[0])
		game=Game.new(setup[0],setup[1],setup[2],{},trial,extended)
		if setup.size()>6:game.reserve_id=setup[6]
	if game==null:
		game=Game.new()
		note("The checkpoint could not be restored","error")
	if not resume and not field_trial:
		var ordered:Array=setup[4] if setup.size()>4 else profile.shift(game.stop)
		if profile.eligible(game.stop,ordered):game.set_loadout(ordered,true)
	record=profile.reserve_record(game.stop,game.reserve_id)
	effects_layer.set_stock(game.map.id,ink)
	if not field_trial:profile.seen_intro=true
	# Continue loads the run restriction independently of the selected route.
	_log_loadout()
	effects.clear()
	modal = ""
	wave_intro = 0
	wave_clear = 0.
	paid = 0
	speed = 1
	clock = 0
	kick_age = 1.0
	_camera(0)
	quality.reset_window()
	rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	_world_live=true
	rigs.sync(game,clock)
	if not field_trial:tutor.begin()
	if not tutor.practicing():_play_view()
	checkpoint()

func transaction(kind:String,t:Dictionary,value:int):
	game.events.append({"kind":kind,"x":t.x,"z":t.z,"value":value})

func earned() -> int:
	var d := game.ledger
	return d.bounty+d.salvage+d.tags+d.waves

func _close_shift():
	modal=game.phase
	tutor.close()
	if DryTicket.active(game):
		sound.play(modal)
		return
	if not profile.finish(game):push_warning("Could not save the result")
	record=profile.reserve_record(game.stop,game.reserve_id)
	sound.play(modal)
	if game.phase=="won" and game.reserve_id=="water" and game.map.equipment.get("outfall",false) and not (game.challenge or game.overtime):
		profile.seen_ending=true
		profile.save()
		show_ending()

func _process(delta):
	# Real presentation intervals only. No speed multiplier, artificial test
	# ticks, paused time or cold scene load can lower the selected setting.
	var playing:=modal.is_empty()
	var tilted:=surveyor.tilt_step(delta)
	if tilted:_tilt_view()
	if quality.automatic and quality.tier>0 and DisplayServer.get_name()!="headless":
		if quality.sample(Time.get_ticks_usec(),playing and game.phase=="wave" and not tutor.practicing()):
			_apply_graphics()
			note("Graphics    /    Auto switched to "+quality.NAMES[quality.tier])
	if playing!=_world_live:
		_world_live=playing
		if not title_scene:
			rigs.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE if playing else SubViewport.UPDATE_ONCE
	if playing:
		var dt:float = minf(delta,.15)*speed
		clock += dt
		duration -= delta
		wave_intro = maxf(0,wave_intro-delta)
		wave_clear = maxf(0.,wave_clear-delta)
		effect_pool.advance(dt,quality.tier,minf(delta,.15))
		var old_phase := game.phase
		var practicing:=tutor.practicing()
		if practicing: tutor.advance(minf(delta,.15))
		else: game.step(dt)
		if game.sightings:
			if practicing:game.sightings.clear()
			else:_discover()
		if aimed_spell and game.phase=="wave" and not game.spell_ready(aimed_spell):
			var why:=game.spell_reason(aimed_spell)
			cancel()
			note(why,"error")
		for e in game.events:
			e.age = 0.0
			e.duration = .75
			if e.kind=="leak":
				rigs.animate(e,clock)
				overlay.pressure_loss(e.get("lost",e.value),e.get("unit",""),e.get("forfeit",0))
				e.duration=1.15
			if e.kind=="pulse":e.duration=.54
			if e.kind=="crane":e.duration=2.
			if e.kind in ["rush","shunt","act"]:rigs.animate(e,clock)
			if e.kind=="detonate":
				e.duration=preload("res://src/spell_fx.gd").SCORCH_LIFE
				kick_age=0.
			if e.kind=="impact":
				e.duration=preload("res://src/road_debris.gd").duration(e.type)
				if e.type=="mortar":kick_age=0.0
			if e.kind=="shot":
				rigs.animate(e,clock)
				e.duration = SHOT_LIFE.get(e.type,.22)
			sound.event(e)
			effect_pool.push(e)
		game.events.clear()
		if old_phase!=game.phase and not practicing:
			lifting=false
			aimed_spell = ""
			if game.phase=="build":
				checkpoint()
				paid=earned()-wave_income
				wave_clear=1.95
				sound.play("clear")
				if game.wave==2 and not DryTicket.active(game):
					tutor.begin()
			else:
				_close_shift()
		_stage_hover()
		rigs.sync(game,clock)
		if rigs.scenery and rigs.scenery.has_method("hoist"):
			var at:=Vector2.ZERO
			var phase:=-1.
			for fx in effects:
				if fx.kind=="crane":
					at=Vector2(fx.x,fx.z)
					phase=fx.age/fx.duration
			rigs.scenery.hoist(at,phase)
		_camera(delta)
		if not tutor.practicing() and surveyor.advance(delta):
			prefs.zoom=roundi(100.*surveyor.target_zoom)
			rigs.set_view(surveyor.zoom,surveyor.offset)
			overlay.queue_redraw()
	else:
		surveyor.stop()
	navigation.refresh()
	sound.sync_traffic(game.enemies,speed,modal!="")
	if DisplayServer.get_name()!="headless":
		if ending:sound.sync_music("credits" if ending.page==3 else "ending",false)
		else:sound.sync_music("menu" if title_scene else game.phase,modal!="",game.map.id)
	var inspected:=effects_layer._inspect if playing and lesson in ["","traffic"] and not chosen and not aimed_spell and not lifting else -1
	overlay.track_cab(game,inspected,delta)
	overlay.refresh()
	overlay.fold(delta)
	# The zoom button and planning overlays live outside the desk.
	# Edge calls and moving dust must stay readable during a dispatch.
	var alpha:=overlay.self_modulate.a
	var planning:bool=game.phase=="build"
	navigation.self_modulate.a=alpha if planning or navigation.calls.is_empty() else 1.
	ground.self_modulate.a=alpha if planning else 1.
	wind.self_modulate.a=alpha if planning else 1.
	if playing or tilted or _last_modal!=modal:
		tutor.queue_redraw()
		if chosen!="" and modal=="" and on_board(cursor) and (dragging or not wreck_at(cursor)):
			var pos := game.rules.snap(game.map,Notes.foot(game,cursor-layer.position))
			var strip:Dictionary=game.comb_site(pos) if chosen=="comb" else {}
			rigs.preview(chosen,pos,game.legal_site(pos,chosen),strip)
		else:
			rigs.preview("",Vector2.ZERO,false)
		rigs.survey(game.tower_at(selected) if playing and selected>=0 else {},prefs.colorblind)
		ground.refresh()
		wind.queue_redraw()
		effects_layer.queue_redraw()
	_last_modal=modal

func _camera(delta:float):
	# An immediate downward impact, one small rebound, and rest. The HUD
	# and cursor stay fixed, and all three world layers move as one.
	var lift := 0.0
	if prefs.get("shake",false) and kick_age < .17:
		lift = 3.0*cos(kick_age*38.0)*exp(-kick_age*12.0)
		kick_age += delta
	layer.position = Vector2(0,roundf(lift))
	ground.position = layer.position
	effects_layer.position = layer.position
	wind.position=layer.position

func note(message:String,cue:String="select"):
	duration = 2.4
	notice = message
	if not cue.is_empty():sound.play(cue)

func on_board(p:Vector2) -> bool:
	if p.x<0 or p.x>=1280 or not overlay.on_board_y(p.y):return false
	if lesson and tutor.skip_rect().has_point(p):return false
	if p.y<84*overlay.ui_zoom() and not overlay.hit(p).is_empty():return false
	return not navigation.blocks(p)

func pump_target(p:Vector2) -> int:
	var bank:=preload("res://src/tide_signs.gd").hit(self,p)
	return bank if bank>=0 else game.rules.nearest(game,Map.ground(p-layer.position))

func _stage_hover():
	game.tag_mode=prefs.get("tag_mode",0)
	if game.tag_mode==1 and modal=="" and not chosen and not aimed_spell and on_board(cursor):
		game.tag_hover=game.tower_at(tower_at_pixel(cursor))
	elif game.tag_hover:
		game.tag_hover={}

func tower_at_pixel(p:Vector2) -> int:
	var nearest := -1
	var distance := maxf(22.,Map.pixels().x)
	for t in game.towers:
		var offset := p-layer.position-Map.screen(Vector2(t.x,t.z))
		# Project the issued kit, including its rear edge. Give the
		# exact base of a rear crew priority over a foreground mast.
		var roof:=preload("res://src/depots.gd").height(t.type,t.level,t.branch)
		var top:=(Map.lift(roof).y+.38*Map.pixels().y)*Map.tower_scale()
		var d := offset.distance_to(Vector2(0,clampf(offset.y,-top,0.))) + absf(offset.y)*.12
		if d<distance:
			nearest = t.id
			distance = d
	return nearest

func cancel():
	dragging=false
	lifting=false
	aiming=false
	aimed_spell = ""
	selected = -1
	chosen = ""
	duration = 0

func choose(type:String):
	if chosen==type:
		cancel()
	elif game.scrap<game.tower_spec(type).cost:
		note("Need %d more scrap" % (game.tower_spec(type).cost-game.scrap),"error")
	else:
		cancel()
		chosen = type
		sound.play("select")

func toggle_fullscreen():
	_update_pref("fullscreen")

func fitting_blocked(kit:int) -> bool:
	if kit==Game.CREW_VAN:return profile.pool(stop).size()<=Game.Stock.SLOTS[stop]
	return kit==4 and challenge and Map.MAPS[stop].definition().equipment.get("restriction","")=="manual"

func _remember_route():
	profile.stop=stop
	profile.reserve_id=reserve_id
	profile.fitting=fitting
	profile.mode=mode
	if not profile.save():push_warning("Could not save route selection")

func can_swap(slot:int,crew:String)->bool:
	return game.can_release(slot) and crew not in game.loadout and crew in profile.pool(game.stop)

# The van changes only the current order. Browsing and changing slots
# before confirmation never mutates either of the saved shifts.
func _van_control(key:String)->bool:
	if modal=="pause" and key=="van":
		if not game.relief_ready() or profile.pool(game.stop).size()<=game.loadout.size():return false
		reserve=""
		for i in game.loadout.size():
			if game.can_release(i):
				crew_slot=i
				break
		modal="relief"
	elif modal!="relief":return false
	elif key=="resume":
		reserve=""
		modal="pause"
	elif key.begins_with("slot") and key.substr(4).is_valid_int():
		var slot:=int(key.substr(4))
		if not game.can_release(slot):return false
		crew_slot=slot
	elif key.begins_with("issue") and key.substr(5).is_valid_int():
		var index:=int(key.substr(5))
		if index not in range(Game.TYPES.size()):return false
		var crew:String=Game.TYPES.keys()[index]
		if not can_swap(crew_slot,crew):return false
		reserve=crew
	elif key=="swap" and can_swap(crew_slot,reserve):
		if not game.dispatch_relief(crew_slot,reserve,profile.pool(game.stop)):return false
		cancel()
		modal=""
		checkpoint()
		if not duration:note("Dock %d    /    %s on duty"%[crew_slot+1,Game.TYPES[reserve].name],"clear")
		reserve=""
	else:return false
	overlay.queue_redraw()
	sound.play("select")
	return true

func _route_control(key:String) -> bool:
	if key=="route" and modal in ["menu","shop","pause","lost","won"]:
		if modal=="pause":
			# Continue belongs to the dispatched run, even after changing
			# the route, mode, workshop or challenge preview.
			stop=game.stop
			mode=game.mode
			fitting=game.fitting
			challenge=game.challenge
			overtime=game.overtime
			reserve_id=game.reserve_id
			show_title()
			_remember_route()
		if modal in ["lost","won"]:
			challenge=false
			overtime=game.overtime
			reserve_id=game.reserve_id
			stop=mini(game.stop+int(modal=="won" and not game.overtime and game.reserve_id=="water"),Map.MAPS.size()-1)
			mode=game.mode
			fitting=game.fitting
			show_title()
			_remember_route()
		modal="route"
	elif modal=="route":
		match key:
			"resume","menu":modal="menu"
			_ when key.begins_with("stop") and key.substr(4).is_valid_int() and int(key.substr(4)) in range(Map.MAPS.size()):
				if stop!=int(key.substr(4)):
					challenge=false
					overtime=false
					reserve_id="water"
				stop=int(key.substr(4))
				if fitting_blocked(fitting):fitting=0
			"fuel" when profile.can_reserve(stop,"fuel"):
				reserve_id="water" if reserve_id=="fuel" else "fuel"
				challenge=false
				overtime=false
			"challenge" when profile.can_challenge(stop):
				reserve_id="water"
				challenge=not challenge
				overtime=false
				if fitting_blocked(fitting):fitting=0
			"overtime" when profile.can_challenge(stop):
				reserve_id="water"
				overtime=not overtime
				challenge=false
			"mode0","mode1","mode2":mode=int(key.right(1))
			"shop":modal="shop"
			"staff":
				crew_slot=0
				modal="staff"
			_:return false
		_remember_route()
	elif modal=="staff":
		var roster:=profile.shift(stop)
		if key in ["resume","route"]:modal="route"
		elif key in ["day","night"]:
			if not profile.choose_shift(stop,int(key=="night")):return false
			crew_slot=0
		elif key=="reset_shift":
			crew_slot=0
			profile.assign(stop,Game.Stock.defaults(stop))
			_remember_route()
		elif key.begins_with("slot") and key.substr(4).is_valid_int() and int(key.substr(4)) in range(roster.size()):
			crew_slot=int(key.substr(4))
		elif key.begins_with("issue") and key.substr(5).is_valid_int() and int(key.substr(5)) in range(Game.TYPES.size()) and crew_slot in range(roster.size()):
			var new_key:String=Game.TYPES.keys()[int(key.substr(5))]
			if new_key not in profile.pool(stop):return false
			var from:=roster.find(new_key)
			if from>=0:roster[from]=roster[crew_slot]
			roster[crew_slot]=new_key
			if profile.assign(stop,roster):_remember_route()
		else:return false
	elif modal=="shop":
		if key=="resume":modal="route"
		elif key in ["fit0","fit1","fit2","fit3","fit4","fit5","fit6"] and profile.can_fit(int(key.right(1))) and not fitting_blocked(int(key.right(1))):
			fitting=int(key.right(1))
			_remember_route()
		else:return false
	else:return false
	if title_scene:
		title_scene.visible=modal=="menu"
		title_scene.set_process(title_scene.visible)
		title_scene.view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE if title_scene.visible else SubViewport.UPDATE_DISABLED
	sound.play("select")
	return true

func last_stop_name()->String:
	return preload("res://src/regional/line/book.gd").NAMES[prefs.line_stop-1]

func can_retry_wave()->bool:
	return modal in ["pause","lost"] and not tutor.practicing() and dispatch_save.ready(game)

func retry_wave():
	if not can_retry_wave() or not dispatch_save.restore(game):return
	tutor.close()
	cancel()
	dragging=false
	profile._finished=null
	modal=""
	return_to=""
	clock=dispatch_save.clock
	wave_intro=0.
	wave_clear=0.
	kick_age=1.
	speed=1
	effects.clear()
	sound.reset_traffic()
	rigs._session=-1
	rigs.sync(game,clock)
	overlay._run_id=-1
	overlay.snap_counters()
	overlay.queue_redraw()
	checkpoint()
	note("Wave %d restored    /    Adjust crews before starting"%overlay.wave_number(game),"select")

var leave_target:=""

func next_stop_name()->String:
	if modal!="won" or game.phase!="won" or game.overtime or DryTicket.active(game):return ""
	if game.reserve_id!="water" or game.stop+1>=Map.MAPS.size():return ""
	return preload("res://src/regional/line/book.gd").NAMES[game.stop+1]

func _practice_mode(_index:int,requested:int,_challenge:bool)->int:
	return requested

func _continue_line():
	# Quick play retains the classic roster and four-stop ending.
	stop=game.stop+1
	mode=_practice_mode(stop,game.mode,false)
	challenge=false
	overtime=false
	reserve_id="water"
	fitting=0 if fitting_blocked(game.fitting) else game.fitting
	_remember_route()
	new_run(false,[stop,mode,fitting])

func _return_to_campaign(target:String):
	if DryTicket.active(game) and trial_ticket.press(self,target):return
	if target=="route":_route_control(target)
	else:show_title()

func action(key:String):
	if ending:
		if key=="route":close_ending()
		else:return
	if guide:
		if key=="resume":close_guide()
		return
	# A stale click or an unrelated shortcut must never confirm a departure.
	if modal=="leave":
		if key not in ["resume","leave_now"]:return
		var target:=leave_target
		leave_target=""
		modal="pause"
		if key=="leave_now" and target:_return_to_campaign(target)
		overlay.queue_redraw()
		return
	if modal=="pause" and key in ["route","menu"]:
		leave_target=key
		modal="leave"
		overlay.queue_redraw()
		return
	if key=="next_stop":
		if next_stop_name():_continue_line()
		return
	if key=="skip_training" and modal in ["","pause"] and lesson:
		tutor.finish()
		return
	if trial_ticket.press(self,key):
		overlay.queue_redraw()
		sound.play("select")
		return
	if key=="retry_wave":
		retry_wave()
		return
	if key=="catalog" or (key=="help" and modal in ["menu","pause"]):
		show_guide()
		return
	if modal=="menu" and key=="training":
		if process_mode!=Node.PROCESS_MODE_DISABLED:
			load("res://src/regional/line/training_desk.gd").open_title(self)
		return
	if key in ["benchmark","uncapped"] and title_scene and (modal=="menu" or (modal=="settings" and return_to=="menu")):
		modal="menu"
		if process_mode!=Node.PROCESS_MODE_DISABLED:
			load("res://src/benchmark.gd").new().open(self,key=="uncapped")
		return
	if modal=="menu" and key=="credits":
		show_ending(not profile.seen_ending)
		return
	if not modal:
		if game.line_contract>=0 and key in ["repair","sweep","reel","yard","aim"]:return
		if (key in ["sweep","reel","yard"] and game.restriction=="manual") or (key=="aim" and game.restriction=="fixed") or (key=="tool" and game.restriction=="dry"):
			note("Challenge    /    "+preload("res://src/route.gd").CHALLENGES[game.map.id],"error")
			return
	if key in ["sound","fullscreen"] or (modal=="pause" and key=="shadows"):
		_update_pref(key)
		return
	if modal!="":
		if _van_control(key) or _route_control(key):return
		if key=="stand_down" and modal=="pause":
			if game.overtime and game.phase=="build" and game.wave>1 and game.stand_down():
				cancel()
				_close_shift()
			return
		if key=="resume" and modal in ["confirm","help","settings"]:
			modal=return_to
		elif key=="resume" and modal in ["pause","ledger"]:
			modal=""
		elif key in ["help","settings"] and modal in ["menu","pause"]:
			return_to=modal
			modal=key
		elif modal=="settings":
			_update_pref(key)
			return
		elif (key=="play" and modal=="menu") or (key=="restart" and modal in ["pause","lost","won"]) or (key=="depart" and modal=="route"):
			launch_setup=[0,1,0]
			if key=="restart":launch_setup=[game.stop,game.mode,game.fitting,game.challenge,game.loadout.duplicate(),game.overtime,game.reserve_id]
			if key=="depart":
				if not profile.can_reserve(stop,reserve_id) or (reserve_id!="water" and (challenge or overtime)) or not profile.can_fit(fitting) or fitting_blocked(fitting) or (challenge and overtime) or ((challenge or overtime) and not profile.can_challenge(stop)):
					sound.play("error")
					return
				launch_setup=[stop,mode,fitting,challenge,profile.shift(stop),overtime,reserve_id]
			launch_setup[1]=_practice_mode(launch_setup[0],launch_setup[1],launch_setup.size()>3 and launch_setup[3])
			if has_save:
				return_to=modal
				preview_game=profile.restore()
				modal="confirm"
			else: new_run(false,launch_setup)
		elif key=="replace" and modal=="confirm":
			new_run(false,launch_setup)
		elif key=="continue" and modal in ["menu","route"] and has_save:
			new_run(true)
		elif key=="menu" and modal in ["pause","lost","won"]:
			show_title()
			return
		elif key=="quit" and modal=="menu":
			get_tree().quit()
		else:
			return
		sound.play("select")
		return
	if key=="van_pause":
		if not game.relief_ready():return
		key="pause"
	if tutor.practicing() and tutor.refit_action(key):return
	if tutor.practicing() and key not in ["sound","pause","spill","help","ledger","aim","tool"]: return
	if key=="aim" and tutor.practicing() and lesson!="vent":return
	if key=="spill" and tutor.practicing() and lesson not in ["rescue","release"]:return
	if key=="tool" and tutor.practicing() and lesson not in ["lift","pump"]:return
	match key:
		"pause","help","ledger":
			surveyor.stop()
			dragging = false
			return_to=""
			modal = key
			sound.play("select")
		"speed":
			speed = 3-speed
			sound.play("select")
		"aim":
			if game.fan and game.phase=="build":
				var start:=not aiming
				cancel()
				aiming=start
				sound.play("select")
		"launch":
			if game.phase=="build":
				checkpoint()
				dispatch_save.take(game,clock)
			if game.start_wave():
				if not DryTicket.active(game):tutor.launched()
				if tutor.practicing():_overview()
				cancel()
				wave_income = earned()
				wave_clear = 0.
				wave_intro = 0 if tutor.practicing() else 1.55
				sound.play("start")
		"spill","charge","blockade":
			var why:=game.spell_reason(key)
			if why:
				note(why,"error")
			elif key=="spill" and game.charging_ram():
				# B interrupts the ram directly, even if a crew or another
				# ability was selected when the countdown started.
				var cab:=game.charging_ram()
				cancel()
				if game.cast_spell("spill",Vector2(cab.x,cab.z)):note("Ram stopped","spill")
				else:note("Wait for the ram to enter the road","error")
			elif aimed_spell==key:
				cancel()
			else:
				cancel()
				aimed_spell=key
				sound.play("select")
		"tool":
			if not game.map.equipment.has("tool"):return
			if lifting:cancel()
			elif game.phase!="wave":note("Equipment runs during waves","error")
			elif game.rules.tool_status(game)!="READY":note("One use per wave","error")
			else:
				cancel()
				lifting=true
				sound.play("select")
		"view_refit":
			var post:Dictionary=overlay.ready_refit()
			if post:
				cancel()
				selected=post.id
				sound.play("select")
		"repair":
			if game.repair():
				if chosen!="" and game.scrap<game.tower_spec(chosen).cost: cancel()
				checkpoint()
				note("Depot patched    /    +1 "+Reserve.unit(game.reserve_id),"")
			else:note(overlay.repair_hint(game) if game.fitting==Game.CREW_VAN or game.wave>=Game.REPAIR_WAVE else "Repairs open in wave 5","error")
		"yard":
			var paid:=game.clear_yard()
			if paid:
				note("Recovered %d scrap    /    Road clear"%paid,"")
				checkpoint()
		"sweep":
			if game.toggle_sweep():
				checkpoint()
				note("Auto-collect on after 3 clear seconds    /    Click contested wrecks" if game.sweep else "Auto-collect off    /    Wrecks slow traffic")
		"surge":
			if game.tower_at(selected).get("type","")!="standpipe":return
			if game.use_surge(selected):note("Surge    /    1 "+Reserve.unit(game.reserve_id)+" used","spill")
			else:note("Needs a target, a ready valve and 2 "+Reserve.unit(game.reserve_id),"error")
		"reel":
			if game.toggle_reel(selected):
				checkpoint()
				note("Reel on    /    %s s for clear loads"%game.reel_seconds() if game.tower_at(selected).reel else "Reel off    /    Click to collect")
		"priority":
			var t := game.tower_at(selected)
			if game.can_change_priority(t):
				var index:int = (Game.PRIORITIES.find(t.priority)+1)%Game.PRIORITIES.size()
				if game.set_priority(selected,Game.PRIORITIES[index]):
					checkpoint()
					sound.play("select")
		"upgrade","alternate":
			var t := game.tower_at(selected)
			if not t or (key=="alternate" and not Offer.fork(t)):return
			var price:int=t.upgrade_cost
			if game.upgrade(selected,Offer.branch(t,key=="alternate")):
				checkpoint()
				transaction("upgrade",t,-price)
				if t.has("stage"):note(Offer.receipt(game,t,price),"")
				else:note("%s    /    %s    •    Level %d" % [game.tower_spec(t.type).name,game.tower_paths(t.type)[t.branch].name,t.level],"")
			elif price>0: note("Need %d more scrap"%(price-game.scrap),"error")
		"sell":
			var t := game.tower_at(selected)
			if game.sell(selected):
				checkpoint()
				transaction("sell",t,t.refund)
				cancel()
		"close": cancel()
		_ when key in game.tower_types():
			aiming=false
			choose(key)

func wreck_at(p:Vector2) -> Dictionary:
	# Overlapping hit circles on two levels belong to the closest badge.
	# At equal distance, prefer the last one painted.
	var nearest := {}
	var best := INF
	for i in range(game.wrecks.size()-1,-1,-1):
		var w := game.wrecks[i]
		var center:=Map.actor(w)+layer.position
		var distance := Map.wreck_score(w,p-center)
		if distance < best and on_board(center):
			best = distance
			nearest = w
	return nearest

func click(p:Vector2,placing_only:=false):
	if not modal and lesson and tutor.skip_rect().has_point(p):
		if not placing_only: action("skip_training")
		return
	var key:String = overlay.hit(p)
	if key!="":
		if not placing_only and overlay.current_offer(key): action(key)
		return
	if navigation.blocks(p):
		if not placing_only:navigation.activate(p)
		return
	if modal!="" or not on_board(p): return
	if tutor.practicing():
		if game.line_contract<0 and wind.hit(p):action("aim")
		else:tutor.click(p)
		return
	if aimed_spell:
		var point:=game.spill_aim(Map.ground(p-layer.position))
		if game.cast_spell(aimed_spell,point):
			cancel()
		else:
			var why:=game.spell_reason(aimed_spell)
			note(why if why else "Aim at the road","error")
		return
	if game.line_contract<0 and aiming and game.fan:
		if game.aim_fan(wind.angle(p)):
			aiming=false
			sound.play("aim_fan")
			checkpoint()
		return
	if game.line_contract<0 and wind.hit(p) and not wreck_at(p) and tower_at_pixel(p)<0:
		action("aim")
		return
	if lifting:
		if game.rules.has_method("pump"):
			var bank:=pump_target(p)
			if game.rules.pump(game,bank):cancel()
			else:note("Choose a numbered bank","error")
			return
		var load:=wreck_at(p)
		if load and game.rules.bank(game,load.id):cancel()
		else:note("Choose a loose wreck. Free occupied loads first.","error")
		return
	var wreck := wreck_at(p)
	if not placing_only and wreck:
		if not game.rules.can_collect(game,wreck):note("Interrupt the repair with water or destroy the flatbed","error")
		elif not game.collect(wreck.id): note("Break the tow line to recover the wreck","error")
		else: checkpoint()
		return
	if chosen!="":
		var pos := Notes.foot(game,p-layer.position)
		if game.build(pos,chosen):
			tutor.placed()
			checkpoint()
			transaction("build",game.towers.back(),-game.tower_spec(chosen).cost)
			cancel()
		else:
			var why := game.site_reason(pos,chosen)
			if not why:
				var cost:int=game.tower_spec(chosen).get("cost",0)
				why="Need %d more scrap"%(cost-game.scrap) if cost>game.scrap else "Crew off shift"
			note(why,"error")
		return
	var id := tower_at_pixel(p)
	if id==-1 or selected==id:
		cancel()
	else:
		cancel()
		selected = id
		sound.play("select")

func _input(event):
	if modal=="settings" and overlay.keyboard.active:
		overlay.keyboard.input(overlay,event)
		return
	if not modal and not ending and not guide and event is InputEventKey:
		event=overlay.Bindings.road_input(event,prefs,false)
	if preload("res://src/window_controls.gd").matches(event):
		toggle_fullscreen()
		return
	overlay.quiet.input(overlay,event,overlay.ui_zoom())
	if guide:return
	if (overlay.key_survey.visible or (event is InputEventKey and event.shift_pressed)) and not modal and not ending and not overlay.drawn_modal and not tutor.practicing() and game.phase in ["build","wave"]:
		var area:=Rect2(0,48.*overlay.ui_zoom()-Frame.extra,1280,720.+2.*Frame.extra-118.*overlay.ui_zoom())
		if overlay.key_survey.handle(event,cursor,area):
			if overlay.menu_cursor:overlay.menu_cursor.clear()
			surveyor.stop()
			dragging=false
			cursor=overlay.key_survey.point
			if overlay.key_survey.submit and on_board(cursor) and not overlay.hit(cursor):click(cursor)
			overlay.queue_redraw()
			return
	# A repeated field command on the last painted frame of Pause must
	# never fall through to Enter's unrelated Start wave shortcut.
	if not modal and not ending and event is InputEventKey and event.shift_pressed and event.keycode in [KEY_ENTER,KEY_KP_ENTER]:return
	if not ending and overlay.drawn_modal==modal and (modal or overlay.menu_cursor or (event is InputEventKey and event.keycode==KEY_TAB)):
		if overlay.navigate(event,true):return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F8 and not (event.meta_pressed or event.ctrl_pressed) and modal in ["","settings","pause"]:
		_update_pref("fade_hud")
		overlay.queue_redraw()
		return
	if ending:
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:ending.advance()
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_SPACE,KEY_ENTER,KEY_RIGHT]:ending.advance()
			elif event.keycode==KEY_ESCAPE:
				if ending.page==3:close_ending()
				else:ending.show_credits()
		return
	if event is InputEventMouse or event is InputEventGesture:
		cursor = event.position
	# The mouse may have been released outside the window. Keep the
	# selected card, but never complete a stale drag with a later release.
	if dragging and event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT)==0:
		dragging=false
	if not modal and not tutor.practicing() and surveyor.handle(event,cursor-layer.position,on_board(cursor)):
		if surveyor.panning or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_MIDDLE):
			dragging=false
		return
	if event is InputEventMouseButton and event.pressed:
		# The second click on Resume can arrive before the next draw.
		# Keep the selected order, but only send it to a visible road.
		if not modal and overlay.drawn_modal!="":return
		if event.button_index==MOUSE_BUTTON_LEFT and not (OS.get_name()=="macOS" and event.ctrl_pressed):
			var card:String = overlay.hit(cursor)
			click(cursor)
			dragging = card in game.tower_types() and chosen==card and modal==""
		elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			cancel()
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if dragging and chosen!="" and on_board(cursor) and modal=="":
			click(cursor,true)
		dragging = false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.meta_pressed or event.ctrl_pressed: return
		match event.keycode:
			KEY_ESCAPE:
				if modal!="": action("resume")
				elif chosen!="" or selected>=0 or aimed_spell or aiming or lifting: cancel()
				else: action("pause")
			KEY_P: action("resume" if modal!="" else "pause")
			KEY_Y:
				if can_retry_wave() and not overlay.showing_breach():action("retry_wave")
			KEY_L: action("catalog")
			KEY_H: action("resume" if modal=="help" else "help")
			KEY_SPACE, KEY_ENTER: action(("resume_line" if prefs.get("line_stop",0) else "continue" if has_save else "begin_line" if profile.first_launch() else "regional") if modal=="menu" else ("depart" if modal=="route" else "launch"))
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
				var index:=int(event.keycode-KEY_1)
				if index<game.tower_types().size():action(game.tower_types()[index])
			KEY_Q, KEY_U, KEY_E, KEY_I:
				var post:=game.tower_at(selected)
				if Offer.accepts(post,event.keycode):
					action("alternate" if event.keycode in [KEY_E,KEY_I] else "upgrade")
			KEY_DELETE:
				if not modal and selected>=0:action("sell")
			KEY_G: action("aim")
			KEY_B,KEY_A,KEY_Z:
				if not modal:action({KEY_B:"spill",KEY_A:"charge",KEY_Z:"blockade"}[event.keycode])
			KEY_V:
				# A repeated key before the first repaint must not also
				# toggle the crew assigned to the next wave.
				action("yard" if game.yard_ready() or overlay.controls.has("yard") else "sweep")
			KEY_J: action("repair")
			KEY_C: action("tool")
			KEY_R: action("reel")
			KEY_S: action("surge")
			KEY_K:
				if not modal or modal in ["pause","settings"]:
					_update_pref("tilt%d"%((prefs.tilt+1)%Map.TILTS.size()))
					if not modal:note("Camera    /    "+overlay.TILTS[prefs.tilt])
			KEY_T: action("priority")
			KEY_F: action("speed")
			KEY_M: action("sound")
			KEY_F3: diagnostics.toggle()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		surveyor.stop()
		dragging = false
		if game and game.phase=="wave" and modal=="": modal="pause"
