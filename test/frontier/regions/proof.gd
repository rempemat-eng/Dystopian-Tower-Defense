extends "res://test/dry_road/road.gd"
## Two regional issues on the same live carriageway, with one arbitrarily
## staged vehicle per photograph. No settings file, dispatch or game save.
const Dress=preload("res://test/frontier/regions/issue.gd")
const Game=preload("res://src/game.gd")
const DIMS=[Vector2i(286,190),Vector2i(864,646)]
var stop:=3
var index:int

func run():
	var args:=OS.get_cmdline_user_args()
	if args.size()<2:return err("Supply output and jobs")
	if args.has("--pass"):
		stop=0
		args.remove_at(args.find("--pass"))
	folder=args[0]
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:return err("Bad output path")
	app=GAME.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.sound.mute(true)
	app.profile.set_lesson_complete(stop)
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app.cursor=Vector2(-999,-999)
	app.new_run(false,[stop,1,0])
	# The ground, wind and effect layers carry survey marks and lane
	# arrows. They project at Play even when the 3D lens moves closer.
	app.ground.hide()
	app.effects_layer.hide()
	app.wind.hide()
	app.overlay.hide()
	app.navigation.hide()
	root.size=SIZE
	await process_frame
	app._apply_graphics()
	var game:Game=app.game
	index=8*MAP.STEP+10 if stop==3 else 27*MAP.STEP+9
	app.surveyor.tilt(0,true)
	app.surveyor.goto(game.map.road[index],PLAY)
	for k in 12:app.surveyor.advance(.15)
	app._process(0.)
	app.rigs.set_view(PLAY,app.surveyor.offset)
	app.rigs.sun.shadow_enabled=true
	app.rigs.set_quality(2)
	if not is_equal_approx(MAP.magnification,PLAY) or MAP.pitch!=MAP.PITCH:
		return err("Use Standard Play")
	await process_frame
	for job in args.slice(1):
		await take(job)
		if bad:return
	app.sound._music.stop()
	await process_frame
	quit()

func _extent(rig,camera:Camera3D)->Rect2:
	var bounds:=Rect2()
	var started:=false
	var inv:=camera.global_transform.affine_inverse()
	var px:=SIZE.x/camera.size
	for part:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		var verts:PackedVector3Array=part.mesh.surface_get_arrays(0)[0]
		for v in (inv*part.global_transform)*verts:
			var pixel:=Vector2(v.x,-v.y)*px+CENTER
			if not started:
				started=true
				bounds=Rect2(pixel,Vector2.ZERO)
			else:bounds=bounds.expand(pixel)
	return bounds

func take(job:String):
	var game:Game=app.game
	var code:String=Dress.CODES[job]
	var unit:Dictionary=game.convoy[Dress.LETTERS[job]]
	var cam:Camera3D=app.rigs.stage_camera
	var keep:=cam.position
	var span:=cam.size
	var centre:=Vector2.ZERO
	var lens:=1.
	var whole:=Rect2i(Vector2i.ZERO,SIZE)
	var existing:int=app.rigs.instances.size()
	var shadows:int=app.rigs.contacts.multimesh.visible_instance_count
	for region:String in ["coast","snow"]:
		game._next_id=1
		var e:=game._make_enemy(unit,unit.hp)
		e.distance=game.map.distances[index]
		game._position(e)
		var rig=app.rigs._obtain(e.id,code,1)
		if not Dress.fit(rig.van,region):return err("Unmatched book "+job)
		app.rigs.sync(game,3.25)
		if app.rigs.contacts.multimesh.visible_instance_count!=shadows+1:return err("Extra contact "+job)
		if not rig.shade or not rig.shade.visible or app.rigs.instances.size()!=existing+1:
			return err("Contact count "+job)
		var spot:=Vector2(e.x,e.z)
		var ref:=cam.unproject_position(MAP.stage(Vector3(e.x,0.,e.z)))
		if (ref-MAP.screen(spot)*1.5).length()>.24:return err("Play projection drift")
		var extent:=_extent(rig,cam)
		var id:=job+"-"+region
		if region=="coast":
			centre=extent.get_center()
			lens=maxf(extent.size.x/729.,extent.size.y/502.)*span
		print(id," at ",spot," L ",rig.van.unit*rig.van.bed.limits.size.x,
			"  Play ",extent.size,"   inspector ",snappedf(lens,.001))
		for pass_id in 2:
			var size:Vector2i=DIMS[pass_id]
			var mid:=centre
			var tag:="-play" if pass_id==0 else "-detail"
			if pass_id==1:
				cam.size=lens
				var delta:=(centre-CENTER)*span/SIZE.x
				cam.position=keep+cam.basis.x*delta.x-cam.basis.y*delta.y
				mid=CENTER
				extent=_extent(rig,cam)
			var crop:=Rect2i(Vector2i((mid-Vector2(size)*.5).round()),size)
			if not whole.encloses(crop) or not Rect2(crop).grow(-8.).encloses(extent):
				return err(id+tag+" clipped "+str(extent))
			await RenderingServer.frame_post_draw
			var scene:=root.get_texture().get_image()
			if scene.get_size()!=SIZE or app.rigs.size!=SIZE:return err("Non-native stage")
			if scene.get_region(crop).save_png(folder.path_join(id+tag+".png"))!=OK:
				return err("Cannot write "+id)
			await process_frame
		cam.size=span
		cam.position=keep
		game.enemies.clear()
		app.rigs.sync(game,3.25)
		if app.rigs.instances.size()!=existing:return err("Leaked delivery")
