extends SceneTree
## Render the real roster at fixed points in the campaign. All receipts
## are temporary examples and never reach the player's files.
const Manifest=preload("res://src/regional/line/roster_panel.gd")
const Book=Manifest.Book
var page:Manifest
var records:=Book.new(false)
var folder:=""
var closed:=0
var count:=0
var failed:=0

func expect(ok:bool,why:String):
	count+=1
	if not ok:
		failed+=1
		push_error(why)

func key(code:int):
	var event:=InputEventKey.new()
	event.pressed=true
	event.keycode=code
	page._input(event)

func tap(code:String,other:=""):
	var event:=InputEventMouseButton.new()
	event.position=page.controls[code].get_center()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	page._input(event)
	event.pressed=false
	if other:event.position=page.controls[other].get_center()
	page._input(event)

func picture(label:String):
	await process_frame
	await process_frame
	if folder:
		await RenderingServer.frame_post_draw
		var capture:=root.get_texture().get_image()
		expect(capture.get_size()==Vector2i(1920,1080) and capture.save_png(folder.path_join(label+".png"))==OK,"Native roster "+label)

func _initialize():call_deferred("verify")

func verify():
	var args:=OS.get_cmdline_user_args()
	if args:
		folder=args[0]
		expect(DirAccess.make_dir_recursive_absolute(folder)==OK,"Create roster capture folder")
		root.size=Vector2i(1920,1080)
	page=Manifest.new()
	root.add_child(page)
	page.closed.connect(func():closed+=1)
	expect(not page.visible and not page.open(records,7),"No preview of an unissued order")
	expect(page.open(records,0) and page.order.size()==3,"Order on arrival")
	await picture("PassOrder")
	expect(page.controls.size()==Book.ISSUE.size()+page.order.size()+3 and "bell" not in page.controls and "block" not in page.controls,"Three slots and active crews")
	tap("slot2")
	tap("grit")
	expect(page.notice!="" and page.order==records.loadout(0),"Cannot assign an unreached crew")
	tap("mortar","repeater")
	expect(page.order==records.loadout(0),"Release over a different card cancels")
	tap("mortar")
	expect(page.order==["repeater","winch","mortar"],"Exchange occupied slots")
	key(KEY_ESCAPE)
	expect(not page.visible and closed==1 and records.loadout(0)==records.defaults(0),"Cancel leaves the signed order intact")
	for i in Book.IDS.size()-1:records.results[Book.IDS[i]]={"Standard":Vector2i(2,12)}
	for node in [0,1]:expect(records.buy("scale",node),"Train a local")
	expect(page.open(records,6) and page.order.size()==6,"Six slots at the dock")
	await picture("DockOrder")
	key(KEY_2)
	await picture("TrainedOrder")
	expect(page.controls.size()==Book.ISSUE.size()+page.order.size()+3,"All slot buttons")
	for button in page.controls:
		var r:Rect2=page.controls[button]
		expect(r.size.x>25 and r.size.y>28,"Useful click area "+button)
		for other in page.controls:
			if other!=button:expect(not r.intersects(page.controls[other]),"No shared click areas")
	for j in page.jobs.size():
		page.candidate=j
		key(KEY_UP)
		expect(page.candidate%4==j%4,"Browse a crew column")
		key(KEY_DOWN)
		expect(page.candidate==j,"Skip Restore on vertical wrap")
	for at in 6:
		key(KEY_1+at)
		for job in Book.ISSUE:
			tap(job)
			expect(page.order[at]==job and records._valid_team(6,page.order),"Unique order with "+job)
	key(KEY_D)
	expect(page.order==records.defaults(6),"Default order before signing")
	key(KEY_1)
	key(KEY_RIGHT)
	key(KEY_SPACE)
	expect(page.order[0]=="comb","Keyboard-only exchange")
	key(KEY_ENTER)
	expect(not page.visible and closed==2 and records.loadout(6)[0]=="comb","Save and close")
	key(KEY_D)
	expect(records.loadout(6)[0]=="comb","Hidden panel is inert")
	expect(page.open(records,6),"Reopen")
	await process_frame
	await process_frame
	tap("defaults")
	tap("confirm")
	expect(records.loadout(6)==records.defaults(6) and closed==3,"Restore default from signed changes")
	print("Crew order: %d checks, %d failed"%[count,failed])
	quit(1 if failed else 0)
