extends SceneTree
## Integration smoke test with the same input events and scene used for play.
const Map = preload("res://src/map.gd")
var app
var checks := 0
var failed := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	checks += 1
	if not ok:
		failed += 1
		push_error(what)

func tap(point:Vector2):
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func press(code:Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func drag_card(start:Vector2,finish:Vector2):
	var event := InputEventMouseButton.new()
	event.position = start
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.position = finish
	event.pressed = false
	root.push_input(event,true)

func refresh():
	app._process(0)
	await process_frame

func center(key:String) -> Vector2:
	return app.overlay.controls[key].get_center()

func run():
	change_scene_to_file("res://main.tscn")
	for i in 4: await process_frame
	app = current_scene
	app.set_process(false)
	check(app.modal=="menu" and app.title_scene!=null,"Start on title screen")
	press(KEY_1)
	check(app.chosen.is_empty(),"Cannot build behind main menu")
	tap(center("help"))
	check(app.modal=="help","Field guide opens")
	press(KEY_ESCAPE)
	await refresh()
	check(app.modal=="menu","Guide returns to menu")
	tap(center("play"))
	await refresh()
	check(app.modal=="" and app.title_scene==null,"Enter play")
	tap(center("ledger"))
	check(app.modal=="ledger","Ledger pauses")
	press(KEY_ESCAPE)
	await refresh()
	var site := Vector2(-10.77,2.55)
	tap(center("mortar"))
	tap(Map.screen(Map.LAKE))
	check(app.game.towers.size()==1 and app.chosen=="mortar","Keep placement active over water")
	tap(Map.screen(site))
	check(app.game.towers.size()==2 and app.game.scrap==app.game.START_SCRAP-app.game.TYPES.mortar.cost,"Mouse builds a mortar")
	check(Vector2(app.game.towers[1].x,app.game.towers[1].z).is_equal_approx(site),"Unsnapped build")
	press(KEY_SPACE)
	app._process(.1)
	check(app.game.phase=="wave" and app.rigs.instances.size()==3,"First vehicle rendered")
	press(KEY_P)
	var start:float = app.game.enemies.front().distance
	app._process(.1)
	check(app.game.enemies.front().distance==start,"Pause freezes the simulation")
	await refresh()
	tap(center("shadows"))
	check(not app.rigs.sun.shadow_enabled,"Disable shadows")
	press(KEY_P)
	press(KEY_B)
	check(app.game.overdrive>0,"Overdrive keyboard shortcut")
	press(KEY_F)
	check(app.speed==2,"Double speed")
	for i in 180: app._process(.1)
	check(app.game.wave==2 and app.game.phase=="build","First wave complete")
	tap(Map.screen(Map.start_site))
	await refresh()
	tap(center("alternate"))
	check(app.game.tower_at(1).level==2 and app.game.tower_at(1).branch==1,"Choose Sky dish by click")
	await refresh()
	tap(center("sell"))
	check(app.game.tower_at(1).is_empty(),"Sell button refunds the selected tower")
	press(KEY_P)
	await refresh()
	tap(center("restart"))
	await refresh()
	check(app.game.wave==1 and app.game.towers.size()==1 and app.modal=="","Restart initializes a fresh run")
	drag_card(center("winch"),Map.screen(site))
	check(app.game.towers.size()==2 and app.game.towers.back().type=="winch","Drag to place")
	# Dropping an unaffordable card must not deploy a previously selected one.
	press(KEY_P)
	await refresh()
	tap(center("restart"))
	await refresh()
	tap(center("repeater"))
	tap(Map.screen(site))
	press(KEY_1)
	drag_card(center("flare"),Map.screen(Map.sites[4]))
	check(app.game.towers.size()==2,"A rejected drag cannot spend on the previous choice")
	press(KEY_ESCAPE)
	tap(Map.screen(Map.start_site))
	press(KEY_U)
	app.game.scrap = 500
	press(KEY_I)
	check(app.game.tower_at(1).level==2 and app.game.scrap==500,"No hidden level three purchase")
	press(KEY_U)
	check(app.game.tower_at(1).level==3 and app.game.scrap==395,"Pay exact overhaul price")
	await refresh()
	check(not app.overlay.controls.has("upgrade"),"Max level has no upgrade action")
	press(KEY_P)
	await refresh()
	tap(center("menu"))
	await refresh()
	check(app.modal=="menu","Can return to title")
	press(KEY_SPACE)
	await refresh()
	check(app.game.scrap==160 and app.effects.is_empty() and app.game.towers[0].level==1,"Space starts clean game")
	app.sound.mute(true)
	await create_timer(.25).timeout
	print("Scene controls: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
