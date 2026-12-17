extends SceneTree
## Inspect the actual cached HUD, help and field-guide views. A logical
## atlas rectangle locates each parked model even when density changes.
const Rigs=preload("res://src/rigs.gd")
var app
var checks:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func inspect(cell:Rigs.PortraitCell,slot:Rect2,pixels:int):
	var dock:SubViewport=app.rigs.portraits
	check(cell.size==Vector2i.ONE*pixels,"Native portrait size for "+str(slot))
	check(cell.msaa_3d==Viewport.MSAA_4X and cell.transparent_bg,"Antialiased silhouette over the original plate")
	check(cell.find_world_3d()==dock.find_world_3d(),"No copy of the portrait models")
	var center:=dock.get_camera_3d().project_position(slot.get_center(),25.)
	check(cell.camera.unproject_position(center).distance_to(Vector2(cell.size)*.5)<.01,"Dock cell projects to the exact center")
	check(cell.render_target_update_mode in [SubViewport.UPDATE_DISABLED,SubViewport.UPDATE_ONCE],"Still portrait never renders continuously")

func thumbnail(cache:Rigs.PortraitCache,slot:Rect2,pixels:int):
	var key:=Vector4i(int(slot.position.x),int(slot.position.y),pixels,pixels)
	check(cache.cells.has(key),"Expected native thumbnail "+str(key))
	if cache.cells.has(key):inspect(cache.cells[key],slot,pixels)

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.sound.mute(true)
	app.set_process(false)
	app.overlay.set_process(false)
	for stop in 4:app.profile.set_lesson_complete(stop)
	for key in ["t:repeater","b:repeater:0","v:bike","e:FAN"]:app.profile.discover(key)
	app.new_run()
	# The crew register uses ink pictograms. Select the starter to inspect
	# the full, exposed stock portrait and the two upgrade previews.
	app.selected=1
	var stock:=Rect2(0,0,100,100)
	var before:WeakRef
	for width in [1280,2560,3024,3840]:
		app.rigs.size=Vector2i(width,roundi(width*9./16.))
		var density:float=width/1280.
		for percent in [90,100,115]:
			app.prefs.scale=percent
			app.overlay.queue_redraw()
			await process_frame
			var cache:Rigs.PortraitCache=app.overlay._portraits
			# The installed post has a 32-point portrait beside the name
			# and stats. Only the two refit previews change with card width.
			var span:=roundi(32*percent*.01*density)
			thumbnail(cache,stock,span)
			var preview:=roundi((32 if percent>100 else 52)*percent*.01*density)
			for branch in 2:
				thumbnail(cache,Rect2(120*branch,100,120,116),preview)
			if before:check(not before.get_ref(),"Superseded HUD buffer released")
			var first=cache.cells.get(Vector4i(0,0,span,span))
			if not first:continue
			before=weakref(first)
			app.overlay.queue_redraw()
			await process_frame
			check(cache.cells.get(Vector4i(0,0,span,span))==first,"Repeat HUD draw reuses the portrait")
	app.selected=-1
	app.modal="help"
	app.overlay.queue_redraw()
	await process_frame
	# Full sheets cap at 100% even when the live rails use 115%.
	# At 3840 wide each point still needs three native pixels.
	check(app.overlay.menu_zoom()==1.,"Full sheets fit the canvas at large HUD scale")
	thumbnail(app.overlay._portraits,Rect2(500,0,100,100),56*3)
	app.show_guide()
	var book=app.guide
	book.turn(2)
	await process_frame
	check(app.overlay._portraits.cells.is_empty(),"Hidden help thumbnails retired")
	thumbnail(book._portraits,stock,36*3)
	inspect(book._details[0].cell,stock,172*3)
	book.cycle(1)
	await process_frame
	for i in 2:
		inspect(book._details[i].cell,Rect2(0,100+i*116,120,116),124*3)
	book.turn(3)
	await process_frame
	thumbnail(book._portraits,Rect2(1300,0,100,100),36*3)
	check(book._portraits.cells.size()==1,"Only the fan uses a 3D equipment cell")
	app.close_guide()
	app.queue_free()
	await process_frame
	print("Portraits: %d checks, %d failed"%[checks,failed])
	quit(1 if failed else 0)
