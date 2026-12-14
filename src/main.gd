extends Node2D
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var game := Game.new()
var rigs := preload("res://src/rigs.gd").new()
var sound := preload("res://src/audio.gd").new()
var ground := preload("res://src/ground.gd").new()
var overlay := preload("res://src/hud.gd").new()
var effects_layer := preload("res://src/fx.gd").new()
var spilling := false
var chosen := ""
var selected := -1
var modal := "menu"
var title_scene:Node2D
var wave_intro := 0.0
var wave_income := 0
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
var effects: Array[Dictionary] = []

func _ready():
	if DisplayServer.get_name() != "headless":
		var usable := DisplayServer.screen_get_usable_rect()
		var window := get_window()
		if window.size.x > usable.size.x or window.size.y+55 > usable.size.y:
			var scale_factor := minf(usable.size.x/1280.0,(usable.size.y-55)/720.0)
			window.size = Vector2i(Vector2(1280,720)*scale_factor)
			window.move_to_center()
	add_child(rigs)
	rigs.sync(game,0)
	layer.centered = false
	layer.texture = rigs.get_texture()
	ink.shader = preload("res://src/ink.gdshader")
	layer.material = ink
	add_child(layer)
	add_child(ground)
	add_child(effects_layer)
	add_child(overlay)
	add_child(sound)
	show_title()

func show_title():
	sound.reset_traffic()
	cancel()
	dragging = false
	modal = "menu"
	title_scene = preload("res://src/title.gd").new()
	add_child(title_scene)
	move_child(title_scene,overlay.get_index())
	rigs.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if DisplayServer.get_name()!="headless": sound.play("menu")

func new_run():
	sound.reset_traffic()
	if title_scene:
		title_scene.queue_free()
		title_scene = null
		rigs.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	cancel()
	dragging = false
	game = Game.new()
	effects.clear()
	modal = ""
	wave_intro = 0
	speed = 1
	clock = 0
	kick_age = 1.0
	_camera(0)
	rigs.sync(game,clock)

func transaction(kind:String,t:Dictionary,value:int):
	game.events.append({"kind":kind,"x":t.x,"z":t.z,"value":value})

func earned() -> int:
	var d := game.ledger
	return d.bounty+d.salvage+d.tags+d.waves

func _process(delta):
	if modal.is_empty():
		var dt:float = minf(delta,.15)*speed
		clock += dt
		duration -= delta
		wave_intro = maxf(0,wave_intro-delta)
		for i in range(effects.size()-1,-1,-1):
			effects[i].age += dt
			if effects[i].age >= effects[i].duration:
				effects.remove_at(i)
		var old_phase := game.phase
		game.step(dt)
		if spilling and game.water<=1:
			cancel()
			note("Keep the last water in the depot","error")
		for e in game.events:
			e.age = 0.0
			e.duration = .75
			if e.kind=="shot":
				rigs.animate(e,clock)
				if e.type=="mortar": kick_age = 0.0
				e.duration = {"arc":.23,"repeater":.14,"mortar":.44,"flare":.19,"winch":.28}[e.type]
				if not e.jump: sound.play(e.type)
			else:
				sound.play(e.kind)
			effects.append(e)
		game.events.clear()
		if old_phase!=game.phase:
			spilling = false
			if game.phase=="build":
				note("Wave %02d clear     +%d scrap     /     Includes %d clear bonus" % [game.wave-1,earned()-wave_income,Game.CLEAR_BONUS],"clear")
			else:
				modal = game.phase
				sound.play(modal)
		rigs.sync(game,clock)
		_camera(delta)
	sound.sync_traffic(game.enemies,speed,modal!="")
	var preview_type := chosen if modal=="" and on_board(cursor) and (dragging or not wreck_at(cursor)) else ""
	var pos := Map.ground(cursor-layer.position)
	rigs.preview(preview_type,pos,preview_type!="" and game.can_build(pos))
	ground.queue_redraw()
	overlay.queue_redraw()
	effects_layer.queue_redraw()

func _camera(delta:float):
	# An immediate downward impact, one small rebound, and rest. The HUD
	# and cursor stay fixed, and all three world layers move as one.
	var lift := 0.0
	if kick_age < .17:
		lift = 3.0*cos(kick_age*38.0)*exp(-kick_age*12.0)
		kick_age += delta
	layer.position = Vector2(0,roundf(lift))
	ground.position = layer.position
	effects_layer.position = layer.position
	ink.set_shader_parameter("heat_time",clock)

func note(message:String,cue:String="select"):
	duration = 2.4
	notice = message
	sound.play(cue)

func on_board(p:Vector2) -> bool:
	return p.x>=0 and p.x<1280 and p.y>=48 and p.y<650

func tower_at_pixel(p:Vector2) -> int:
	var nearest := -1
	var distance := 32.0
	for t in game.towers:
		var offset := p-layer.position-Map.screen(Vector2(t.x,t.z))
		var top:float = {"arc":52,"flare":45,"mortar":48,"winch":32,"repeater":25}[t.type]
		top *= 1+.13*(t.level-1)
		var d := offset.distance_to(Vector2(0,clampf(offset.y,-top,0.))) + absf(offset.y)*.12
		if d<distance:
			nearest = t.id
			distance = d
	return nearest

func cancel():
	spilling = false
	selected = -1
	chosen = ""
	duration = 0

func choose(type:String):
	if chosen==type:
		cancel()
	elif game.scrap<Game.TYPES[type].cost:
		note("Need %d more scrap" % (Game.TYPES[type].cost-game.scrap),"error")
	else:
		cancel()
		chosen = type
		sound.play("select")

func toggle_fullscreen():
	var window := get_window()
	window.mode = Window.MODE_WINDOWED if window.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func action(key:String):
	if key=="sound":
		muted = !muted
		sound.mute(muted)
		sound.play("select")
		return
	if key=="fullscreen":
		toggle_fullscreen()
		return
	if modal!="":
		if key=="shadows" and modal=="pause":
			rigs.sun.shadow_enabled = not rigs.sun.shadow_enabled
		elif key=="resume" and modal in ["pause","help","ledger"]:
			modal = "menu" if title_scene else ""
		elif key=="help" and modal=="menu":
			modal = "help"
		elif key=="play" and modal=="menu" or key=="restart" and modal in ["pause","lost","won"]:
			new_run()
		elif key=="menu" and modal in ["pause","lost","won"]:
			show_title()
			return
		elif key=="quit" and modal=="menu":
			get_tree().quit()
		else:
			return
		sound.play("select")
		return
	match key:
		"pause","help","ledger":
			dragging = false
			modal = key
			sound.play("select")
		"speed":
			speed = 3-speed
			sound.play("select")
		"launch":
			if game.start_wave():
				cancel()
				wave_income = earned()
				wave_intro = 1.55
				sound.play("start")
		"spill":
			if spilling:
				cancel()
			elif game.phase!="wave": note("Open the spillway during a wave","error")
			elif game.water<=1: note("Keep the last water in the depot","error")
			elif not game.charged: note("The spillway refills next wave","error")
			else:
				cancel()
				spilling = true
				sound.play("select")
		"priority":
			var t := game.tower_at(selected)
			if t:
				var index:int = (Game.PRIORITIES.find(t.priority)+1)%Game.PRIORITIES.size()
				if game.set_priority(selected,Game.PRIORITIES[index]): sound.play("select")
		"upgrade","alternate":
			if key=="alternate" and game.tower_at(selected).get("level",0)!=1: return
			var t := game.tower_at(selected)
			var price:int = t.get("upgrade_cost",0)
			if game.upgrade(selected,int(key=="alternate")):
				transaction("upgrade",t,-price)
				note("%s    /    %s    •    Level %d" % [Game.TYPES[t.type].name,Game.BRANCHES[t.type][t.branch].name,t.level],"select")
			elif price>0: note("Need %d more scrap"%(price-game.scrap),"error")
		"sell":
			var t := game.tower_at(selected)
			if game.sell(selected):
				transaction("sell",t,t.refund)
				cancel()
		"close": cancel()
		"repeater","arc","mortar","winch","flare": choose(key)

func wreck_at(p:Vector2) -> Dictionary:
	# Later wrecks are painted on top. Hit testing must agree when two
	# vehicles break down at almost the same place.
	for i in range(game.wrecks.size()-1,-1,-1):
		var w := game.wrecks[i]
		if (p-layer.position).distance_squared_to(Map.screen(Vector2(w.x,w.z))) < 22*22:
			return w
	return {}

func click(p:Vector2,placing_only:=false):
	var key:String = overlay.hit(p)
	if key!="" and not placing_only:
		action(key)
		return
	if modal!="" or not on_board(p): return
	if spilling:
		if game.use_spill(Map.ground(p-layer.position)):
			cancel()
		else: note("Choose a point on the road","error")
		return
	var wreck := wreck_at(p)
	if not placing_only and wreck:
		if not game.collect(wreck.id): note("Break the tow line to recover the wreck","error")
		return
	if chosen!="":
		var pos := Map.ground(p-layer.position)
		if game.build(pos,chosen):
			transaction("build",game.towers.back(),-Game.TYPES[chosen].cost)
			cancel()
		else:
			var why := Map.reason(pos)
			note(why if why else "Too close to another tower","error")
		return
	var id := tower_at_pixel(p)
	if id==-1 or selected==id:
		cancel()
	else:
		cancel()
		selected = id
		sound.play("select")

func _input(event):
	if event is InputEventMouse:
		cursor = event.position
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT and not (OS.get_name()=="macOS" and event.ctrl_pressed):
			var card:String = overlay.hit(cursor)
			click(cursor)
			dragging = card in Game.TYPES and chosen==card and modal==""
		elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			cancel()
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if dragging and chosen!="" and on_board(cursor) and modal=="":
			click(cursor,true)
		dragging = false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F and event.meta_pressed and event.ctrl_pressed:
			toggle_fullscreen()
			return
		if event.meta_pressed or event.ctrl_pressed: return
		match event.keycode:
			KEY_ESCAPE:
				if modal!="": action("resume")
				elif chosen!="" or selected>=0 or spilling: cancel()
				else: action("pause")
			KEY_P: action("resume" if modal!="" else "pause")
			KEY_H: action("resume" if modal=="help" else "help")
			KEY_SPACE, KEY_ENTER: action("play" if modal=="menu" else "launch")
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: action(Game.TYPES.keys()[event.keycode-KEY_1])
			KEY_U: action("upgrade")
			KEY_I: action("alternate")
			KEY_B: action("spill")
			KEY_T: action("priority")
			KEY_F: action("speed")
			KEY_M: action("sound")
			KEY_F11: toggle_fullscreen()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		dragging = false
		if game and game.phase=="wave" and modal=="": modal="pause"
