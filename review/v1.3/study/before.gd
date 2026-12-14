extends SceneTree
# Run with Godot 4.7 at the Dustline project root. Outputs go beside this script.
const Game=preload("res://src/game.gd")
const SCENE=preload("res://main.tscn")
const Map=preload("res://src/map.gd")
const CENTER=Vector2(12.25,6.95)
var out: String
var app
var marks
var records={}
class CollarLayer extends "res://src/fx.gd":
	func _draw():
		for t in app.game.towers:
			_platform(t,false)

func save_data(label,obj):
	var f=FileAccess.open(out.path_join(label+".json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(obj,"\t"))
	f.close()

func _initialize():
	out=get_script().resource_path.get_base_dir().path_join("old")
	DirAccess.make_dir_recursive_absolute(out)
	var game=Game.new()
	var road=[]
	for point in game.map.road:road.append([point.x,point.y])
	save_data("road",road)
	if DisplayServer.get_name()=="headless": quit()
	else: call_deferred("run")

func station(g,x):
	for i in g.map.road.size()-1:
		var a=g.map.road[i]
		var b=g.map.road[i+1]
		if a.y>0 and a.x<=x and x<b.x:
			return lerpf(g.map.distances[i],g.map.distances[i+1],inverse_lerp(a.x,b.x,x))
	assert(false,"No eastbound road at requested x")
	return 0.

func stage(branch,crowd=false):
	var g=Game.new()
	app.game=g
	g.towers.clear()
	g.scrap=4000
	for site in [["repeater",1,6.7,2.7],["repeater",2,11.,4.9],["repeater",3,16.9,4.85],["mortar",1,8.75,9.65]]:
		g._place(Vector2(site[2],site[3]),site[0])
		var t=g.towers.back()
		for i in site[1]-1:g.upgrade(t.id,branch)
		t.angle=deg_to_rad(30.)
	g.start_wave()
	g._spawn_in=1000
	# Let the original rigs settle before introducing traffic. Freeze the
	# rig clock after this point so the tracking animation never advances.
	app.rigs.sync(g,2.)
	app.rigs.sync(g,4.)
	app.clock=4.
	var traffic=[["b",7.65],["r",11.35],["h",15.05]]
	if crowd: traffic=[["r",5.64],["b",7.65],["r",9.27],["r",11.35],["b",12.95],["h",15.05],["r",17.32],["b",18.88]]
	for a in traffic:
		var e=g._make_enemy(g.convoy[a[0]],g.convoy[a[0]].hp)
		e.distance=station(g,a[1])
		g._position(e)
		if crowd:
			e.hp=maxi(1,roundi(e.max_hp*[.83,.56,.78,.33,.61,.52,.87,.24][g.enemies.size()-1]))
			e.marked=g.enemies.size() in [3,6]
	g.events.clear()
	app.rigs.sync(g,4.)

func v2(v):return [v.x,v.y]
func v3(v):return [v.x,v.y,v.z]
func pose(cam,n):
	return {"pixel":v2(cam.unproject_position(n.global_position)),"xyz":v3(n.global_position),"rotation":v3(n.global_rotation),"scale":v3(n.global_transform.basis.get_scale())}

func measure(label):
	var cam=app.rigs.stage_camera
	var focus=cam.unproject_position(Vector3(CENTER.x,0.,CENTER.y))
	var ppm=app.rigs.size.x/cam.size
	var actors={}
	for a in app.game.towers+app.game.enemies:
		var tower=a.has("level")
		var rig=app.rigs.instances[-a.id if tower else a.id]
		var rec=pose(cam,rig)
		rec["ground_pixel"]=v2(cam.unproject_position(Vector3(a.x,0.,a.z)))
		rec["type"]=a.type
		rec["angle_rad"]=a.angle
		rec["angle_deg"]=rad_to_deg(a.angle)
		if tower:
			rec["level"]=a.level
			rec["branch"]=a.branch
			rec["head"]=pose(cam,rig.head)
			assert(absf(rig.head.rotation.y+a.angle)<.0001)
		else:rec["distance"]=a.distance
		actors[a.type+str(a.get("level",""))]=rec
	records[label]={"resolution":v2(app.rigs.size),"ppm":ppm,"focus_pixel":v2(focus),"camera_xyz":v3(cam.position),"camera_rotation":v3(cam.rotation),"actors":actors}
	print(label," ",app.rigs.size," px/m ",ppm," focus ",focus," shadows ",app.rigs.sun.shadow_enabled)
	save_data("positions",records)

func capture(label,zoom):
	root.size=Vector2i(1920,1080) if zoom==1 else Vector2i(3840,2160)
	await process_frame
	app._apply_graphics()
	app.surveyor.reset()
	if zoom!=1:
		app.surveyor.goto(CENTER,zoom)
		for i in 12:app.surveyor.advance(.12)
	app.rigs.set_view(app.surveyor.zoom,app.surveyor.offset)
	app.rigs.sync(app.game,4.)
	marks.visible=zoom==1
	marks.queue_redraw()
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	assert(shot.get_size()==root.size and app.rigs.size==root.size)
	measure(label)
	var err=shot.save_png(out.path_join(label+".png"))
	assert(err==OK)

func run():
	app=SCENE.instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.prefs.muted=true
	app.prefs.graphics=2
	app.prefs.auto_graphics=false
	app.quality.configure(2,false)
	app._apply_settings()
	app.sound.mute(true)
	root.size=Vector2i(1920,1080)
	for i in 3:await process_frame
	app.cursor=Vector2(-100,-100)
	app.profile.set_lesson_complete(0,true)
	app.new_run(false,[0,1,0])
	app.rigs.preview("",Vector2.ZERO,false)
	app.overlay.hide()
	app.navigation.hide()
	app.effects_layer.hide()
	app.wind.hide()
	app.ground.hide()
	marks=CollarLayer.new()
	app.add_child(marks)
	for b in 2:
		stage(b)
		var prefix="sky" if b==1 else ""
		await capture(prefix+"fit",1.)
		await capture(prefix+"close",3.)
	stage(0,true)
	root.size=Vector2i(1920,1080)
	await process_frame
	app._apply_graphics()
	app.surveyor.reset()
	app.rigs.set_view(1.,Vector2.ZERO)
	app.rigs.sync(app.game,4.)
	var cars=[]
	var cam=app.rigs.stage_camera
	for e in app.game.enemies:
		var v=pose(cam,app.rigs.instances[e.id])
		v["type"]=e.type
		v["angle_rad"]=e.angle
		v["ground_pixel"]=v2(cam.unproject_position(Vector3(e.x,0.,e.z)))
		v["hp"]=float(e.hp)/e.max_hp
		v["marked"]=bool(e.marked)
		cars.append(v)
	save_data("traffic",cars)
	marks.hide()
	app.selected=app.game.towers[1].id
	app.effects_layer.show()
	app.effects_layer.queue_redraw()
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	assert(img.get_size()==root.size)
	assert(img.get_region(Rect2i(1060,532,640,304)).save_png(out.path_join("traffic.png"))==OK)
	app.sound._music.stop()
	quit()
