extends SceneTree
## Read the linked line's own first six notes. The full archive example
## uses an independent in-memory book with all pages issued.
const Cards=preload("res://src/regional/line/field_cards.gd")
const Station=preload("res://src/regional/line/station.gd")
var folder:=""

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func snap(file:String)->bool:
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	print("Captured ",file," at ",frame.get_size())
	if frame.get_size()!=Vector2i(1920,1080):return false
	return frame.save_png(folder.path_join(file+".png"))==OK

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(1)
		return
	folder=args[0]
	root.size=Vector2i(1920,1080)
	var station:=Station.new(false)
	root.add_child(station)
	for i in 3:await process_frame
	station.records.teach("deadwater")
	station.desk.issue()
	for i in 15:
		await process_frame
		if station.panel:break
	if not station.panel or not station.panel is Cards:
		push_error("First dispatch did not issue its notes")
		quit(1)
		return
	var slips:Cards=station.panel
	# Stage may have fitted the shared window to the host desktop. Restore
	# the capture size after the first active duty and before reading it.
	root.size=Vector2i(1920,1080)
	for i in 3:await process_frame
	for id in ["t:comb","v:bike"]:
		if not id in slips.listing:
			quit(1)
			return
		slips.select_card(slips.listing.find(id))
		if not await snap("Crew" if slips.current==slips.listing.find("t:comb") else "Runner"):
			quit(1)
			return
	slips.dismiss()
	station.home()
	for i in 4:await process_frame
	var record=station.records
	for id in record.IDS:record.results[id]={"Standard":Vector2i(2,9)}
	record.learn(Cards.CARDS.keys())
	station.desk.selected_stop(7)
	station._page("archive")
	var page:Cards=station.panel
	for id in ["t:grit","v:draw","t:blade","t:nest"]:
		page._act("section"+str(int(id.begins_with("v:"))))
		if not id in page.listing:
			quit(1)
			return
		page.select_card(page.listing.find(id))
		if not await snap({"t:grit":"Gritter","v:draw":"LastDraw","t:blade":"BladeCrew","t:nest":"GunNest"}[id]):
			quit(1)
			return
	page.dismiss()
	quit()
