extends SceneTree
## A displayed model, description or selectable hitbox must come from an
## actual encounter. Synthetic discoveries here never touch the user file.
const Catalog=preload("res://src/catalog.gd")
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

func press(code:Key):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func bounds():
	var cells:=[]
	var valid:=true
	for id in book.controls:
		var area:Rect2=book.controls[id]
		if book.hit(area.get_center())!=id or not Rect2(0,0,1280,720).encloses(area):valid=false
		for prev in cells:
			if area.intersects(prev):valid=false
		cells.append(area)
	check(valid,"Controls and pointer coordinates at %d%%"%app.prefs.scale)

func fit(text:String,size:int,width:int):
	check(Catalog.TITLE.get_string_size(text.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width,"No clipped label "+text)

func verify_card(key:String):
	var item:Dictionary=book.entries[key]
	if key=="e:Spillway":check("lane below" in item.text,"The deck stays dry")
	if key=="e:CRANE":check("trailers" in item.tip,"Freight holds for tows across the rails")
	if key=="e:PUMP":check("bank 2" in item.tip and "upper deck" in item.tip,"Explain the underpass")
	if key=="v:bike": check("4.71" in item.text and item.stats[1][0]=="BASE SPEED","Runner distinguishes the faster salt gearing")
	if key in ["v:boss","v:jack","v:rake","v:tug"]: check("Drought" in item.tip and "36" in item.tip,"Opening warning included on every boss")
	check(item.title!="" and item.text!="" and item.tip!="","Both field notes filled for "+key)
	for stat in item.stats:fit(stat[1],19,154)
	if item.has("branch"):fit(item.title,13,98)
	elif item.has("part"):fit(item.title,18,190)
	else:fit(item.title,15,139)
	for line in [item.text,item.tip]:
		var height:=Catalog.BODY.get_multiline_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,538,18).y
		check(height<=60,"Detail fits the inspection plate for "+key)

func run():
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
		check(book.selected=="" and book.controls.size()==5,"Unseen page shows no names or selectable entries")
		await press(KEY_DOWN)
		check(book.selected=="","Keyboard cannot browse undiscovered entries")
		for key in book.pages[group]:roster[key]=true
	check(book.pages[1].size()==13 and book.pages[2].size()==18 and book.pages[3].size()==6,"Full four-stop roster")
	check(roster.size()==37,"Discovery keys remain unique")
	for key in ["v:rake","v:boss","v:jack","v:tug","v:tender","e:Spillway","e:FAN","e:CRANE","e:PUMP","e:CREW","e:REPAIR"]:
		check(roster.has(key),"Registered "+key)
	for stop in Game.Map.MAPS.size():
		var g:=Game.new(stop)
		for v in g.convoy.values():check(roster.has("v:"+v.get("machine",v.type)),"All local chassis registered")
		for tower in g.tower_types():
			check(roster.has("t:"+tower) and roster.has("b:"+tower+":0") and roster.has("b:"+tower+":1"),"Both branches registered on "+tower)
	book.queue_free()
	for key in ["v:boss","v:tug","t:axle","b:axle:1","e:CRANE"]:app.profile.discover(key)
	await open()
	await press(KEY_3)
	check(book.selected=="t:axle" and not book.controls.has("b:axle:0"),"A known tower reveals no unfitted branch")
	await press(KEY_DOWN)
	check(book.selected=="b:axle:1" and "Track circuit" in book.entries[book.selected].sub,"Known branch includes its capstone")
	await press(KEY_DOWN)
	check(book.selected=="t:axle","Keyboard skips all hidden refits")
	await press(KEY_LEFT)
	check(book.selected=="v:boss","First known vehicle selected")
	await press(KEY_UP)
	check(book.selected=="v:tug" and not book.controls.has("v:rake"),"Boss encounters stay distinct")
	await press(KEY_ESCAPE)
	check(finished_count==1,"Escape closes the book")
	book.queue_free()
	for key in roster:app.profile.discover(key)
	await open()
	for scale in [90,100,115]:
		app.prefs.scale=scale
		book.queue_redraw()
		await process_frame
		for group in 4:
			await click("tab"+str(group))
			bounds()
			check(book.controls.size()==5+book.pages[group].size(),"Every discovered card is selectable")
			if scale==100:
				for key in book.pages[group]:
					await click(key)
					check(book.selected==key,"Clicked card displays correct record")
					verify_card(key)
	await click("back")
	check(finished_count==2,"Back closes the book")
	book.queue_free()
	await open()
	await press(KEY_L)
	check(finished_count==3,"L releases field guide focus")
	print("Field guide: %d checks, %d failed"%[checks,failures])
	quit(int(failures>0))
