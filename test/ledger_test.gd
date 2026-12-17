extends SceneTree
## Reproduce two clicks on Resume in one frame, including a paid ground
## order behind the menu. Use the live input dispatcher and an in-memory save.
const Game=preload("res://src/game.gd")
const Profile=preload("res://src/profile.gd")
const Map=Game.Map
const Signals=preload("res://src/boss_signals.gd")
const Tide=preload("res://src/tide_signs.gd")
var app
var ui
var checks:=0
var failures:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(message)

func tap(p:Vector2):
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=p
	for down in [true,false]:
		event.pressed=down
		root.push_input(event,true)

func key(code:Key):
	var event:=InputEventKey.new()
	event.keycode=code
	for down in [true,false]:
		event.pressed=down
		root.push_input(event,true)

func paint():
	app._process(0.)
	await process_frame

func button(id:String):
	check(ui.controls.has(id),"Missing control "+id)
	if ui.controls.has(id):tap(ui.controls[id].get_center())

func prepare_shift():
	var ids:=[]
	var records:=[]
	for scene in Map.MAPS:
		ids.append(scene.definition().id)
		records.append([null,null,{"wins":1,"stars":3,"best_water":15}])
	app.profile._load_progress({"version":Profile.NEW_ROADS-1,"records":records},ids)
	for i in ids.size():app.profile.set_lesson_complete(i)
	app.prefs.scale=115
	app.action("route")
	await paint()
	button("stop3")
	await paint()
	var note:String=ui.survey._hardest(app.profile.best_for(3),app.profile.prior_best(3))
	check("PRE-1.3" in note and "DROUGHT" in note and ui.font.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x<=340,"Show both mode and prior records in the narrow register")
	button("shop")
	await paint()
	button("fit2")
	button("route")
	await paint()
	button("staff")
	await paint()
	var ordered:=["rack","standpipe","flak","watch","comb","sight"]
	for slot in ordered.size():
		button("slot%d"%slot)
		button("issue%d"%Game.TYPES.keys().find(ordered[slot]))
	await paint()
	check(app.profile.shift(3)==ordered and app.fitting==2,"Rapid replacement and swapping preserve the signed order and fitting")
	button("resume")
	await paint()
	button("depart")
	await paint()
	check(app.game.fitting==2 and app.game.tower_types()==ordered,"Dispatch uses the approved six cards")
	for id in ordered:check(ui.hit(ui.controls[id].get_center())==id,"Dock key "+id)

func double_resume():
	var game:Game=app.game
	key(KEY_2)
	key(KEY_P)
	await paint()
	var r:Rect2=ui.controls.resume
	var ground:=Vector2.ZERO
	for i in 60:
		var p:=r.position+r.size*Vector2((i%15+.5)/15.,(floori(i/15.)+.5)/4.)
		if game.legal_site(Map.ground(p),"standpipe"):
			ground=p
			break
	check(ground!=Vector2.ZERO,"Resume covers a legal monitor site")
	tap(ground)
	tap(ground)
	check(app.modal=="" and app.chosen=="standpipe" and game.scrap==Game.START_SCRAP and game.towers.size()==1,"An unseen road cannot receive the second click on Resume")
	await paint()
	tap(ground)
	check(game.towers.size()==2,"A deliberate click on the visible road still builds")
	tap(ground)
	await paint()
	var pipe:Dictionary=game.tower_at(app.selected)
	if not pipe:
		check(false,"New monitor can be selected")
		return
	for i in Game.PRIORITIES.size():
		if pipe.priority=="strongest":break
		key(KEY_T)
	check(pipe.priority=="strongest","Priority controls remain active beside Surge")
	for scale in Profile.SCALES:
		app.prefs.scale=scale
		await paint()
		var width:float=ui.controls.priority.size.x/ui.ui_zoom()
		var type_size:int=ui.fit_size("T   STRONGEST",ui.heavy,16,int(width)-8)
		var printed:float=ui.heavy.get_string_size("T   STRONGEST",HORIZONTAL_ALIGNMENT_LEFT,-1,type_size).x
		var valve:float=ui.heavy.get_string_size("S  LAST WATER",HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		check(type_size>=14,"Priority remains readable")
		check(printed+4<=width and valve+4<=ui.controls.surge.size.x/ui.ui_zoom(),"Monitor legends fully legible at %d%%"%scale)

func equipment():
	key(KEY_F)
	key(KEY_SPACE)
	key(KEY_C)
	key(KEY_P)
	await paint()
	check(app.speed==2 and app.lifting and app.modal=="pause","Pause holds an open pump order at double speed")
	button("settings")
	await paint()
	var game:Game=app.game
	var before:int=game.rules.ticks
	key(KEY_F)
	key(KEY_C)
	app._process(.15)
	key(KEY_ESCAPE)
	key(KEY_L)
	key(KEY_4)
	await paint()
	check(app.guide!=null and app.guide.page==3 and "e:PUMP" in app.guide.entries,"Guide can inspect the equipment during this pause")
	key(KEY_ESCAPE)
	await paint()
	check(app.speed==2 and app.modal=="pause" and app.lifting and game.rules.ticks==before,"Settings and guide cannot advance or redirect tide controls")
	key(KEY_P)
	app._overview()
	await paint()
	tap(Tide.plate(game.map,1,true).get_center()+app.layer.position)
	check(game.rules.pumped==1 and game.rules.left==16*60 and not app.lifting,"A bank remains selectable after closing the guide")
	app.new_run(false,[2,1,0,true])
	await paint()
	game=app.game
	check(not game.legal_site(game.map.sites[1],"sight") and "02" in game.map.reason(game.map.sites[1]),"Salt challenge correctly marks the closed pad")
	game.start_wave()
	game._kill(game._make_enemy(game.convoy.h,1))
	var wreck:Dictionary=game.wrecks.front()
	wreck.scorched=true
	wreck.value=Game.scorched_price(wreck.value)
	var amount:=Game.scorched_price(Game.WRECK_CAP)
	var funds:int=game.scrap
	check(str(amount) in ui.equipment_hint() and "scorch" in game.map.equipment.tool.guide.to_lower(),"Crane controls flag the lower scorched payout")
	check(game.rules.bank(game,wreck.id) and game.scrap==funds+amount,"The printed crane payout is exact")
	for signal_id in Signals.WARNINGS:
		check(Signals.WARNINGS[signal_id] in ui.alarm.WARNINGS[signal_id],"Road and header share the same "+signal_id+" instruction")

# Record the actual drawing commands independent of resolution and theme.
class Proof:
	var bounds:=Rect2(Vector2.ZERO,Vector2.ZERO)
	var strokes:=0
	var faces:=0
	var brightest:=0.
	func draw_polyline(vertices,paint,width,aa):
		if width>0 and aa:strokes+=1
		_ink(vertices,paint)
	func draw_colored_polygon(vertices,paint):
		faces+=1
		_ink(vertices,paint)
	func _ink(vertices,paint):
		for p in vertices:bounds=bounds.expand(p)
		brightest=maxf(brightest,paint.v)

func stationery_test():
	for r in [13.,15.,16.,17.]:
		var proof:=Proof.new()
		preload("res://src/hud.gd").stationery(proof,Vector2.ZERO,r)
		check(proof.bounds==Rect2(-r,-r,r*2,r*2),"The stationery stamp fits the heading rail")
		check(proof.brightest<.75,"The Union stencil stays below the title ink")
		check(proof.strokes==3 and proof.faces==2,"A broken frame and two waterline shapes share one stencil")

func run():
	stationery_test()
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	await prepare_shift()
	await double_resume()
	await equipment()
	app.queue_free()
	await process_frame
	print("Ledger: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
