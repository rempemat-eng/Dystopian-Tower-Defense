extends SceneTree

const Quality=preload("res://src/quality.gd")
const Profile=preload("res://src/profile.gd")
var checks:=0
var failed:=0

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func _initialize():call_deferred("run")

func run():
	var q:=Quality.new()
	check(Quality.native_size(Vector2i(2560,1440))==Vector2i(2560,1440),"2x Retina buffer")
	check(Quality.native_size(Vector2i(3024,1964))==Vector2i(3024,1701),"Preserve native width inside bars")
	check(Quality.native_size(Vector2i(2560,1080))==Vector2i(1920,1080),"Preserve native height on ultrawide")
	var now:=0
	for dt in [20000,16667,25000,25000,16667,25000,25000,1100000]:
		for frame in (1 if dt>1000000 else ceili(1e6/dt)):
			now+=dt
			check(not q.sample(now,true),"Boundary, isolated slow frames, healthy windows and suspend")
	for i in 2:
		for frame in 90:
			now+=25000
			check(not q.sample(now,true),"Short burst")
		q.sample(now,false)
	for tier in [2,1]:
		for frame in 121:
			now+=25000
			check(q.sample(now,true)==(frame==120),"Step down only at 3 consecutive seconds")
		check(q.tier==tier-1,"Only one preset at a time")
	for f in 200:q.sample(now+f*33000,true)
	check(q.tier==0,"Low floor")
	q.configure(2,false)
	for f in 200:q.sample(now+f*33000,true)
	check(q.tier==2,"Manual setting")
	# A renderer can miss the whole one-second measurement window.
	# Ignore one stall, but don't leave a struggling device stuck on High.
	q.configure(2,true)
	q.sample(now,true)
	for dt in [1350000,16667,2100000,2200000]:
		now+=dt
		check(not q.sample(now,true),"One stall or a short pair cannot demote")
	q.sample(now,false)
	for dt in [2000000,2000000,2000000,18000000,1100000,2200000]:
		now+=dt
		check(not q.sample(now,true),"A pause or sleep breaks a chain of stalls")
	now+=1700000
	check(q.sample(now,true) and q.tier==1,"Three consecutive stalled frames step down once")
	for i in 4:
		now+=1500000
		check(q.sample(now,true)==(i==3),"A fresh window is required after each drop")
	check(q.tier==0,"Persistent stalls can reach Low")
	q.configure(2,false)
	for i in 8:
		now+=1500000
		check(not q.sample(now,true) and q.tier==2,"Stalls cannot override manual quality")
	var app=preload("res://main.tscn").instantiate()
	app.profile_path="user://quality-test-%s.json"%OS.get_process_id()
	root.add_child(app)
	app.set_process(false)
	app.action("sound")
	app.action("settings")
	app.action("auto_graphics")
	app.action("graphics0")
	check(not app.quality.automatic and app.title_scene.view.size==Quality.DESIGN,"Settings also resize menu")
	var saved=Profile.new(app.profile_path)
	check(saved.prefs.graphics==0 and not saved.prefs.auto_graphics,"Persist both settings")
	app.action("resume")
	app.diagnostics.toggle()
	for stop in 4:
		app.profile.set_lesson_complete(stop,true)
		app.new_run(false,[stop,1,0])
		check(app.profile.knows("e:CREW"),"Crew is visible from the opening setup")
		app.action("pause")
		app._process(0.)
		check(app.rigs.render_target_update_mode!=SubViewport.UPDATE_WHEN_VISIBLE,"Pause on first dispatch frame suspends the board")
		app.action("resume")
		app.action("speed")
		app.action("launch")
		app._process(.1)
		app.action("pause")
		app.action("settings")
		var ticks:float=app.game._spawn_in
		var checkpoint:Dictionary=app.profile.checkpoint.duplicate(true)
		for tier in [1,2,0,2]:
			app.action("graphics%d"%tier)
			app.action("scale_down" if tier==2 else "scale_up")
			app._process(.1)
			await process_frame
			check(app.rigs.size==Quality.DESIGN and app.effects_layer.tier==tier,"World and effects")
			check(app.rigs.sun.shadow_enabled==(tier==2),"Only High uses directional shadows")
			check(Quality.NAMES[tier].to_upper() in app.diagnostics.renderer,"F3 shows active preset")
			check(app.ink.get_shader_parameter("detail")==tier,"Ink preset")
			check((Vector2(app.rigs.size)*app.layer.scale).is_equal_approx(Vector2(1280,720)),"Clicks and overlay in native coordinates")
			check(app.game._spawn_in==ticks and app.profile.checkpoint==checkpoint,"No simulation or checkpoint changes in Settings")
		app.action("resume")
		app.action("resume")
		app._process(.1)
		check(app.game._spawn_in<ticks and app.speed==2,"Continue at 2x")
	app.quality.configure(2,true)
	for i in 121:app.quality.sample(i*25000,true)
	app._apply_graphics()
	check(app.quality.tier==1 and app.prefs.graphics==2,"Reduction never overwrites player selection")
	app.action("pause")
	app.action("settings")
	app.action("graphics2")
	check(app.quality.tier==2,"Explicit selection retries")
	for prefs in [{},{"graphics":-1,"auto_graphics":"true"},{"graphics":3},{"graphics":1.5}]:
		var file=FileAccess.open(app.profile_path,FileAccess.WRITE)
		file.store_string(JSON.stringify({"version":4,"prefs":prefs}))
		file.close()
		var recovered=Profile.new(app.profile_path)
		check(recovered.prefs.graphics==2 and recovered.prefs.auto_graphics,"Old or corrupt preset defaults")
	DirAccess.remove_absolute(app.profile_path)
	app.queue_free()
	await process_frame
	print("Graphics: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
