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
	route.selected_stop(12)
	route.show_map()
	await still("Filter")
	route.selected_stop(13)
	await still("Gallery")
	route.selected_stop(14)
	await still("Kilometre")
	route.selected_stop(15)
	await still("Taps")
	route._open("challenge")
	await still("ShiftChange")
	route._open("infinite")
	await still("Infinite")
	route.queue_free()
	var roster:=Roster.new()
	root.add_child(roster)
	roster.open(records,15)
	await still("TapOrder")
	roster.queue_free()
	var desk:=Train.new()
	root.add_child(desk)
	desk.open(records)
	for id in ["bore"]:
		desk._select(id)
		await still("Train-"+id)
	desk.queue_free()
	var panel:=Field.new()
	root.add_child(panel)
	var ids=Field.CARDS.keys()
	for id in ["t:bore","v:clearing","v:cornice","v:manifold","v:mainhead"]:
		panel.show_cards(ids,true)
		panel._act("section0" if id.begins_with("t") else "section1")
		panel.select_card(panel.listing.find(id))
		await still("Card-"+id.substr(2))
	quit()
