extends Node2D
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
var game := Game.new()
var rigs := preload("res://src/rigs.gd").new()
var sound := preload("res://src/audio.gd").new()
var ground := preload("res://src/ground.gd").new()
var overlay := preload("res://src/hud.gd").new()
var effects_layer := preload("res://src/fx.gd").new()
var chosen := ""
var selected := -1
var modal := ""
var muted := false
var dragging := false
var speed := 1
var clock := 0.0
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
	var layer := Sprite2D.new()
	layer.centered = false
	layer.texture = rigs.get_texture()
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://src/ink.gdshader")
	layer.material = ink
	add_child(layer)
	add_child(ground)
	add_child(effects_layer)
	add_child(overlay)
	add_child(sound)

func _process(delta):
	if modal.is_empty():
		var dt:float = minf(delta,.15)*speed
		clock += dt
		duration -= delta
		for i in range(effects.size()-1,-1,-1):
			effects[i].age += dt
			if effects[i].age >= effects[i].duration:
				effects.remove_at(i)
		var old_phase := game.phase
		game.step(dt)
		for e in game.events:
			e.age = 0.0
			e.duration = .75
			if e.kind=="shot":
				e.duration = {"arc":.17,"repeater":.1,"mortar":.32,"flare":.19,"winch":.23}[e.type]
				sound.play(e.type)
			else:
				sound.play(e.kind)
			effects.append(e)
		game.events.clear()
		if old_phase!=game.phase:
			if game.phase=="build":
				note("Road clear!   +50 scrap     /     Prepare for wave %d" % game.wave,"clear")
			else:
				modal = game.phase
				sound.play(modal)
		rigs.sync(game,clock)
	var preview_type := chosen if modal=="" and on_board(cursor) else ""
	var pos := Map.ground(cursor)
	rigs.preview(preview_type,pos,preview_type!="" and game.can_build(pos))
	ground.queue_redraw()
	overlay.queue_redraw()
	effects_layer.queue_redraw()

func note(message:String,cue:String="select"):
	duration = 2.4
	notice = message
	sound.play(cue)

func on_board(p:Vector2) -> bool:
	return p.x>=0 and p.x<1280 and p.y>=62 and p.y<606

func tower_at_pixel(p:Vector2) -> int:
	var nearest := -1
	var distance := 32.0
	for t in game.towers:
		var offset := p-Map.screen(Vector2(t.x,t.z))
		var d := (offset+Vector2(0,12)).length()
		if d<distance:
			nearest = t.id
			distance = d
	return nearest

func cancel():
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
		elif key=="resume" and modal in ["pause","help"]:
			modal = ""
		elif key=="restart" and modal!="help":
			cancel()
			game = Game.new()
			effects.clear()
			modal = ""
			speed = 1
			clock = 0
		elif key=="quit" and modal!="help":
			get_tree().quit()
		else:
			return
		sound.play("select")
		return
	match key:
		"pause","help":
			modal = key
			sound.play("select")
		"speed":
			speed = 3-speed
			sound.play("select")
		"switch":
			if game.switch_lane():
				note("Floodway    /    Ground traffic moves 25% slower" if game.lane else "Furnace    /    Earn 4 extra scrap per kill","switch")
			else: note("Switch ready in %.1fs"%game.switch_cd,"error")
		"launch":
			if game.start_wave():
				cancel()
				sound.play("start")
		"boost":
			if game.boost(): note("Overdrive!   Double fire rate for 5 seconds","boost")
			elif game.phase=="build": note("Overdrive is available once per wave")
			else: note("Overdrive recharges next wave","error")
		"upgrade","alternate":
			if game.upgrade(selected,int(key=="alternate")): sound.play("build")
			elif game.tower_at(selected).get("upgrade_cost",0)>0: note("Not enough scrap","error")
		"sell":
			if game.sell(selected):
				sound.play("salvage")
				cancel()
		"close": cancel()
		"repeater","arc","mortar","winch","flare": choose(key)

func click(p:Vector2):
	var key:String = overlay.hit(p)
	if key!="":
		action(key)
		return
	if modal!="" or not on_board(p): return
	for w in game.wrecks:
		if p.distance_to(Map.screen(Vector2(w.x,w.z)))<22:
			game.collect(w.id)
			return
	if p.distance_to(Map.screen(Vector2(-6,0)))<25:
		action("switch")
		return
	if chosen!="":
		var pos := Map.ground(p)
		if game.build(pos,chosen):
			cancel()
			sound.play("build")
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
			dragging = overlay.hit(cursor) in Game.TYPES and modal==""
			click(cursor)
		elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			cancel()
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if dragging and chosen!="" and on_board(cursor) and modal=="":
			click(cursor)
		dragging = false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F and event.meta_pressed and event.ctrl_pressed:
			toggle_fullscreen()
			return
		if event.meta_pressed or event.ctrl_pressed: return
		match event.keycode:
			KEY_ESCAPE:
				if modal!="": action("resume")
				elif chosen!="" or selected>=0: cancel()
				else: action("pause")
			KEY_P: action("resume" if modal!="" else "pause")
			KEY_H: action("resume" if modal=="help" else "help")
			KEY_SPACE, KEY_ENTER: action("launch")
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: action(Game.TYPES.keys()[event.keycode-KEY_1])
			KEY_U: action("upgrade")
			KEY_I: action("alternate")
			KEY_B: action("boost")
			KEY_R: action("switch")
			KEY_F: action("speed")
			KEY_M: action("sound")
			KEY_F11: toggle_fullscreen()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and game and game.phase=="wave" and modal=="":
		modal="pause"
