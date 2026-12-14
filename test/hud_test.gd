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
	change_scene_to_file("res://main.tscn")
	for i in 4: await process_frame
	app = current_scene
	panel = app.overlay
	app.set_process(false)
	app.sound.mute(true)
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
	check(panel.controls.has("spill") and not panel.can_spill(),"Spillway is visible while building but cannot be used")
	var w := {"value":Game.WRECK_BASE,"owner":-1,"hooked":false}
	check("Salvage" in panel.wreck_hint(w),"Intact wreck shows collect value")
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
	check(panel.can_spill() and not panel.controls.has("launch"),"Live wave grants one spill")
	app.spilling=true
	check("ROAD" in panel.spill_status(),"Intent to spend water is explicit")
	app.spilling=false
	g.water=1
	check(not panel.can_spill() and "LAST" in panel.spill_status(),"Last water cannot be spent")
	g.water=2
	g.charged=false
	check(not panel.can_spill() and panel.spill_status()=="SPENT","Spent spill is marked")
	for type in Game.TYPES:
		var spec:Dictionary=Game.TYPES[type]
		fits(spec.name.to_upper(),panel.font,18,109)
		for branch in 2:
			var data:Dictionary=Game.BRANCHES[type][branch]
			fits(data.description,panel.book,15,209)
			fits(data.cap_description,panel.book,15,485)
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
	print("HUD: %d checks, %d failed"%[checks,failures])
	quit(1 if failures else 0)
