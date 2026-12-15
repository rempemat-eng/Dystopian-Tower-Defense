extends SceneTree
## Run headless for the rig contracts, or pass an output PNG on a display
## to record the first placement, refit and sale at native Play scale.
const SCENE=preload("res://main.tscn")
const Rigs=preload("res://src/rigs.gd")
const Game=Rigs.Game
const SIZE:=Vector2i(1920,1080)
const CROP:=Vector2i(308,246)
var checks:=0
var failed:=0
var app
var plate:Image
var output:=""
var site:Vector2

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func check(ok:bool,reason:String):
	checks+=1
	if not ok:
		push_error(reason)
		failed+=1

func sample(column:int,row:int):
	if not plate:return
	app.overlay.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	var center:=Vector2i((Rigs.Map.screen(site)-Vector2(0,19))*1.5)
	var region:=Rect2i(center-CROP/2,CROP)
	check(shot.get_size()==SIZE and app.rigs.size==SIZE and Rect2i(Vector2i.ZERO,SIZE).encloses(region),"Native board crop")
	shot.convert(Image.FORMAT_RGB8)
	plate.blit_rect(shot,region,Vector2i(column,row)*(CROP+Vector2i(4,4)))

func tick(dt:float):
	app._process(dt)
	app.overlay._process(dt)

func test_braking():
	for mass:float in [.71,1.,1.28]:
		var model:=Rigs.Rig.new()
		check(Rigs.brake(model,4.,.05,mass)==0.,"No initial lurch")
		var pitch:=Rigs.brake(model,0.,.05,mass)
		check(pitch<-.013 and pitch>=-.037,"Decelerate into a queue")
		check(Rigs.brake(model,7.,0.,mass)==pitch and model.last_speed==0.,"Paused suspension")
		for i in 24:Rigs.brake(model,0.,.05,mass)
		check(absf(model.dive)<.0001,"No permanent rocking")
		check(Rigs.brake(model,4.,.05,mass)>0.,"Transfer onto rear on release")
		model.free()

func run():
	test_braking()
	var args:=OS.get_cmdline_user_args()
	if args.size():
		output=args[0]
		plate=Image.create(CROP.x*4+12,CROP.y*3+8,false,Image.FORMAT_RGB8)
		plate.fill(Color("151f22"))
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.set_process_input(false)
	app.overlay.set_process(false)
	app.sound.mute(true)
	app.cursor=Vector2(-800,-800)
	if plate:
		for n in 2:await process_frame
		root.size=SIZE
		await process_frame
	app.quality.configure(2,false)
	app._apply_graphics()
	app.profile.set_lesson_complete(0)
	app.new_run(false,[0,1,0])
	site=app.tutor.first_site(app.game.map)
	app.surveyor.goto(site,1.65)
	for i in 13:tick(.15)
	app.action("repeater")
	app.click(Rigs.Map.screen(site))
	check(app.game.towers.size()==2,"First site accepted")
	if failed:quit(1);return
	var first=app.rigs.instances[-1]
	check(first.temporary==null,"Installed watch present on entry")
	for row in 3:
		if row>0:
			app.click(Rigs.Map.screen(site))
			check(app.selected==2,"Select newly built post")
			app.action("upgrade" if row==1 else "sell")
			app.cancel()
		tick(0.)
		var last:=-1.
		for column in 4:
			tick([.035,.087,.087,.137][column])
			if row!=2:
				var rig=app.rigs.instances[-2]
				check(rig.level==row+1 and rig.plinth.scale.is_equal_approx(Vector3.ONE) and rig.head.scale.is_equal_approx(Vector3.ONE),"Rigid joints throughout")
				var shadow=rig.get_node("CrewProjection")
				check(shadow._cut>last,"Monotonic assembly and projection")
				last=shadow._cut
				if column<3:
					check(rig.temporary!=null and rig.temporary.get_shader_parameter("stock")!=null,"Temporary mask retains enamel")
					check(is_equal_approx(rig.temporary.get_shader_parameter("installed_to"),last*rig.scale.y),"Directional and local shadows agree")
					check(first.temporary==null and first.head.material_override!=rig.temporary,"Other crew unchanged")
					var previous:float=rig.created
					tick(0.)
					check(shadow._cut==last and rig.created==previous,"No assembly while paused")
				else:
					check(rig.temporary==null and rig.head.material_override==rig.finish and last==64.,"Shared materials restored")
			else:check(not app.rigs.instances.has(-2),"Sold post retired immediately")
			await sample(column,row)
		for i in 4:tick(.15)
	if plate:check(plate.save_png(output)==OK,"Write unscaled assembly frames")
	var g:=Game.new()
	g._place(site,"repeater")
	app.rigs.sync(g,0.)
	check(app.rigs.instances[-2].temporary==null,"A restored post does not replay construction")
	g._place(g.map.sites[3],"mortar")
	app.rigs.sync(g,.04)
	app.rigs.animate({"kind":"shot","tower_id":3,"target_id":33},.06)
	app.rigs.sync(g,.06)
	check(app.rigs.instances[-3].temporary==null and app.rigs.instances[-3].recoil>0.,"First shot takes priority over assembly")
	app.sound._music.stop()
	print("Rig motion: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
