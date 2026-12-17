extends SceneTree
## Verify copy and button bounds against the actual scene and game state.
const Game = preload("res://src/game.gd")
var app
var panel
var checks := 0
var failures := 0


func _initialize():
	call_deferred("_run")


func check(ok:bool, rule:String):
	checks += 1
	if not ok:
		failures += 1
		push_error(rule)


func fits(text:String, face:Font, size:int, width:int):
	var measured := face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	check(measured<=width, "'%s' measures %d px with %d available"%[text,measured,width])


func refresh():
	app._process(0)
	await process_frame


func buttons():
	var occupied := []
	var valid := true
	for key in panel.controls:
		var r:Rect2 = panel.controls[key]
		if not Rect2(0,0,1280,720).encloses(r) or r.size.y<25 or panel.hit(r.get_center())!=key:
			valid = false
		for other in occupied:
			if r.intersects(other):
				valid = false
		occupied.append(r)
	check(valid,"Every visible button is distinct, in bounds and clickable")


func _run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	for i in 4: await process_frame
	panel = app.overlay
	_check_cabs()
	app.set_process(false)
	app.sound.mute(true)
	for stop in Game.Map.MAPS.size():
		var layout:=Game.Map.new(stop)
		for row in layout.waves:
			fits(row.name.to_upper(),panel.heavy,16,133)
			fits(row.name.to_upper(),panel.heavy,29,279)
		for mode in Game.MODES.size():
			for wave in range(1,layout.waves.size()+1):
				var stamp:String=panel.wave_stamp(mode,wave,layout.waves.size())
				fits(stamp,panel.heavy,18,panel.stamp_width(stamp))
				check(panel.stamp_width(stamp)<300 and stamp.ends_with("OF 10"),"Completion stamp cannot clip the count or overlap title")
	app.action("help")
	await refresh()
	buttons()
	for row in panel.field_notes():
		for line in row.slice(1):
			fits(line,panel.book,18,400)
	for text in panel.BEHAVIOR:
		fits(text,panel.book,17,375)
	app.action("resume")
	app.action("play")
	await refresh()
	var g = app.game
	check(g.mode==app.Shifts.mode(0,0),"Direct Quick play uses Deadwater's pace")
	for stop in Game.Map.MAPS.size():
		for contract in 2:
			check(app._practice_mode(stop,2,contract==1)==app.Shifts.mode(stop,contract),"Quick play uses the selected stop's pacing even on an old profile")
	check(panel.controls.has("spill") and not panel.can_spill(),"Spillway is visible while building but cannot be used")
	check(panel.REGISTER.get_size()==Vector2(2560,768),"Register has ten 256px crew cells and two fleet rows")
	check(panel.survey.RADIO.size()==Game.Map.MAPS.size(),"Every stop has a dispatch")
	for line in panel.DISPATCH:fits(line,panel.book,15,280)
	for line in panel.survey.RADIO:fits(line,panel.book,17,940)
	check("striped" in panel.BEHAVIOR[1].to_lower(),"Buggy brake warning matches the moving tailboard")
	var slots:={}
	for layout in Game.Map.MAPS:
		for spec in layout.definition().convoy.values():
			var cell:int=panel.vehicle_slot(spec)+5
			var kind:String=spec.get("machine",spec.type)
			check(cell in range(10,25) and slots.get(cell,kind)==kind,"Fleet glyph belongs to "+kind)
			slots[cell]=kind
			var full:String=panel.call_sign(spec)
			var parts:PackedStringArray=panel.register_lines(full,panel.heavy,49)
			check(parts.size()<=2 and " ".join(parts)==panel.vehicle_name(spec).to_upper(),"Full register name "+kind)
	check(slots.size()==13,"Every vehicle and local final has a distinct glyph")
	var winch:={"type":"winch","level":1}
	var original_fitting:int=g.fitting
	g.fitting=2
	check("One kill mark" in panel.refit_note(winch,0),"High line gives up its second mark with Safety cable")
	winch.level=2
	check("Picker" in panel.refit_note(winch,0) and "1.5 extra seconds" in panel.refit_note(winch,0),"Run back gains the Picker delay")
	check(panel.refit_note(winch,1)==g.tower_paths("winch")[1].cap_description,"Safety cable does not change the other branch")
	g.fitting=original_fitting
	var old_restriction:String=g.restriction
	g.restriction="manual"
	winch.level=1
	var second:String=panel.refit_note(winch,1)
	check("Reel disabled" in second,"Warn before spending on a reel during hand collection")
	fits(second,panel.book,panel.fit_size(second,panel.book,15,193),193)
	winch.level=2
	var right:String=panel.refit_note(winch,1)
	check("Pickers" in right and "by hand" in right,"Right of way retains targeting, never automatic grabs in manual shifts")
	fits(right,panel.book,panel.fit_size(right,panel.book,15,416),416)
	g.restriction=old_restriction
	var w := {"value":Game.WRECK_BASE,"owner":-1,"hooked":false}
	check("Salvage" in panel.wreck_hint(w),"Intact wreck shows collect value")
	var seared:={"gross":Game.WRECK_CAP,"scorched":true,"protected":true,"value":Game.scorched_price(Game.WRECK_CAP)}
	var hint:String=panel.wreck_hint(seared)
	check("Scorched" in hint and str(seared.value) in hint and "One crush" in hint and "Full value" in hint,"Scorched payout, remaining protection and correct cap")
	w.owner=14
	check("Click now" in panel.wreck_hint(w),"Hook attempt is still collectible")
	w.hooked=true
	check("In tow" in panel.wreck_hint(w),"Attached wreck invites recovery")
	for wave in Game.WAVES.size():
		g.wave=wave+1
		await refresh()
		buttons()
		fits(Game.WAVES[wave].name.to_upper(),panel.font,16,163)
		for i in Game.CONVOY.size():
			var vehicle:String=Game.CONVOY.keys()[i]
			var inbound:bool=vehicle in Game.WAVES[wave].formation
			check(panel.controls.has("enemy"+str(i))==inbound,"Only show actual members of the wave lineup")
	g.wave=1
	app.action("launch")
	await refresh()
	check(panel.can_spill() and not panel.controls.has("launch"),"Spillway ready during the wave")
	app.spilling=true
	check("ROAD" in panel.spill_status(),"Road aim is explicit")
	app.spilling=false
	g.water=1
	g.scrap=g.spill_cost()
	check(panel.can_spill() and "SCRAP" in panel.spill_status(),"One water still allows paid calls")
	g.scrap-=1
	check(not panel.can_spill() and "NEED 1 SCRAP"==panel.spill_status(),"Exact scrap shortfall")
	g.scrap+=1
	g.water=2
	check(g.use_spill(Vector2.ZERO),"Paid cast at crossing")
	check(not panel.can_spill() and "READY IN" in panel.spill_status(),"Cooldown is shown")
	for id in Game.Spells.IDS:check(panel.controls.has(id),"Advertise "+id+" even when locked")
	check("stop 3" in panel.spell_hint("charge") and "stop 5" in panel.spell_hint("blockade"),"Show unlock stops")
	g.spell_count=3
	g.spell_levels={"charge":7,"blockade":7,"spill":7}
	for id in Game.Spells.IDS:
		var description:String=panel.spell_hint(id)
		check("−12% cost" in description and ("+12% radius" in description or "+12% durability" in description) and ("+12% duration" in description or "+12% damage" in description),"All three training purchases listed: "+description)
	g.spell_levels.clear()
	g.spell_count=1
	for level in range(1,4):
		var stats:Dictionary=g.tower_stats("comb",level,0)
		fits(panel.performance(stats),panel.book,16,161)
		check(panel.performance(stats).count(" m")==1,"One range for the Road comb")
		var strip:={"level":level,"branch":1,"teeth":1,"gate":12,"deploy":.5,"retracted":false}
		check(panel.strip_state(strip)=="LAYING","An approaching cab does not make an unfinished section ready")
		strip.deploy=1.
		check(panel.strip_state(strip).begins_with("HEAVY NEXT" if level==3 else "INBOUND"),"Ready state follows the issued section")
	for type in Game.TYPES:
		var spec:Dictionary=Game.TYPES[type]
		fits(spec.name.to_upper(),panel.font,18,109)
		for branch in 2:
			var data:Dictionary=Game.BRANCHES[type][branch]
			fits(data.description,panel.book,panel.fit_size(data.description,panel.book,15,209),209)
			fits(data.cap_description,panel.book,panel.fit_size(data.cap_description,panel.book,15,485),485)
			for level in [1,2,3]:
				var values:=Game.stats(type,level,branch)
				fits(panel.performance(values),panel.book,16,179)
				if level==3:
					check(not data.cap_name.is_empty() and not data.cap_description.is_empty(),"Capstone has both name and explanation")
	app.new_run()
	app.selected=1
	for level in [1,2,3]:
		app.game.scrap=500
		await refresh()
		buttons()
		check(panel.controls.has("priority"),"All levels expose target priority")
		check(panel.controls.has("alternate")== (level==1),"Only stock models offer a fork")
		check(panel.controls.has("upgrade")== (level<3),"Capstones are terminal")
		app.action("upgrade")
	app.new_run()
	await _check_live_display()
	app.profile.set_lesson_complete(2,true)
	app.new_run(false,[2,1,0])
	var rail=app.game
	rail.wave=2
	app.action("launch")
	rail._spawn_in=200.
	var load=rail._make_enemy(rail.convoy.h,1)
	load.distance=27.
	rail._position(load)
	rail._kill(load)
	var truck=rail._make_enemy(rail.convoy.d,999)
	truck.distance=26.
	rail._position(truck)
	rail.step(2.6)
	await refresh()
	var id:int=rail.convoy.keys().find("r")
	var live:int=rail.waves[1].formation.count("r")+1
	check(truck.type=="buggy" and panel.lineup_counts().buggy==live,"A rebuilt Buggy joins pending traffic")
	check(("%d left"%live) in panel.vehicle_hint(id) and not " of " in panel.vehicle_hint(id),"No obsolete dispatch ceiling after a rebuild")
	app.new_run()
	await _check_screens()
	_check_compact_type()
	await _check_depot()
	await _check_line_receipts()
	print("HUD: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)


func _check_line_receipts():
	var records=load("res://src/regional/line/book.gd").new(false)
	records.results.deadwater={"Campaign":Vector2i(2,16)}
	panel.bind_line(records,0)
	app.new_run()
	var g:Game=app.game
	g.line_contract=0
	g.phase="won"
	g.water=18
	g.wave=g.waves.size()
	var copy:=[]
	panel.text_probe=func(_face,_at,words,_align,_width,_px,_zone):copy.append(words)
	await _panel("won",["next_stop","keep_going","route","restart"])
	check("KEEP 12 WATER" in copy and "KEEP 18 WATER" in copy and "KEEP GOING   /   INFINITE" in copy,
		"Campaign receipt gives both thresholds and a route into Infinite")
	check(g.keep_going(),"Keep a campaign field for the next wave")
	check(panel.wave_number()==1 and panel.next_repair_wave(g)==5,"An extension starts at wave one with a fresh repair clock")
	await _panel("pause",["resume","route"])
	check("0 HELD" in panel.objective_line() and "STAMP 1 AT WAVE 5" in panel.objective_line(),
		"No carried-over waves count for Infinite")
	g.wave+=9
	records.bank_infinite(0,g.infinite_held())
	check(panel.wave_number()==10 and "1/3 STAMPS" in panel.objective_line() and "BEST 9" in panel.objective_line(),
		"Current, survived and banked are separate counts")
	g.water=0
	g.phase="lost"
	copy.clear()
	await _panel("lost",["route","restart"])
	check("INFINITE   /   9 HELD" in copy and "1 / 3" in copy and not panel.controls.has("keep_going"),
		"An Infinite defeat excludes the failed wave and retains banked stamps")
	g=Game.new(0,1,0,{},true)
	records.Shifts.apply(g,0,1)
	app.game=g
	g.pickups.saved=g.map.equipment.quota
	g.wave=g.waves.size()
	g.phase="won"
	copy.clear()
	await _panel("won",["keep_going","route"])
	check("CHALLENGE   /   WAVE 07 OF 07" in copy and "FOURTH STAR    /    FIRST CLEAR EARNS 2 TRAINING STAMPS" in copy,
		"The short contract has a separate, one-time reward")
	for words:String in copy:
		for mode:String in Game.MODES:
			check(mode.to_upper() not in words,"No old difficulty printed on the Line receipt")
	panel.text_probe=Callable()


func _check_live_display():
	panel.set_process(false)
	var g=app.game
	g.wave=Game.WAVES.size()
	app.action("launch")
	await refresh()
	var original:Dictionary=panel.lineup_counts()
	var first:String=Game.CONVOY[Game.WAVES[-1].formation.left(1)].type
	for count in original.values(): fits(str(count),panel.heavy,19,24)
	g.step(Game.TICK)
	check(panel.lineup_counts()==original,"Spawning moves an entry into play without changing counts")
	g._kill(g.enemies.front())
	var counts:Dictionary=panel.lineup_counts()
	var sum:=0
	for count in counts.values(): sum+=count
	check(counts[first]==original[first]-1 and sum==g.remaining,"A kill reduces exactly its own live count")
	g._cursor=Game.WAVES[-1].formation.length()
	panel.queue_redraw()
	await process_frame
	check(panel.controls.has("enemy6") and panel.lineup_counts().boss==0,"Empty categories retain their slots")
	panel.snap_counters()
	var start:Vector2i=panel._display
	g.scrap+=40
	g.water-=4
	panel._process(.05)
	check(panel._display.x<start.x and panel._display.x>g.water and panel._display.y>start.y and panel._display.y<g.scrap,"Water and scrap counters roll in both directions")
	check(panel._lost==0,"Deliberate water use leaves no loss impression")
	g.scrap-=60
	panel._process(.001)
	check(panel._display.y==g.scrap,"A purchase cuts through unfinished income immediately")
	panel.pressure_loss(3)
	panel.pressure_loss(1)
	panel._process(panel.TICK_TIME)
	check(panel._lost==4,"Bunched leaks share the same gauge")
	panel._process(panel.LOSS_TIME)
	check(panel._lost==0,"Damage marks retire in real time")
	check(panel._display==Vector2i(g.water,g.scrap),"Back-to-back transactions settle at the actual total")
	app.new_run()
	panel._process(.01)
	check(panel._display==Vector2i(app.game.water,Game.START_SCRAP),"Fresh run resets the counters")
	for action in ["speed","sound","help","pause"]:
		check(panel.controls.has(action),"Icon control has input bounds")
	for priority in Game.PRIORITIES:
		fits("[T]   TARGET    "+priority.to_upper(),panel.font,16,175)
	for type in Game.TYPES:
		fits(Game.TYPES[type].name.to_upper(),panel.heavy,18,111)
		for path in Game.BRANCHES[type]:
			fits("[U]  "+path.name.to_upper(),panel.heavy,17,155)
			fits("MAX    /    "+path.cap_name.to_upper()+"    /    "+path.name.to_upper(),panel.heavy,17,450)
			fits(path.cap_description,panel.book,15,493)


func _panel(modal:String,actions:Array):
	app.modal=modal
	await refresh()
	buttons()
	for key in actions:
		check(panel.controls.has(key),"%s exposes %s"%[modal,key])


func _check_screens():
	var g=app.game
	g.wave=Game.WAVES.size()
	for scale in [90,100,115]:
		app.prefs.scale=scale
		for type in Game.TYPES:
			for branch in 2:
				for level in [1,2,3]:
					var stats:=Game.stats(type,level,branch)
					var copy:String=panel.performance(stats)
					fits(copy,panel.book,16,161 if scale==115 else 179)
					check(copy.ends_with(" m") and is_equal_approx(copy.trim_suffix(" m").get_slice(" ",copy.count(" ")-1).to_float(),stats.range),
						"%s level %d upgrade must show exact reach at %d%%"%[type,level,scale])
		for count in [5,6]:
			var layout:Vector3i=panel.card_layout(count)
			var room:=layout.x-mini(layout.y,55)-(10 if layout.x<=158 else 42)
			for spec in Game.TYPES.values():
				var px:int=panel.card_type_size(spec.name,layout)
				check(px>=14,"Every crew name clears the keycap without shrinking below 14")
				fits(spec.name.to_upper(),panel.heavy,px,room)
		var zoom:float=scale/100.
		await _panel("menu",["regional","play","settings","help","sound","training","quit"])
		check(panel.controls.has("continue")==app.has_save,"Continue appears only with a checkpoint")
		await _panel("confirm",["replace","resume"])
		await _panel("pause",["resume","settings","help","restart","menu"])
		await _panel("settings",["music","effects","music_up","music_down","effects_up","effects_down","sound","fullscreen","scale_up","scale_down","tilt0","tilt1","tilt2","colorblind","resume"])
		var settings_zoom:float=panel.menu_zoom()
		check(not panel.controls.has("dry_road"),"No test fleet entry in player settings")
		# The expanded settings page uses 32 px controls on a 34 px pitch.
		# Pin every toggle, every choice and the new accessibility rows.
		var fixed:=["sound","fullscreen","shadows","auto_graphics","fade_hud","colorblind","shake"]
		for row in ["graphics","tilt","tag_mode","text_size","story_captions"]:
			for i in 3:fixed.append(row+str(i))
		for key in fixed:
			var r:Rect2=panel.controls[key]
			check(r.size.is_equal_approx(Vector2(132,32)*settings_zoom),"Fixed-size setting "+key)
		for key in ["music_down","music_up","effects_down","effects_up","scale_down","scale_up"]:
			check(panel.controls[key].size.is_equal_approx(Vector2(32,32)*settings_zoom),"Square nudge button "+key)
		check(panel.controls.keyboard.size.is_equal_approx(Vector2(160,32)*settings_zoom),"Keyboard button in section column")
		for key in ["music","effects"]:
			var r:Rect2=panel.controls[key]
			check(r.size.is_equal_approx(Vector2(340,32)*settings_zoom),"Meter follows the fitted settings grid")
			check(panel.volume_at(key,r.position)==0 and panel.volume_at(key,r.end)==100,"Meter spans silence to maximum")
			check(panel.volume_at(key,r.get_center())==50,"Center of scaled track is half volume")
			var segments:=true
			for i in 20:
				var at:=r.position+Vector2(17+16*i,16)*settings_zoom
				if panel.volume_at(key,at)!=(i+1)*5: segments=false
			check(segments,"Clicking each painted segment lights that segment")
		await _panel("help",["resume"])
		await _panel("ledger",["resume"])
		await _panel("",["launch","spill","ledger","speed","sound","help","pause","enemy6"])
		check(panel.hit(panel.SCRAP_POSITION)=="ledger","Flying scrap lands on the scaled counter")
		check(app.on_board(Vector2(640,48*zoom+1)) and not app.on_board(Vector2(640,48*zoom-1)),"Top row cannot select towers")
		check(app.on_board(Vector2(640,719-70*zoom)) and not app.on_board(Vector2(640,721-70*zoom)),"Dock cannot select towers")
		for key in Game.TYPES:
			check(panel.controls.has(key)==(key in g.tower_types()),"Scaled dock retains only the selected crews")
		app.selected=1
		await _panel("",["upgrade","alternate","priority","sell","close"])
		app.selected=-1
		for result in ["won","lost"]:
			g.phase=result
			g.water=12 if result=="won" else 0
			await _panel(result,["menu","restart"])
			check(not panel.controls.has("continue"),"A finished game cannot resume")
			check(panel._summary==g.run_summary(),"Debrief uses the current run's record")
			panel._process(1.)
			check(panel._summary_time==1.,"Gauge and star animation settles")
		g.phase="build"
		g.water=20
		app.modal=""
	app.prefs.scale=100
	await refresh()
	g.wrecks.append({"value":Game.WRECK_BASE})
	g.wrecks.append({"value":Game.WRECK_CAP})
	check(panel.unclaimed_value()==Game.WRECK_BASE+Game.WRECK_CAP,"The launch warning counts the entire scrap loss")
	g.wrecks.clear()


func _check_compact_type():
	for tier in 3:
		app.rigs.set_quality(tier)
		var samples:=4 if app.rigs.msaa_3d==Viewport.MSAA_4X else 2
		check(samples==[2,4,4][tier],"World sampling is unchanged by the plain-language labels")
		check(not "MSAA" in panel.DETAIL[tier] and panel.PRESETS[tier].capitalize() in panel.DETAIL[tier],"Graphics note names the current preset")
		fits(panel.DETAIL[tier],panel.book,16,276)
	app.rigs.set_quality(app.quality.tier)
	for wave in Game.WAVES:
		fits(wave.name.to_upper(),panel.heavy,16,119)
		fits(wave.name.to_upper(),panel.heavy,29,279)
	for type in Game.TYPES:
		var name:String=Game.TYPES[type].name.to_upper()
		fits(name,panel.heavy,17,103)
		fits(name+"   /   L3",panel.heavy,18,158)
		for branch in [0,1]:
			var b:Dictionary=Game.BRANCHES[type][branch]
			fits("[U]  "+b.name.to_upper(),panel.heavy,17,141)
			fits(b.description,panel.book,panel.fit_size(b.description,panel.book,15,193),193)
			fits(b.cap_description,panel.book,panel.fit_size(b.cap_description,panel.book,15,416),416)
			for title in [b.name,b.cap_name]:
				fits(name+"    /    "+title.to_upper(),panel.heavy,17,258)
			for level in [1,2,3]:
				fits(panel.performance(Game.stats(type,level,branch)),panel.book,16,161)
	fits("0 stars    /    Last through the gate    /    Toll collector",panel.font,20,470)
	fits("LOSE 999 SCRAP",panel.font,15,125)

func _check_depot():
	const FX=preload("res://src/fx.gd")
	for stop in Game.Map.MAPS.size():
		app.new_run(false,[stop,1,0])
		var live:Game=app.game
		var brief:String=panel.entry_goal(live)
		fits(brief,panel.font,16,393)
		check("depot" in brief and "water" in brief and str(live.waves.size()) in brief,"Opening states the mission and local wave count")
		for scale in [90,115]:
			app.prefs.scale=scale
			app._play_view()
			await refresh()
			var gate:=FX.gate_position(live.map)
			var size:=Vector2(422,104)
			var prompt:=Rect2(app.tutor.briefing_anchor(Vector2(791,383),size),size)
			check(not prompt.grow(24).has_point(gate),"First briefing clears both waterline strokes at the gate")
			check(Game.Map.ground(gate).distance_to(live.map.road.back())<.001,"The marker sits on the final crossing")
			if not Rect2(0,83*panel.ui_zoom(),1280,720-158*panel.ui_zoom()).has_point(gate):
				var signs:Array=app.navigation.calls.filter(func(cue):return cue.title=="DEPOT")
				check(signs.size()==1 and signs[0].target==live.map.DEPOT,"Opening edge stencil points to the actual threshold")
				if signs:
					var point:Vector2=signs[0].rect.get_center()
					check(app.navigation.blocks(point) and not app.on_board(point),"Following the depot sign cannot spend scrap")
					app.navigation.activate(point)
					for step in 12:app._process(.1)
					check(Rect2(0,98,1280,520).has_point(FX.gate_position(live.map)),"Gate in usable area after centering at %d%%"%scale)
		app._overview()
		await refresh()
		check(not app.navigation.calls and Rect2(0,98,1280,520).has_point(FX.gate_position(live.map)),"Whole-map view needs no extra edge marker")
	app.new_run()
	await refresh()
	var g:Game=app.game
	var load:=g._make_enemy(g.convoy.h,1)
	g._kill(load)
	var wreck:Dictionary=g.wrecks.back()
	wreck.value=Game.WRECK_BASE+Game.WRECK_STEP
	var picker:=g._make_enemy(g.convoy.s,10)
	wreck.owner=picker.id
	wreck.hooked=true
	picker.tow=wreck.id
	var other:=g._make_enemy(g.convoy.r,10)
	for unit in [picker,other]:unit.distance=g.map.distances.back()
	g.water=1
	var cash:=g.scrap
	g._departures()
	var arrivals:=g.events.filter(func(evt):return evt.kind=="leak")
	check(arrivals.size()==2 and arrivals[0].lost==1 and arrivals[1].lost==0,"A simultaneous arrival cannot take more than the last water")
	check(arrivals[0].forfeit==wreck.value and g.scrap==cash,"A stolen wreck costs its actual unrealised salvage, never banked scrap")
	await refresh()
	check("Picker" in panel.breach_receipt() and str(wreck.value)+" scrap stolen" in panel.breach_receipt(),"The water gauge explains a stolen tow even out of frame")
	app.modal="lost"
	await refresh()
	check("Picker" in panel.loss_reason() and "last 1 water" in panel.loss_reason(),"A later vehicle cannot replace the decisive arrival")
	fits(panel.loss_reason(),panel.font,20,458)
	check(panel.gauge_level(0,0.,1)==1. and panel.gauge_level(0,.5,1)==.5 and panel.gauge_level(0,1.,1)==0.,"Loss gauge drains from the remaining supply")
	app.new_run(false,[0,1,0,true])
	await refresh()
	check(panel._fatal.is_empty() and "banked" in panel.loss_reason(),"Missed challenge quota cannot inherit the previous breach")


func _check_cabs():
	var orders:=[Game.new(),Game.new(1),Game.new(2),Game.new(3),preload("res://src/trial_game.gd").new()]
	for live:Game in orders:
		live.phase="wave"
		for spec:Dictionary in live.convoy.values():
			var cab:=live._make_enemy(spec,500)
			cab.hp=288
			panel.track_cab(live,cab.id,.06)
			check(panel.cab_hint=="","A passing vehicle leaves the road quiet")
			panel.track_cab(live,cab.id,.06)
			var line:String=panel.cab_hint
			check(panel.vehicle_name(cab) in line and "288 of 500 HP" in line and "−%d water"%cab.damage in line,"Show the live vehicle and debit")
			fits(line,panel.font,18,1024)
			cab.armor=1
			cab.damage=2
			cab.hp=22
			panel.track_cab(live,cab.id,.02)
			check("22 of 500 HP" in panel.cab_hint and "1 plate" in panel.cab_hint and "−2 water" in panel.cab_hint,"Hits, plates and dropped cargo update the receipt")
			live.enemies.erase(cab)
			panel.track_cab(live,cab.id,.02)
			check(panel.cab_hint=="","Recycled hover cannot quote departed cargo")
		live.water=1
		var picker:=live._make_enemy(live.convoy.s,101)
		picker.tow=411
		live.wrecks.append({"id":411,"value":28})
		for reserve in ["fuel","oil","water"]:
			live.reserve_id=reserve
			var line:String=panel.cab_receipt(live,picker)
			check("−1 "+panel.Reserve.unit(reserve) in line and "Empties depot" in line and "28 scrap" in line,"Clamp lost cargo and keep towed scrap separate")
			fits(line,panel.font,18,850)
		panel.track_cab(live,-1,.1)
		check(panel.cab_hint=="","Leaving the cab clears its message")
