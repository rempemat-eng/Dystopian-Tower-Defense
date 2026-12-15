extends SceneTree
## Render the two live columns on the signed RC comparison plates.
## godot --audio-driver Dummy -s test/crew_proof.gd -- review/angle [02 ...]
## Requires a display and the original plates in a source checkout.
const GAME = preload("res://src/game.gd")
const ROAD = preload("res://src/map.gd")
const SCENE = preload("res://main.tscn")
const CREWS := ["repeater","pitch","mortar","sight","rack","flak","comb","winch","standpipe","watch"]
const SITES := [2,3,4] # SW, NW and NE at the scale
const SIZES := [Vector2i(1920,1080),Vector2i(3840,2160)]
const CROPS := [Vector2i(340,236),Vector2i(740,650)]
const DEST := [Vector2i(1710,560),Vector2i(930,353)]
const POSES := [.24,.21,.16]
var app
var directory := "res://review/angle"
var live := {}

func _initialize():
	call_deferred("run")

func fail(message:String):
	push_error(message)
	quit(1)

func stage(key:String)->bool:
	var g := GAME.new()
	var keys:Array = g.loadout.duplicate()
	if key not in keys: keys[-1]=key
	if not g.set_loadout(keys,true):return false
	# All crews use the same real sites. Only the purchase budget and
	# facing are staged. Each capstone comes through the upgrade path.
	g.scrap=5000
	for i in SITES.size():
		if not g.build(g.map.sites[SITES[i]],key):return false
		var t:Dictionary=g.towers.back()
		if key!="comb":t.angle=POSES[i]
		if i>0:
			if not g.upgrade(t.id,i-1) or not g.upgrade(t.id,i-1):return false
	app.game=g
	app.clock=0.
	app._process(0.)
	app.clock=1.25
	app._process(0.)
	return true

func frame(column:int,number:int)->bool:
	var key:String=CREWS[number-1]
	if not stage(key):return false
	await RenderingServer.frame_post_draw
	var shot:Image=root.get_texture().get_image()
	var pixels:Vector2i=SIZES[column]
	if shot.get_size()!=pixels or app.rigs.size!=pixels or app.quality.tier!=1:return false
	var size:Vector2i=CROPS[column]
	var samples:Array=[]
	for i in SITES.size():
		var at:Vector2=app.game.map.sites[SITES[i]]
		var center:Vector2=ROAD.screen(at)-ROAD.lift(.7*ROAD.tower_scale())
		var pos:=Vector2i((center*(pixels.x/1280.)-Vector2(size)*.5).round())
		# Keep the spill stop across the road above the Play crop.
		if i==0 and column==0:pos.y+=27
		var crop:=Rect2i(pos,size)
		if not Rect2i(Vector2i.ZERO,pixels).encloses(crop):return false
		var sample:=shot.get_region(crop)
		sample.convert(Image.FORMAT_RGB8)
		samples.append(sample)
	print("CROP ",key," ",pixels," ",ROAD.magnification)
	if column==0:
		live[number]=samples
		return true
	# Preserve the original Blender column, typography and captions.
	# Both image slots are replaced at 1:1 with no resampling or grading.
	var filename:="Crew%02d.png"%number
	var plate:=Image.load_from_file("res://review/v1.3/rc/"+filename)
	if plate==null or plate.get_size()!=Vector2i(2090,2720):return false
	plate.convert(Image.FORMAT_RGB8)
	for row in SITES.size():
		for c in 2:
			var sample:Image=[live[number],samples][c][row]
			var target:Vector2i=DEST[c]+Vector2i(0,row*785)
			plate.blit_rect(sample,Rect2i(Vector2i.ZERO,sample.get_size()),target)
			if plate.get_region(Rect2i(target,CROPS[c])).get_data()!=sample.get_data():return false
	var path:=directory.path_join(filename)
	if plate.save_png(path)!=OK:return false
	print("PLATE ",path)
	return true

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size():directory=args[0]
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:return fail("Invalid output directory")
	var selected:Array=range(1,CREWS.size()+1)
	if args.size()>1:
		selected.clear()
		for s in args.slice(1):
			if not s.is_valid_int() or int(s)<1 or int(s)>CREWS.size():return fail("Bad plate number")
			selected.append(int(s))
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(0)
	app.prefs.graphics=1
	app.prefs.auto_graphics=false
	app.quality.configure(1,false)
	app.cursor=Vector2(-999,-999)
	app.new_run()
	app.overlay.hide()
	app.navigation.hide()
	for c in 2:
		root.size=SIZES[c]
		await process_frame
		app._apply_graphics()
		var zoom:float=[1.65,3.][c]
		app.surveyor.goto(Vector2.ZERO,zoom)
		for i in 12:app.surveyor.advance(.15)
		if ROAD.magnification!=zoom:return fail("Wrong magnification")
		app.rigs.set_view(zoom,app.surveyor.offset)
		for i in app.rigs.REST_FRAMES+1:app.rigs.sync(app.game,app.clock)
		for i in 2:await process_frame
		for number in selected:
			if not await frame(c,number):return fail("Failed to render plate %d"%number)
			await process_frame
	app.sound._music.stop()
	quit()
