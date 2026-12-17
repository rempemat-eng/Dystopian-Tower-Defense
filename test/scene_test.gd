extends SceneTree
## Integration smoke test with the same input events and scene used for play.
var Map := preload("res://src/map.gd").new()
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
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	for i in 4: await process_frame
	app = current_scene
	app.set_process(false)
	check(app.modal=="menu" and app.title_scene!=null,"Start on title screen")
	var meter=app.diagnostics
	check(not meter.visible and not meter.is_processing(),"No overlay overhead before F3")
	press(KEY_F3)
	check(meter.visible and meter.is_processing() and app.modal=="menu","F3 on title")
	check("1280 × 720" in meter.resolution and not meter.renderer.is_empty(),"Actual world resolution and renderer")
	meter.sample(1)
	for i in 23:meter.sample(20000*(i+1)+1)
	check(meter.sample(500001) and is_equal_approx(meter.fps,48.) and is_equal_approx(meter.average,500./24) and meter.worst==40.,"Wall time, mean and peak over half a second")
	press(KEY_F3)
	check(not meter.visible and not meter.is_processing() and meter.fps==0.,"F3 stops samples and clears stale readings")
	press(KEY_1)
	check(app.chosen.is_empty(),"Cannot build behind main menu")
	tap(center("help"))
	check(app.modal=="help","Field guide opens")
	press(KEY_ESCAPE)
	await refresh()
	check(app.modal=="menu","Guide returns to menu")
	check("begin_line" in app.overlay.controls and "regional" in app.overlay.controls,"First dispatch and line advertised")
	# This test continues through the original quick-play campaign.
	app.action("play")
	await refresh()
	check(app.modal=="" and app.title_scene==null,"Enter play")
	tap(center("ledger"))
	check(app.modal=="ledger","Ledger pauses")
	press(KEY_ESCAPE)
	await refresh()
	var site := Vector2(-2.59,2.64)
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
	press(KEY_F3)
	check(app.diagnostics.visible and app.modal=="pause" and app.game.enemies.front().distance==start,"F3 samples pause without changing it")
	press(KEY_F3)
	await refresh()
	tap(center("settings"))
	await refresh()
	tap(center("shadows"))
	check(not app.rigs.sun.shadow_enabled,"Disable shadows in Settings")
	press(KEY_ESCAPE)
	await refresh()
	press(KEY_P)
	# Keep the original unspent build budget for the later refit test.
	var budget:int=app.game.scrap
	app.game._earn("salvage",app.game.spill_cost())
	press(KEY_B)
	check(app.spilling and app.game.water==20,"Keyboard arms spill without spending")
	tap(Map.screen(Map.LAKE))
	check(app.spilling and app.game.scrap==budget+app.game.spill_cost() and app.game.water==20,"Invalid spill aim costs nothing")
	press(KEY_ESCAPE)
	check(not app.spilling,"Cancel spill without charge")
	await refresh()
	tap(center("spill"))
	tap(Map.screen(Map.road[67]))
	check(not app.spilling and app.game.scrap==budget and app.game.water==20 and not app.game.charged,"Confirm on road spends only scrap")
	press(KEY_B)
	check(not app.spilling and app.game.water==20,"Cannot arm a spent spillway")
	press(KEY_F)
	check(app.speed==2,"Double speed")
	for i in 500: app._process(.1)
	check(app.game.wave==2 and app.game.phase=="build","First wave complete")
	tap(Map.screen(Map.start_site))
	await refresh()
	tap(center("priority"))
	check(app.game.tower_at(1).priority=="first","Click changes automatic choice to first")
	press(KEY_T)
	check(app.game.tower_at(1).priority=="last","Click for last")
	press(KEY_T)
	check(app.game.tower_at(1).priority=="strongest","T for strongest")
	press(KEY_T)
	check(app.game.tower_at(1).priority=="weakest","T for weakest")
	press(KEY_T)
	check(app.game.tower_at(1).priority=="smart","Priority wraps to automatic")
	tap(center("alternate"))
	check(app.game.tower_at(1).level==2 and app.game.tower_at(1).branch==1,"Choose branch two by click")
	await refresh()
	tap(center("sell"))
	check(app.game.tower_at(1).is_empty(),"Sell button refunds the selected tower")
	press(KEY_P)
	await refresh()
	tap(center("restart"))
	await refresh()
	check(app.modal=="confirm","Ask before discarding a checkpoint")
	tap(center("replace"))
	await refresh()
	check(app.game.wave==1 and app.game.towers.size()==1 and app.modal=="","Restart initializes a fresh run")
	drag_card(center("winch"),Map.screen(site))
	check(app.game.towers.size()==2 and app.game.towers.back().type=="winch","Drag to place")
	# Dropping an unaffordable card must not deploy a previously selected one.
	press(KEY_P)
	await refresh()
	tap(center("restart"))
	await refresh()
	check(app.modal=="confirm","Ask before discarding a checkpoint")
	tap(center("replace"))
	await refresh()
	tap(center("repeater"))
	tap(Map.screen(site))
	press(KEY_1)
	drag_card(center("sight"),Map.screen(Map.sites[4]))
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
	check(app.modal=="leave","Confirm leaving before ending the attempt")
	tap(center("leave_now"))
	await refresh()
	check(app.modal=="menu","Can return to title")
	tap(center("play"))
	await refresh()
	tap(center("replace"))
	await refresh()
	check(app.game.scrap==160 and app.effects.is_empty() and app.game.towers[0].level==1,"Quick play starts a clean game")
	# Render and validate both choices and both post-purchase states on every chassis.
	for type in app.game.TYPES:
		for branch in 2:
			app.new_run()
			var issued=app.game.loadout.duplicate()
			if type not in issued:issued[-1]=type
			check(app.game.set_loadout(issued,true),"Issue "+type)
			app.game.scrap=1000
			check(app.game.build(site,type),"Install "+type)
			tap(Map.screen(site))
			await refresh()
			var branch_data:Dictionary=app.game.BRANCHES[type][branch]
			var book:Font=app.overlay.book
			check(book.get_string_size(branch_data.description,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<213, "Branch text fits "+type)
			tap(center("upgrade" if branch==0 else "alternate"))
			await refresh()
			var tower:Dictionary=app.game.towers.back()
			check(tower.level==2 and tower.branch==branch and app.rigs.instances[-2].level==2, "Visible branch "+type)
			tap(center("upgrade"))
			await refresh()
			check(tower.level==3 and not app.overlay.controls.has("upgrade") and app.rigs.instances[-2].level==3, "Final model "+type)
	app.new_run()
	# Two wrecks on the same pixel must collect front to back, once each.
	for j in 2:
		app.game.wrecks.append({"distance":44.0,"id":j,"x":0.0,"z":-5.25,"owner":-1,"hooked":false,"angle":0.0,"value":6+4*j})
	await refresh()
	press(KEY_2)
	tap(Map.screen(Vector2(0,-5.25)))
	check(app.game.scrap==170 and app.game.wrecks.size()==1 and app.chosen=="comb","Topmost wreck wins over placement")
	tap(Map.screen(Vector2(0,-5.25)))
	check(app.game.scrap==176 and app.game.wrecks.is_empty(),"Underlying wreck still collectible")
	app.new_run()
	press(KEY_SPACE)
	app.game.water=2
	press(KEY_B)
	app.game._make_enemy(app.game.CONVOY.b,100).distance=app.game._distances.back()-.01
	app._process(.1)
	check(app.game.water==1 and app.spilling,"A leak cannot block a paid call at one water")
	press(KEY_ESCAPE)
	press(KEY_A)
	check(not app.aimed_spell and app.notice=="Unlocks at stop 3","Blasting charge locked with clear feedback")
	app.game.spell_count=3
	app.game.scrap=200
	await refresh()
	press(KEY_A)
	check(app.aimed_spell=="charge" and "fuse" in app.overlay.spell_aim("charge"),"A arms a charge and previews its fuse")
	tap(Map.screen(Map.road[67]))
	check(app.game.charge and not app.aimed_spell and app.game.scrap==120,"Charge lands at the aim point for 80 scrap")
	tap(center("blockade"))
	check(app.aimed_spell=="blockade","Roadblock card arms its own preview")
	press(KEY_Z)
	check(not app.aimed_spell,"Second keypress clears the roadblock")
	press(KEY_Z)
	tap(Map.screen(Map.road[120]))
	check(app.game.blockade and not app.aimed_spell and app.game.scrap==50,"Z confirms roadblock independently")
	press(KEY_A)
	check(not app.aimed_spell and "Ready in" in app.notice,"Cooldown refuses a second explosive")
	app.new_run()
	app.game.build(site,"mortar")
	check(not app.prefs.shake,"World movement is opt-in")
	app._update_pref("shake")
	press(KEY_SPACE)
	for frame in 205:
		app._process(.1)
		if app.layer.position.y>0: break
	check(app.layer.position.y==3 and app.overlay.position==Vector2.ZERO,"Stovepipe impact moves only world")
	check(app.ground.position==app.layer.position and app.effects_layer.position==app.layer.position,"World layers stay registered")
	check(app.tower_at_pixel(Map.screen(site)+app.layer.position-Vector2(0,49)*Map.model_scale())==2,"Select high tower during impact")
	check(app.tower_at_pixel(Map.screen(Map.start_site)+app.layer.position)==1,"Rear base remains clickable behind tall model")
	check(app.layer.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"Crisp world sampling")
	var frozen:float=app.clock
	var before:Vector2=app.layer.position
	press(KEY_P)
	app._process(.1)
	check(before==app.layer.position and app.clock==frozen,"Pause freezes clock and kick")
	press(KEY_P)
	for frame in 4: app._process(.05)
	check(app.layer.position==Vector2.ZERO,"Impact settles without drift")
	app._update_pref("shake")
	app.kick_age=0.
	app._camera(.02)
	check(app.layer.position==Vector2.ZERO and app.effects_layer.position==Vector2.ZERO,"Turning movement off keeps the next impact steady")
	app.sound.mute(true)
	await create_timer(.25).timeout
	print("Scene controls: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
