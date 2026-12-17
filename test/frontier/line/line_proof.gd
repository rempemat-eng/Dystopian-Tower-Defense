extends SceneTree
## Use a demonstration ledger with two stars per stop. This script
## does not save, import or reset a player's game.
var folder:=""
const Desk=preload("res://src/regional/line/desk.gd")
const Book=preload("res://src/regional/line/book.gd")
const Field=Book.Fields
const Train=preload("res://src/regional/line/training_desk.gd")
const Roster=preload("res://src/regional/line/roster_panel.gd")
func _initialize():call_deferred("proof")
func still(id):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.get_size()!=Vector2i(1920,1080) or image.save_png(folder.path_join(id+".png"))!=OK:
		push_error("Could not save native capture "+id)
		quit(1)
func proof():
	var args:=OS.get_cmdline_user_args()
	folder=args[0] if args else "user://ledger"
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(1)
		return
	root.size=Vector2i(1920,1080)
	await process_frame
	var records:=Book.new(false)
	for id in Book.IDS:records.results[id]={Book.CAMPAIGN:Vector2i(2,14)}
	var route:=Desk.new()
	route.stamps=records
	root.add_child(route)
	route.selected_stop(7)
	route.show_map()
	await still("Regional")
	route.selected_stop(9)
	await still("Return")
	route.selected_stop(11)
	route._open("challenge")
	await still("Ferry")
	route.queue_free()
	var roster:=Roster.new()
	root.add_child(roster)
	roster.open(records,11)
	await still("FerryOrder")
	roster.queue_free()
	var desk:=Train.new()
	root.add_child(desk)
	desk.open(records)
	for id in ["ball","ferry_hand"]:
		desk._select(id)
		await still("Train-"+id)
	desk.queue_free()
	var panel:=Field.new()
	root.add_child(panel)
	var ids=Field.CARDS.keys()
	for id in ["t:ball","t:ferry_hand","v:shutter","v:ward","v:lineboat","v:ferry_cart","v:ballast"]:
		panel.show_cards(ids,true)
		panel._act("section0" if id.begins_with("t") else "section1")
		panel.select_card(panel.listing.find(id))
		await still("Card-"+id.substr(2))
	quit()
