extends SceneTree
## A displayed model, description or selectable hitbox must come from an
## actual encounter. Synthetic discoveries here never touch the user file.
const Catalog=preload("res://src/catalog.gd")
const Signals=preload("res://src/boss_signals.gd")
const Profile=preload("res://src/profile.gd")
const Game=preload("res://src/game.gd")
var app
var book:Catalog
var checks:=0
var failures:=0
var finished_count:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(why)

func open():
	book=Catalog.new()
	app.add_child(book)
	book.finished.connect(func():finished_count+=1)
	await process_frame

func click(id:String):
	check(book.controls.has(id),"Visible control "+id)
	if not book.controls.has(id):return
	var e:=InputEventMouseButton.new()
	e.position=book.controls[id].get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func press(code:Key,backward:=false):
	var e:=InputEventKey.new()
	e.keycode=code
	e.shift_pressed=backward
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func bounds():
	var cells:=[]
	var valid:=true
	var widths:={}
	var zoom:float=app.overlay.menu_zoom()
	check(book.controls.back==book._view*Catalog.FOOTER or book.controls.back.position.is_equal_approx(book._view*Catalog.FOOTER.position),"Footer position follows menu zoom")
	if app.prefs.scale==100:check(book.controls.back==Rect2(544,656,192,40),"Shared back footer")
	for id in book.controls:
		var area:Rect2=book.controls[id]
		check(is_equal_approx(area.size.y,40*zoom) or absf(area.size.y-40*zoom)<.001,"Equal button height "+id)
		if id!="back":check(area.end.y<book.controls.back.position.y,"Back alone in footer")
		var row:=roundi(area.position.y)
		if row in widths:check(absf(widths[row]-area.size.x)<.001,"Equal widths within each row "+id)
		widths[row]=area.size.x
		if book.hit(area.get_center())!=id or not Rect2(0,0,1280,720).encloses(area):valid=false
		for prev in cells:
			if area.intersects(prev):valid=false
		cells.append(area)
	check(valid,"Controls and pointer coordinates at %d%%"%app.prefs.scale)

func fit(text:String,size:int,width:int):
	check(Catalog.TITLE.get_string_size(text.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width,"No clipped label "+text)

func verify_card(key:String):
	var item:Dictionary=book.entries[key]
	if key=="e:Spillway":
		check("Press B" in item.text and "anywhere on the road" in item.text,"One release anywhere on the road")
		check("scrap" in item.stats[2][1] and "cooldown" in item.stats[1][1],"Price and cooldown on the issue card")
	if key=="v:crawler":check(Game.AUGER_DIG in item.text and Game.AUGER_COUNTER in item.tip,"Auger drill trigger and only counter")
	if key=="e:CRANE":check("trailers" in item.tip,"Freight holds for tows across the rails")
	if key=="e:PUMP":check("bank 2" in item.tip and "upper deck" in item.tip,"Explain the underpass")
	if key=="v:bike": check("4.71" in item.text and item.stats[1][0]=="BASE SPEED","Runner distinguishes the faster salt gearing")
	var cue:String={"v:boss":"ram","v:jack":"jack","v:rake":"rake","v:tug":"tug"}.get(key,"")
	if cue:
		check("Drought" in item.tip and "36" in item.tip and Signals.WARNINGS.spill in item.tip,"Opening warning included on every boss")
		check(Signals.WARNINGS[cue] in item.text,"Use the signal seen on the road")
	if key=="v:boss":check("four guard plates" in item.text and "once" in item.text,"Single-use guard doors")
	if key=="v:jack":check("1.65–3.1" in item.text and "eight plates" in item.text,"Rail jack working reach and finite rack")
	if key=="v:flatbed":check("damage" in item.text,"Recovery never repairs the departing cab")
	check(item.title!="" and item.text!="" and item.tip!="","Both field notes filled for "+key)
	for stat in item.stats:fit(stat[1],19,154)
	if item.has("branch"):fit(item.title,13,98)
	elif item.has("part"):fit(item.title,18,190)
	elif key.begins_with("t:"):fit(item.title,17,125)
	else:fit(item.title,15,139)
	for line in [item.text,item.tip]:
		var height:=Catalog.BODY.get_multiline_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,538,18).y
		check(height<=60,"Detail fits the inspection plate for "+key)

func inspect_cell():
	# No atlas-sized source image is stretched to fill the large detail pane.
	var atlas:SubViewport=app.rigs.portraits
	var item:Dictionary=book.entries.get(book.selected,{})
	var slots:=0
	if item and (not item.has("part") or item.part=="FAN"):
		slots=2 if item.has("branch") else 1
	for i in 2:
		var detail:=book._details[i]
		check(detail.visible==(i<slots),"Only known model close-ups are visible")
		if i>=slots:continue
		var expected:=roundi((172 if slots==1 else 124)*app.overlay.menu_zoom()*app.rigs.size.x/1280.)
		check(detail.cell.size==Vector2i.ONE*expected and detail.cell.find_world_3d()==atlas.find_world_3d(),"Native size and shared dry dock")
		var src:=Rect2(item.get("slot",13)*100,0,100,100)
		if slots==2:src=Rect2((item.slot*2+item.branch)*120,100+i*116,120,116)
		var center:=atlas.get_camera_3d().project_position(src.get_center(),25.)
		var actual:=detail.camera.unproject_position(center)
		check(actual.distance_to(Vector2(detail.cell.size)*.5)<.01,"Inspection camera centers the corresponding model")

func contrast():
	# Linear relative luminance for the dock and guide, including hover paint.
	const H=Catalog.HUD
	for pair in [[H.PAPER,H.IRON],[H.SUB,H.IRON],[H.PAPER,H.RUST],[H.GOLD,H.IRON],[H.ORANGE,H.BASE],[H.AQUA,H.IRON],[H.STAMP,H.GOLD],[H.INK,H.IVORY]]:
		for light in [0.,.09]:
			var fg:float=pair[0].srgb_to_linear().get_luminance()+.05
			var bg:float=pair[1].lightened(light).srgb_to_linear().get_luminance()+.05
			check(maxf(fg,bg)/minf(fg,bg)>=4.5,"Chalk and enamel legibility")
	for i in H.PAINT.size():
		var fg:float=(H.CHALK if i==0 else H.STAMP).srgb_to_linear().get_luminance()+.05
		var bg:float=H.PAINT[i].srgb_to_linear().get_luminance()+.05
		check(maxf(fg,bg)/minf(fg,bg)>=4.5,"Number stencil legibility")

func run():
	contrast()
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile=Profile.new("")
	await open()
	check(book.entries.is_empty(),"First visit reveals no vehicles, equipment or branches")
	var roster:={}
	for group in [1,2,3]:
		await click("tab"+str(group))
		inspect_cell()
		check(book.selected=="" and book.controls.size()==5,"Unseen page shows no names or selectable entries")
		await press(KEY_DOWN)
		check(book.selected=="","Keyboard cannot browse undiscovered entries")
		for key in book.pages[group]:roster[key]=true
	check(book.pages[1].size()==13 and book.pages[2].size()==30 and book.pages[3].size()==6,"Full four-stop roster")
	check(roster.size()==49,"Discovery keys remain unique")
	for key in ["v:rake","v:boss","v:jack","v:tug","v:tender","e:Spillway","e:FAN","e:CRANE","e:PUMP","e:CREW","e:REPAIR"]:
		check(roster.has(key),"Registered "+key)
	for stop in Game.Map.MAPS.size():
		var g:=Game.new(stop)
		for v in g.convoy.values():check(roster.has("v:"+v.get("machine",v.type)),"All local chassis registered")
		for tower in g.tower_types():
			check(roster.has("t:"+tower) and roster.has("b:"+tower+":0") and roster.has("b:"+tower+":1"),"Both branches registered on "+tower)
	book.queue_free()
	for key in ["v:boss","v:tug","t:standpipe","b:standpipe:1","e:CRANE"]:app.profile.discover(key)
	await open()
	await press(KEY_3)
	check(book.selected=="t:standpipe" and not book.controls.has("b:standpipe:0"),"A known tower reveals no unfitted branch")
	await press(KEY_DOWN)
	check(book.selected=="b:standpipe:1" and "Washdown" in book.entries[book.selected].sub,"Known branch includes its capstone")
	await press(KEY_DOWN)
	check(book.selected=="t:standpipe","Keyboard skips all hidden refits")
	await press(KEY_LEFT)
	check(book.selected=="v:boss","First known vehicle selected")
	await press(KEY_UP)
	check(book.selected=="v:tug" and not book.controls.has("v:rake"),"Boss encounters stay distinct")
	await press(KEY_ESCAPE)
	check(finished_count==1,"Escape closes the book")
	book.queue_free()
	for key in roster:app.profile.discover(key)
	await open()
	var registry:=Game.new()
	for i in Game.TYPES.size():
		var type:String=Game.TYPES.keys()[i]
		var crew:Dictionary=book.entries["t:"+type]
		var spec:=registry.tower_spec(type)
		check(crew.title==spec.name and crew.text==spec.description and crew.stats[0][1]=="%d scrap"%spec.cost,"Issue card uses stock data for "+type)
		check(crew.slot==Catalog.HUD.tower_slot(i) and crew.slot not in range(5,20),"Crew identity independent of dispatch order")
		for index in 2:
			var refit:Dictionary=book.entries["b:%s:%d"%[type,index]]
			var path:Dictionary=registry.tower_paths(type)[index]
			check(refit.slot==i and refit.branch==index and refit.tag.ends_with("QE"[index]),"Branch portrait for "+path.name)
			check(refit.title==path.name and refit.text.begins_with(path.description) and path.cap_name in refit.sub and refit.tip.begins_with(path.cap_description),"Refit and capstone notes for "+type)
	check("Press S" in book.entries["t:standpipe"].tip and "Press R" in book.entries["t:winch"].tip,"Crew actions show their bindings")
	check(book.entries["b:comb:1"].stats[-1][1]=="4 / 1 heavy" and book.entries["b:comb:0"].stats[-1][1]=="4 / 5","Only Axle stop spends its whole strip on one heavy")
	check("blast radius halves" in book.entries["t:mortar"].tip and "reloading takes longer" in book.entries["t:mortar"].tip,"Cover affects both blast and reload")
	check("reel on" in book.entries["b:winch:1"].tip,"Reel required for Right of way")
	check("shared" in book.entries["b:rack:1"].tip and "second hit" in book.entries["b:rack:1"].text,"Call box has one shared interruption")
	check("Pass" in book.entries["t:flak"].tag and "Cut" in book.entries["t:pitch"].tag,"Air cover and the kiln crews are issued at separate stops")
	var safety:Dictionary=book.entries["b:winch:0"]
	check("Safety cable" in safety.text and "1.5 s" in safety.tip and "Quick winch" in book.entries["t:winch"].tip,"Account for the workshop on both winch controls")
	await press(KEY_TAB)
	check(book.menu_cursor.current=="tab0","First keyboard focus is the first section")
	await press(KEY_TAB,true)
	check(book.menu_cursor.current=="back","Reverse tab wraps to footer")
	await press(KEY_TAB)
	await press(KEY_TAB)
	await press(KEY_ENTER)
	check(book.page==1,"Enter selects the focused section")
	await press(KEY_PAGEDOWN)
	check(book.page==2 and book.menu_cursor.current=="","Page Down changes section")
	await press(KEY_PAGEUP)
	check(book.page==1,"Page Up returns to previous section")
	for scale in [80,90,100,115,150]:
		app.prefs.scale=scale
		book.queue_redraw()
		await process_frame
		for group in 4:
			await click("tab"+str(group))
			inspect_cell()
			bounds()
			check(book.controls.size()==5+book.pages[group].size(),"Every discovered card is selectable")
			if scale==100:
				for key in book.pages[group]:
					await click(key)
					check(book.selected==key,"Clicked card displays correct record")
					verify_card(key)
					inspect_cell()
	await click("back")
	check(finished_count==2,"Back closes the book")
	book.queue_free()
	await open()
	await press(KEY_L)
	check(finished_count==3,"L releases field guide focus")
	print("Field guide: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
