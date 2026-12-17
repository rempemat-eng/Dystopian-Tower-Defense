extends SceneTree
## Run both standalone game loops on the real viewport in one headless process.
## No save is created. Fast-forward only the untested part of each formation.
const Mill = preload("res://test/frontier/mill/play.gd")
const Canal = preload("res://test/frontier/canal/play.gd")
const Game = preload("res://src/game.gd")
const Map = preload("res://src/map.gd")
const Books = preload("res://src/regional/books.gd")


func _initialize():
	var desk := Desk.new()
	root.add_child(desk)
	desk.call_deferred("run")


# Keep the inspector on a node while the tree changes to each actual pilot
# script. Both boots use their own factories, input controller and HUD.
class Desk extends Node:
	var port
	var checks := 0
	var failed := 0
	var site := ""

	func check(ok: bool, label: String) -> void:
		checks += 1
		if not ok:
			failed += 1
			push_error(site + " / " + label)

	func key(code: int, echo := false) -> void:
		var input := InputEventKey.new()
		input.keycode = code
		input.pressed = true
		input.echo = echo
		port.board._unhandled_input(input)

	func press(p: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
		var input := InputEventMouseButton.new()
		input.position = p
		input.button_index = button
		input.pressed = true
		port.board._unhandled_input(input)

	func redraw() -> void:
		# Don't let a slow headless host advance the convoy during assertions.
		port.live = false
		port.board.queue_redraw()
		await get_tree().process_frame
		port.live = true

	func button(code: int) -> void:
		for hit in port.buttons:
			if hit[1] == code:
				press(hit[0].get_center())
				return
		check(false, "Missing hit area for " + OS.get_keycode_string(code))

	func restart() -> void:
		if port.g.phase in ["build", "wave"] and not port.hold:
			key(KEY_P)
		key(KEY_ENTER)
		check(port.g.phase == "build" and port.g.wave == 1 and not port.hold and
			port.g.towers.size() == 1 and port.chosen == "" and port.selected == -1 and
			port.slips.is_empty() and port.g.events.is_empty(), "Fresh post, counters and input")

	func opening() -> void:
		check(port.board.refit_delta({"level":3,"type":"bell","damage":0},0)=="Fully upgraded","Final support refit needs no weapon damage fields")
		check(port.live and port.audio and port.rigs.scenery and port.g.map.id == site, "Local boot")
		check(port.g.waves.size() == 10 and port.g.mode == 1 and port.contract == 0, "Standard duty")
		check(port.entries().size() >= 4 and port.instructions(port.g) and port.local_status(port.g),
			"Guide, order and local control have copy")
		button(KEY_H)
		await redraw()
		var old_time: float = port.elapsed
		key(KEY_SPACE)
		key(KEY_1)
		key(KEY_C)
		port._process(.1)
		check(port.guide and port.buttons.size() == 1 and not port.chosen and port.contract == 0 and
			port.elapsed == old_time and port.g.phase == "build", "Guide intercepts play keys and stops the clock")
		button(KEY_H)
		await redraw()
		button(KEY_D)
		for mode in [2, 0, 1]:
			check(port.difficulty == mode and port.g.mode == mode and port.g.water == port.g.starting_water(),
				"Cycle modes and reset water")
			if mode != 1:key(KEY_D)
		button(KEY_P)
		await redraw()
		button(KEY_S)
		await redraw()
		check(port.hold and port.pause_settings,"Settings stays paused")
		var controls:Dictionary=port.board.controls
		check(not controls.has("benchmark") and not controls.has("launch") and not controls.has("dry_road"),"No live or title controls behind settings")
		check(controls.get("resume")==Rect2(544,656,192,40),"Common Back footer")
		check(controls.has("auto_graphics") and controls.has("scale_up") and controls.has("music_down"),"Shared campaign settings")
		if controls.has("music_down"):
			var volume:int=port.prefs.music
			key(KEY_TAB)
			key(KEY_ENTER)
			check(port.hold and port.prefs.music==volume-5,"Keyboard focus changes volume without restarting the stop")
			press(controls.music_up.get_center())
			check(port.prefs.music==volume,"Mouse and focus share the volume controls")
			press(controls.colorblind.get_center())
			check(port.prefs.safe and port.prefs.colorblind,"Marker contrast uses the campaign preference")
			press(controls.colorblind.get_center())
		button(KEY_M)
		button(KEY_G)
		button(KEY_T)
		key(KEY_SPACE)
		for i in 3:port._process(.14)
		check(port.hold and port.muted and port.audio._muted and port.g.phase == "build", "Pause owns input")
		check(port.preset == 0 and port.rigs._quality == 0 and is_equal_approx(Map.pitch, Map.TILTS[1]),
			"Quality and tilt update during pause")
		check(not port.rigs.sun.shadow_enabled,"Low releases full-scene shadow pass")
		for i in 2:
			key(KEY_G)
			check(port.rigs.sun.shadow_enabled==(i==1),"Only High projects full-scene shadows")
			if i==0:
				port.goto(Vector2.ZERO,1.)
				for step in 10:port.tick(0.)
				var cache=port.rigs.plate
				check(cache and cache.resolution==port.rigs.size and cache.matches(port.rigs.stage_camera)
					and cache.source==port.rigs.scenery.fixed_surface and not cache.source.visible,
					"Medium caches static ground at the current camera and exact resolution")
				var original_size:Vector2i=port.root.size
				port.root.size=Vector2i(1540,866)
				port._size()
				check(port.rigs.plate!=cache and port.rigs.plate.resolution==port.rigs.size,
					"Rebuild colour and depth when a paused window changes size")
				port.root.size=original_size
				port._size()
			else:
				check(not port.rigs.plate and port.rigs.scenery.fixed_surface.visible,"High restores the full site")
			key(KEY_T)
			for j in 3:port._process(.14)
		check(port.preset == 2 and port.tilt == 0 and is_equal_approx(Map.pitch, Map.PITCH), "View cycles back")
		key(KEY_M)
		button(KEY_ESCAPE)
		await redraw()
		check(port.hold and not port.pause_settings,"Settings returns to pause")
		button(KEY_P)
		await redraw()
		var cash:int=port.g.scrap
		port.g.scrap=1070
		await redraw()
		var ticket:Rect2=port.board.controls.get("view_refit",Rect2())
		check(ticket.has_area(),"High scrap opens a separate upgrade ticket")
		if ticket.has_area():
			press(ticket.get_center())
			check(port.selected==port.g.towers[0].id and port.g.scrap==1070,"Compare upgrades without buying")
			key(KEY_ESCAPE)
		port.g.scrap=cash
		await redraw()
		press(Vector2(640,340), MOUSE_BUTTON_WHEEL_UP)
		port._process(.1)
		check(port.lens.zoom > 1., "Wheel zoom on the playfield")
		key(KEY_HOME)
		port.goto(Vector2.ZERO,1.)
		key(KEY_X,true)
		check(port.pace == 1, "No repeat toggle on key echo")
		button(KEY_X)
		check(port.pace == 2, "Pace button")
		key(KEY_X)

	func survey() -> void:
		var camera: Camera3D=port.rigs.stage_camera
		check(port.board.get_script().get_base_script()==preload("res://src/hud.gd"),"Ledger is the campaign canvas")
		check(port.board.controls.has("speed") and port.board.controls.has("launch") and
			port.board.controls.has("spill") and port.board.controls.has("repeater"), "Campaign controls active")
		for title in [0,1,2]:
			port.lens.tilt(title,true)
			for zoom in [1.,1.65,3.]:
				var spot: Vector2=port.g.map.sites[1]
				port.goto(spot,zoom)
				check(absf(camera.rotation.x+Map.TILTS[title])<.0001 and is_equal_approx(port.rigs.world.scale.z,Map.depth(zoom)),
					"Actual pitch and stage depth at each tilt and zoom")
				var here:=Map.screen(spot)
				check(Map.ground(here).distance_to(spot)<.001, "Ground pick agrees at every tilt")
				var target:=Map.stage(Vector3(spot.x,1.15,spot.y))
				var units:=Vector2(port.rigs.size)/Vector2(1280,720)
				check(camera.unproject_position(target).distance_to((here-Map.lift(1.15))*units)<.25,
					"Height marker aligned to quarter pixel")
		port.lens.tilt(0,true)
		port.goto(Vector2.ZERO,1.)

	func stake_out(crew: String, pad: Vector2) -> void:
		var g: Game=port.g
		var stage=port.rigs
		port.cursor=Map.screen(pad)
		port.tick(0.)
		check(stage.trade==crew and is_instance_valid(stage.stake),"Borrow the actual local post before purchase")
		if not stage.stake:return
		var model: Node3D=stage.stake
		var part:=model.find_children("*","MeshInstance3D",true,false).front() as MeshInstance3D
		check(stage.approved and part.material_override==stage.green and
			Vector2(model.position.x,model.position.z).distance_to(pad)<.001,
			"Preview on the exact build site")
		port.cursor=Map.screen(g.map.start_site)
		port.tick(0.)
		check(stage.stake==model and not stage.approved and part.material_override==stage.red,
			"Moving onto an existing post refuses the site without remaking its preview")
		var money:=g.scrap
		g.scrap=g.tower_spec(crew).cost-3
		port.cursor=Map.screen(pad)
		port.tick(0.)
		check(not stage.approved and port.refusal(pad)=="Need 3 more scrap","Unaffordable posts never look valid")
		g.scrap=money
		key(KEY_P)
		check(port.hold and not stage.stake,"Hide the survey during pause")
		key(KEY_ESCAPE)
		check(not port.hold and port.chosen==crew and stage.trade==crew,"Escape resumes a paused survey without cancelling")
		key(KEY_H)
		check(port.guide and not stage.stake,"Hide the survey in the guide")
		key(KEY_H)
		port.tick(0.)
		check(stage.approved and stage.trade==crew and g.towers.size()==1,"Survey does not place or spend")

	func shop(branch: int, crew: String, plot: int) -> void:
		var g: Game = port.g
		var pad: Vector2 = g.map.sites[plot]
		check(g.tower_types().size() == 6 and g.tower_types().back() == crew, "Local sixth post")
		await redraw()
		button(KEY_6)
		check(port.chosen == crew, "Local post hot area")
		stake_out(crew,pad)
		press(Map.screen(pad), MOUSE_BUTTON_RIGHT)
		check(not port.chosen and not port.hold, "Right click cancels a purchase")
		key(KEY_6)
		var before := g.scrap
		press(Map.screen(g.map.start_site))
		check(g.scrap == before and port.chosen == crew and port.note, "Occupied sites cost nothing")
		press(Map.screen(pad))
		port.tick(0.)
		check(not port.rigs.stake and not port.rigs.trade,"Purchase clears the survey")
		check(g.towers.size() == 2 and g.towers.back().type == crew and port.selected == g.towers.back().id
			and g.scrap == before - g.tower_spec(crew).cost, "Select and charge one local post")
		if g.towers.size() < 2:return
		var post: Dictionary = g.towers.back()
		var old: String = post.priority
		key(KEY_TAB)
		check(post.priority != old, "Priority cycles through the Tab handler")
		key(KEY_TAB, true)
		check(post.priority == Game.PRIORITIES[(Game.PRIORITIES.find(old)+1)%Game.PRIORITIES.size()], "Priority ignores key echo")
		g.scrap += 200
		for level in [2, 3]:
			await redraw()
			var balance: int = g.scrap - post.upgrade_cost
			button(KEY_U if level == 3 else KEY_Q if branch == 0 else KEY_E)
			check(post.branch == branch and post.level == level and g.scrap == balance, "Refit follows the selected branch")
		port.tick(0.)
		await redraw()
		var owed: int = g.scrap + post.refund
		key(KEY_R)
		check(g.towers.size()==2 and port.selected==post.id and not port.board.controls.has("reel"),"Reel key never sells another crew")
		button(KEY_DELETE)
		key(KEY_DELETE)
		check(g.scrap == owed and g.towers.size() == 1 and port.selected == -1, "Sell once at the posted price")
		if branch==0 and "winch" in g.tower_types():
			key(KEY_1+g.tower_types().find("winch"))
			press(Map.screen(pad))
			await redraw()
			var tug:Dictionary=g.towers.back()
			check(tug.type=="winch" and not tug.reel and port.selected==tug.id,"Tow hook starts with the reel off")
			check(port.board.controls.has("reel") and not port.board.controls.reel.intersects(port.board.controls.priority),"Reel and target are separate controls")
			button(KEY_R)
			key(KEY_R,true)
			check(tug.reel and not g.tower_at(tug.id).is_empty(),"The reel button winds once despite key repeat")
			var old_priority:String=tug.priority
			key(KEY_TAB)
			check(tug.priority==Game.PRIORITIES[(Game.PRIORITIES.find(old_priority)+1)%Game.PRIORITIES.size()] and tug.reel,"Changing targets leaves the reel running")
			key(KEY_P)
			key(KEY_R)
			key(KEY_BACKSPACE)
			check(tug.reel and not g.tower_at(tug.id).is_empty(),"Pause protects the crew and reel state")
			key(KEY_P)
			key(KEY_R)
			check(not tug.reel and not g.tower_at(tug.id).is_empty(),"R toggles the reel off without a sale")
			key(KEY_BACKSPACE)
			check(g.towers.size()==1 and port.selected==-1,"Mac Delete sells the selected crew")
		key(KEY_C)
		key(KEY_D)
		check(g == port.g and port.contract == 0 and port.difficulty == 1, "Can't reroll after trading")
		restart()

	func finish() -> void:
		var g: Game = port.g
		g._cursor = g.dispatch().formation.length()
		for e in g.enemies.duplicate():
			g._kill(e)
		port.tick(Game.TICK)

	func duty() -> void:
		var g: Game = port.g
		key(KEY_F)
		if site == "mill":
			check(g.rules.open == 1 and g.rules.lock == 0, "Choose a blind before dispatch")
		else:
			check(not g.map.traffic.order and not g.rules.calls, "Cannot spend capstan in setup")
		key(KEY_SPACE)
		key(KEY_F)
		key(KEY_F)
		if site == "mill":
			check(g.rules.open == 0 and g.rules.lock > 4., "Blind lock prevents a double switch")
		else:
			check(g.map.traffic.order and g.rules.calls == 1, "Capstan only spends once")
		port.tick(Game.TICK)
		check(g.phase == "wave" and not g.enemies.is_empty(), "Dispatch reaches a real spawn")
		check(port.announcement>1.5 and port.announcement<=1.55,"Opening stamp on the first frame")
		key(KEY_P)
		var when: float = port.elapsed
		key(KEY_B)
		port._process(.11)
		check(port.elapsed == when and not port.chosen and g.charged, "Pause freezes live dispatch")
		key(KEY_ESCAPE)
		key(KEY_B)
		var pos := Map.screen(g.map.road[120])
		var water := g.water
		var purse:=g.scrap
		press(pos)
		check(g.spill and g.water == water and g.scrap==purse-g.spell_cost("spill") and not g.charged, "Spill from a map click")
		key(KEY_B)
		check(not port.chosen and g.water==water and g.scrap==purse-g.spell_cost("spill"),"Cooldown blocks a second payment")
		for index in [120,137]:
			var load_ := g._make_enemy(g.convoy.h, 1)
			load_.distance = g.map.distances[index]
			g._position(load_)
			g._kill(load_)
		key(KEY_V)
		check(g.wrecks.size() == 2, "No mass collection under fire")
		var w := g.wrecks.front() as Dictionary
		press(Map.screen(Vector2(w.x,w.z)))
		check(g.wrecks.size() == 1 and g.ledger.salvage == w.value, "Individual in-wave collection")
		finish()
		check(port.receipt>=Game.CLEAR_BONUS and port.announcement==1.95,"Paid wave receipt")
		check(g.phase == "build" and g.wave == 2 and g.ledger.waves == Game.CLEAR_BONUS and g.charged,
			"Clear pays once and restores Spillway")
		await redraw()
		var value: int = g.ledger.salvage + g.wrecks[0].value
		button(KEY_V)
		key(KEY_V)
		check(not g.wrecks and g.ledger.salvage == value, "Clear all pays once")
		g.water-=1
		g.wave = Game.REPAIR_WAVE
		await redraw()
		var cost := g.repair_cost()
		var before := g.scrap
		button(KEY_J)
		check(g.scrap == before - cost and g.water == water and g.repairs == 1, "Receipt for one water")
		restart()

	func alternate(machine: String) -> void:
		await redraw()
		button(KEY_C)
		var g: Game = port.g
		check(g.challenge and not g.overtime and not g.charged, "Dry shift before dispatch")
		await redraw()
		check("Unavailable" in port.board.spell_hint("spill"),"Dry shift keeps the Spillway off while planning")
		key(KEY_SPACE)
		key(KEY_B)
		check(not port.chosen and not g.use_spill(g.map.road[120]), "No spill in Dry shift")
		check("Unavailable" in port.board.spell_hint("spill"),"Dry shift keeps the Spillway off during traffic")
		finish()
		check(g.wave == 2 and not g.charged, "Dry shift stays dry after clear")
		restart()
		key(KEY_C)
		g = port.g
		check(not g.challenge and g.overtime and g.charged, "Overtime restores Spillway")
		key(KEY_P)
		key(KEY_O)
		check(port.hold and g.phase == "build", "No stand down before first payment")
		key(KEY_P)
		g.wave = 10
		var base := g.waves.duplicate(true)
		for wave in range(10,21):
			var row := g.dispatch()
			check(g.inspection() == (wave % 5 == 0), "Local inspection interval")
			if wave > 10:
				check(row.name.begins_with("OT ") and Books.preview(g) and row.scale > base[9].scale * .91,
					"Local overtime dispatch and pressure")
				check((row.formation.contains(machine)) == (wave%5 == 0),
					"Local machine every fifth dispatch")
				if site in ["mill", "dock"]:check(row.grades.length() == row.formation.length(), "Keep paired route keys")
			key(KEY_SPACE)
			finish()
		check(g.waves.size() == 25 and g.waves.slice(0,10) == base, "Only detached overtime books grow")
		key(KEY_P)
		await redraw()
		button(KEY_O)
		check(g.phase == "won" and not port.hold and g.run_summary().stars == 0, "Stand down between waves")
		await redraw()
		button(KEY_ENTER)
		check(port.g.overtime and port.g.waves.size() == 10, "Restart keeps contract, drops generated book")
		key(KEY_C)
		check(not port.g.challenge and not port.g.overtime, "Return to ordinary duty")

	func back_shift() -> void:
		key(KEY_C)
		key(KEY_C)
		check(port.g.overtime, "Try the Back shift from Overtime")
		await redraw()
		button(KEY_N)
		check(port.back and port.g.waves.size()==4 and not port.g.overtime and not port.g.challenge,
			"Back shift button opens a four-wave book without carrying over Overtime")
		if not port.back:
			key(KEY_C)
			return
		var title := "block" if site=="canal" else "sorter"
		key(KEY_D)
		check(port.g.mode==2 and port.back and port.g.waves.size()==4, "Difficulty keeps the short book")
		key(KEY_D)
		key(KEY_D)
		key(KEY_N,true)
		key(KEY_C)
		check(port.back and port.g.mode==1 and port.contract==0,"Full shift contracts cannot extend the short book")
		button(KEY_H)
		await redraw()
		key(KEY_N)
		check(port.back and port.guide,"Local guide consumes the switch")
		key(KEY_H)
		await redraw()
		button(KEY_5)
		var original: String="gang" if site=="canal" else "bell"
		check(port.chosen==original,"The original local post remains in the short book")
		stake_out(original,port.g.map.sites[1 if site=="canal" else 2])
		button(KEY_6)
		check(port.chosen==title,"Back shift position six")
		var post: Vector2=port.g.map.sites[3 if site=="canal" else 1]
		stake_out(title,post)
		press(Map.screen(post))
		var g: Game=port.g
		key(KEY_N)
		check(g==port.g and g.towers.back().type==title,"Trading locks the short book")
		for wave in 4:
			key(KEY_SPACE)
			key(KEY_N)
			check(port.g==g and g.wave==wave+1 and g.phase=="wave","Stay in the book during dispatch")
			finish()
			await redraw()
		check(g.phase=="won" and g.wave==4 and g.waves.size()==4,"No fifth call on a short ticket")
		restart()
		check(port.back and port.g.waves.size()==4,"Restart preserves the short contract")
		key(KEY_N)
		check(not port.back and port.g.waves.size()==10 and not title in port.g.tower_types(),
			"Keyboard restores the original crews and ten waves")

	func aiming() -> void:
		var g: Game=port.g
		key(KEY_SPACE)
		key(KEY_B)
		var water:=g.water
		var cash:=g.scrap
		var at:Vector2=g.map.road[120]
		var elevation:=0.
		if site=="dock":
			at=Vector2(-10.,2.15)
			elevation=g.rules.RISE
		check(port.spell_refusal(Vector2(51.,0.)) and not port.spell_refusal(at),
			"Dirt is refused and ordinary road accepts the Spillway")
		press(Map.screen(at)-Map.lift(elevation))
		port.tick(0.)
		check(g.spill and Vector2(g.spill.x,g.spill.z).is_equal_approx(at) and g.spill.radius==g.spill_radius() and
			g.water==water and g.scrap==cash-g.spell_cost("spill"),"Aim at the road or raised deck and spend only scrap")
		var scenery=port.rigs.scenery
		if site=="dock":check(not scenery.alarm.visible,"No fuel alarm for a pump cost")
		if site=="canal":check(not scenery.lens.visible,"No water alarm for a pump cost")
		if site=="thaw":check(scenery.warning==0.,"No oil alarm for a pump cost")
		finish()
		key(KEY_SPACE)
		key(KEY_B)
		check(port.chosen=="spill","Choose the next discharge")
		finish()
		check(port.chosen.is_empty() and g.phase=="build" and g.charged,
			"Aim cancels cleanly when the last raider leaves")
		for row in [["charge",KEY_A],["blockade",KEY_Z]]:
			var skill:String=row[0]
			key(KEY_SPACE)
			key(row[1])
			check(port.aimed_spell==skill,"Hotkey aims "+skill)
			key(KEY_ESCAPE)
			check(not port.chosen and not port.hold,"Escape exits aim without pausing")
			await redraw()
			button(row[1])
			check(port.aimed_spell==skill,"Ledger button aims "+skill)
			port.cursor=Map.screen(at)-Map.lift(elevation)
			await redraw()
			cash=g.scrap
			port.click(Vector2(51.,0.))
			check(port.aimed_spell==skill and g.scrap==cash,"Keep aiming after a miss")
			press(Map.screen(at)-Map.lift(elevation))
			check(not port.chosen and g.spell_cooldown(skill)>0. and g.scrap==cash-g.spell_cost(skill) and g.water==water,"Road order and cooldown for "+skill)
			finish()
		restart()

	func cart() -> void:
		var g: Game=port.g
		key(KEY_SPACE)
		var w: Dictionary=g.rules._load(g,g.map.distances[68])
		w.tail=true
		var start:=Vector2(w.x,w.z)
		port.goto(start,3.)
		port.tick(0.)
		port.elapsed+=.6
		port.tick(0.)
		var body: Dictionary=port.rigs.scenery.wreck_view(w)
		var aim:=Map.actor(body)
		check(aim.distance_to(Map.actor(w))>22 and port.wreck_at(aim)==w,
			"Clicking the actual cart follows its sideways roll at maximum zoom")
		check(port.wreck_at(aim+Vector2(21.,20.))==w,"Far corner of the local scrap receipt")
		press(aim)
		check(not g.wrecks and g.ledger.salvage==w.value,"A rolled cart is collected once")
		restart()

	func results() -> void:
		await aiming()
		if site=="canal":cart()
		port.g.wave = 10
		key(KEY_SPACE)
		finish()
		check(port.g.phase == "won" and port.g.run_summary().stars >= 1, "Last stop of ordinary duty")
		await redraw()
		button(KEY_H)
		key(KEY_ESCAPE)
		check(not port.guide and port.g.phase == "won", "Return from orders to result")
		restart()
		var g: Game = port.g
		g.water = 1
		key(KEY_SPACE)
		var raider := g._make_enemy(g.convoy.b, 1)
		raider.distance = g.map.distances.back()
		# A second truck exits in this same tick with a load. It gets no
		# more stock, but its scrap must remain in the final accounting.
		g._kill(g._make_enemy(g.convoy.h, 1))
		var haul: Dictionary=g.wrecks.back()
		var picker:=g._make_enemy(g.convoy.s, 1)
		picker.tow=haul.id
		picker.distance=g.map.distances.back()
		g._departures()
		port.tick(Game.TICK)
		check(port.board.showing_breach() and port.board._fatal.amount==1,"Debit before result")
		check(port.board._fatal.stolen==haul.value and port.board._fatal.unit!=g.last_leak and
			("%d scrap stolen"%haul.value) in port.board.loss_reason(),"A later tow records its loss without replacing the decisive vehicle")
		check(g.water == 0 and g.phase == "lost" and port.last_cue == port.elapsed, "Final leak on the clock")
		check(port.audio._gate.playing and not port.audio._horn_wait and port.audio._dispatch.stream == port.audio._clips.lost,
			"Defeat keeps the debit and clears its siren")
		await redraw()
		key(KEY_SPACE)
		check(g.phase == "lost", "Can’t dispatch over a loss")
		restart()

	func campaign() -> Array:
		var snapshot := [hash(Game.WAVES),hash(Game.CONVOY),hash(Game.TYPES),Map.MAPS.size()]
		for path in ["user://return.json","user://profile.json"]:
			snapshot.append(FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "")
		return snapshot

	func run() -> void:
		port = get_tree()
		var original := campaign()
		var shared: Array = port.root.get_children()
		for script in [Mill,Canal]:
			site = "mill" if script == Mill else "canal"
			print("Booting ",site)
			port.set_script(script)
			port._boot()
			await redraw()
			await opening()
			survey()
			for branch in 2:await shop(branch,"bell" if site=="mill" else "gang",2 if site=="mill" else 1)
			await duty()
			await alternate("f" if site=="mill" else "X")
			await back_shift()
			await results()
			check(campaign() == original, "Campaign books, crews and saves untouched")
			print(site," through results, ",checks," checks")
			await release(shared)
		print("Pilot desk: %d checks, %d failed" % [checks,failed])
		port.quit(1 if failed else 0)

	func release(shared:Array) -> void:
		port.live = false
		port.audio.mute(true)
		port.audio._music.stop()
		port.root.size_changed.disconnect(port._size)
		for node in port.root.get_children():
			if node not in shared:node.queue_free()
		await get_tree().process_frame
