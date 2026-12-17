extends SceneTree
## Drive the real projection, card drag, trackpad gestures and edge cues.
const Map=preload("res://src/map.gd")
const Surveyor=preload("res://src/surveyor.gd")
var app
var checks:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(what)

func button(p:Vector2,code:MouseButton,down:=true):
	var event:=InputEventMouseButton.new()
	event.position=p
	event.button_index=code
	event.pressed=down
	app._input(event)

func key(code:Key,pressed:=true):
	var event:=InputEventKey.new()
	event.keycode=code
	event.pressed=pressed
	app._input(event)

func settle():
	for i in 8:app._process(.12)

func _pitch_check():
	var camera:Camera3D=app.rigs.stage_camera
	var eye:=camera.global_basis.z
	check(absf(rad_to_deg(asin(eye.y))-35.)<.01 and absf(eye.x)<.0001,"35 degree elevation with no lateral shear")
	var scale:=Surveyor.FRAME/Vector2(app.rigs.size)
	var base:Vector2=app.game.map.start_site
	for h:float in [0.,.52,1.76,2.55]:
		var part:=Vector3(base.x,h,base.y)
		var pixel:=camera.unproject_position(Map.stage(part))*scale
		check(pixel.distance_to(Map.screen(base)-Map.lift(h))<.04 and Map.ground(pixel).distance_to(Map.projected_foot(part))<.005,"Raised part projects onto the pointer ray")
	var top:=Vector3(base.x,2.55+Map.glider_height(1.)+.51*Map.vehicle_height(),base.y)
	check(absf((camera.unproject_position(Map.stage(top))*scale).y-Map.screen(base).y+Map.lift(2.55).y+Map.glider_lift(1.))<.04,"Airborne cues follow the Glider")

func _fringe_check():
	var mesh:MeshInstance3D=app.rigs.terrain.fixed_surface
	if app.rigs.scenery:
		mesh=app.rigs.scenery.fixed_surface
		if app.rigs.scenery.has_node("Sea"):mesh=app.rigs.scenery.get_node("Sea")
	var box:=mesh.get_aabb()
	var extents:=Rect2(Vector2(box.position.x,box.position.z),Vector2(box.size.x,box.size.z))
	check(extents.has_point(Map.ground(Vector2.ZERO)) and extents.has_point(Map.ground(Surveyor.FRAME)),"Fit reaches both screen edges on "+app.game.map.title)

	# AABB alone can pass with a single cliff vertex at either extreme.
	# Intersect the real projected bed triangles under both frame edges.
	var play:Rect2=app.game.map.bounds
	var height:=Map.screen(play.end).y-Map.screen(play.position).y
	check(height>=420.,"Playable ground fills at least 70 percent of the field between the HUD plates")
	check(absf(app.rigs.world.scale.z*Map.EYE.y-Map.FIT_DEPTH)<.00001,"Fit unfolds the plan without pitching the machinery camera")
	var probes:Array[Vector2]=[]
	for x:float in [.5,320.,640.,960.,1279.5]:
		for y:float in [.5,719.5]:probes.append(Map.ground(Vector2(x,y)))
	var north:=probes[0].y
	var south:=probes[1].y
	var triangles:=mesh.mesh.get_faces()
	for index in range(0,triangles.size(),3):
		var a:=Map.projected_foot(triangles[index])
		var b:=Map.projected_foot(triangles[index+1])
		var c:=Map.projected_foot(triangles[index+2])
		if minf(a.y,minf(b.y,c.y))>north and maxf(a.y,maxf(b.y,c.y))<south:continue
		var face:=PackedVector2Array([a,b,c])
		for j in range(probes.size()-1,-1,-1):
			if Geometry2D.is_point_in_polygon(probes[j],face):probes.remove_at(j)
		if probes.is_empty():break
	check(probes.is_empty(),"Site bed covers the camera fringe on %s, missing %s"%[app.game.map.title,probes])

func _pick_check():
	const Depot=preload("res://src/depots.gd")
	var keep:Dictionary=app.game.towers[0]
	var test:=keep.duplicate()
	app.game.towers[0]=test
	var p:Vector2=Map.screen(Vector2(test.x,test.z))+app.layer.position
	for key in app.game.TYPES:
		test.type=key
		for variant in 5:
			test.level=1 if variant==0 else 2 if variant%2 else 3
			test.branch=0 if variant<3 else 1
			var roof:=Map.lift(Depot.height(key,test.level,test.branch)*Map.tower_scale())
			check(roof.y>0. and app.tower_at_pixel(p-roof)==test.id and app.tower_at_pixel(p)==test.id,"Refit is selectable at base and highest point")
	app.game.towers[0]=keep

func _salvage_check():
	# Aim at the two ends of an overturned Bowser, with the pointer
	# projected from vehicle space, independent of the HUD's 22 px disc.
	var lens:Surveyor=app.surveyor
	var w:Dictionary=app.game.wrecks.back()
	var keep:=w.duplicate()
	for index in Map.TILTS.size():
		lens.tilt(index,true)
		for zoom in [1.,Surveyor.PLAY_ZOOM,3.]:
			lens.goto(Vector2.ZERO,zoom)
			for i in 12:lens.advance(.15)
			for yaw:float in [0.,PI*.5,1.93]:
				w.merge({"x":0.,"z":0.,"angle":yaw,"height":.65,"incline":.145},true)
				var pose:=Basis.from_euler(Vector3(0.,-yaw,.145))
				var mid:Vector2=Map.actor(w)+app.layer.position
				for sign_x:float in [-1.,1.]:
					var tip:=pose*Vector3(sign_x*.72,0.,0.)
					var aim:=mid+Vector2(tip.x,tip.z)*Map.pixels()-Map.lift(.31+tip.y)
					check(app.wreck_at(aim)==w,"Hull is clickable beyond the receipt")
				check(app.wreck_at(mid+Vector2(-15,18))==w,"Full brass value scale is clickable")
				check(app.wreck_at(mid-Map.lift(.31)+Vector2(1.33,1.33)*Map.pixels()).is_empty(),"Road beyond the load is not clickable")
	lens.tilt(0,true)
	w.merge(keep,true)
	lens.goto(Vector2(999,999),3.)
	settle()

func _window_check():
	# Send real window pixels through the viewport, including both HUD bars
	# in the previously letterboxed space. A direct _input call skips this.
	for size in [Vector2i(1920,1080),Vector2i(3456,2168),Vector2i(1920,1200),Vector2i(1280,720)]:
		root.size=size
		for i in 2:await process_frame
		app._process(0.)
		await process_frame
		check(app.rigs.size==size, "Native map after resize "+str(size))
		for zoom in [1.65,1.]:
			var point:Vector2=app.game.map.start_site
			app.surveyor.goto(point,zoom)
			settle()
			var model:=Map.stage(Vector3(point.x,0.,point.y))
			var pixel:Vector2=app.rigs.stage_camera.unproject_position(model)
			var actual:=root.get_final_transform()*Map.screen(point)
			check(pixel.distance_to(actual)<.1,"Physical projection agrees with map at "+str(size))
			var mouse:=InputEventMouseMotion.new()
			mouse.position=pixel
			mouse.global_position=pixel
			root.push_input(mouse)
			check(Map.ground(app.cursor).distance_to(point)<.01,"Pointer finds placement site at "+str(size))
		for id in ["pause","repeater"]:
			var centre:Vector2=app.overlay.controls[id].get_center()
			var click:=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=root.get_final_transform()*centre
			click.global_position=click.position
			for down in [true,false]:
				click.pressed=down
				root.push_input(click)
			if id=="pause":
				check(app.modal=="pause","Pause at physical top edge")
				app.action("resume")
			else:
				check(app.chosen=="repeater","Crew at physical bottom edge")
				app.cancel()
			await process_frame

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	app.set_process(false)
	app.sound.mute(true)
	app.new_run()
	app.tutor.finish()
	app._process(0)
	await process_frame
	var lens:Surveyor=app.surveyor
	check(lens.zoom==1.,"First visit opens at Fit")
	_pick_check()
	await _window_check()
	key(KEY_HOME)
	settle()
	var p:=Vector2(432,288)
	var point:=Map.ground(p)
	button(p,MOUSE_BUTTON_WHEEL_UP)
	app._process(.02)
	check(lens.zoom>1. and lens.zoom<1.2 and Map.screen(point).distance_to(p)<.01,"Zoom eases around the cursor")
	# Change the pointer while the old zoom is still catching up.
	var other:=Vector2(905,376)
	var held:=Map.ground(other)
	button(other,MOUSE_BUTTON_WHEEL_UP)
	settle()
	check(Map.screen(held).distance_to(other)<.01,"Rapid wheel turns preserve the newly pointed ground")
	lens.goto(Vector2(4,0),lens.zoom)
	app._process(.02)
	var grab:=Map.ground(p)
	button(p,MOUSE_BUTTON_MIDDLE)
	settle()
	check(Map.screen(grab).distance_to(p)<.01,"Grabbing the map arrests a previous camera move")
	button(p,MOUSE_BUTTON_MIDDLE,false)
	key(KEY_HOME)
	settle()
	var crew:Rect2=app.overlay.controls.sweep
	button(crew.get_center(),MOUSE_BUTTON_WHEEL_UP)
	settle()
	check(lens.zoom==1.,"Wheel over the crew button cannot move the camera")
	button(p,MOUSE_BUTTON_WHEEL_UP)
	app._process(.02)
	var gesture:=InputEventMagnifyGesture.new()
	gesture.factor=1.75
	gesture.position=p
	app._input(gesture)
	settle()
	check(is_equal_approx(lens.zoom,2.1) and Map.screen(point).distance_to(p)<.01,"Trackpad pinch anchors ground")
	check(is_equal_approx(app.rigs.stage_camera.size,1280./Map.pixels().x) and app.rigs.plate==null,"True orthographic camera, no stale plate")
	var scroll:=InputEventPanGesture.new()
	scroll.delta=Vector2(1,-2)
	scroll.position=p
	app._input(scroll)
	settle()
	check(Map.screen(point).distance_to(p+Vector2(-24,48))<.01,"Two-finger scroll pans")
	key(KEY_RIGHT)
	app._process(.05)
	app.action("pause")
	var paused:=lens.offset
	key(KEY_RIGHT,false)
	button(p,MOUSE_BUTTON_WHEEL_UP)
	app.action("resume")
	settle()
	check(lens.offset==paused,"Pause clears held directions and ignores zoom")
	var card:Vector2=app.overlay.controls.repeater.get_center()
	button(card,MOUSE_BUTTON_LEFT)
	check(app.dragging,"Arm a build drag")
	var before:int=app.game.towers.size()
	app._process(0.)
	for tick in 2:await process_frame
	check(not app.ground.sites.spots.is_empty(),"Survey visible on pickup before leaving the dock")
	var lost:=InputEventMouseMotion.new()
	for plot in app.ground.sites.spots:
		var pixel:=Map.screen(plot)
		if app.on_board(pixel):
			lost.position=pixel
			break
	check(app.on_board(lost.position),"Return over a real open site")
	lost.button_mask=MOUSE_BUTTON_MASK_LEFT
	app._input(lost)
	check(app.dragging,"Held mouse continues a placement drag")
	lost.button_mask=0
	app._input(lost)
	button(lost.position,MOUSE_BUTTON_LEFT,false)
	check(not app.dragging and app.chosen=="repeater" and app.game.towers.size()==before,"Returning with no held mouse cannot complete a stale card drag")
	app.cancel()
	button(card,MOUSE_BUTTON_LEFT)
	button(p,MOUSE_BUTTON_MIDDLE)
	var motion:=InputEventMouseMotion.new()
	motion.button_mask=MOUSE_BUTTON_MASK_MIDDLE
	motion.position=p+Vector2(72,12)
	app._input(motion)
	button(motion.position,MOUSE_BUTTON_MIDDLE,false)
	button(motion.position,MOUSE_BUTTON_LEFT,false)
	settle()
	check(app.game.towers.size()==before and not app.dragging and lens.offset.distance_to(paused+Vector2(72,12))<.01,"Middle drag cancels card release and translates camera")
	button(p,MOUSE_BUTTON_MIDDLE)
	motion.button_mask=0
	app._input(motion)
	check(not lens.panning,"Recover when a release outside the window was lost")
	button(p,MOUSE_BUTTON_MIDDLE,false)
	lens.goto(Vector2(999,999),9.)
	settle()
	check(lens.zoom==Surveyor.MAX_ZOOM and Map.screen((Surveyor.FRAME-Map.ORIGIN)/Map.FIT_SCALE).distance_to(Surveyor.FRAME)<.01,"Zoom and pan bounds")
	var wreck:Dictionary=app.game._make_enemy(app.game.convoy.h,1)
	app.game._kill(wreck)
	var w:Dictionary=app.game.wrecks.back()
	_salvage_check()
	w.x=Map.ground(Vector2(-2,370)).x
	w.z=Map.ground(Vector2(-2,370)).y
	check(app.wreck_at(Vector2(1,370)).is_empty(),"No clicking through screen edge for hidden salvage")
	var covered:=Vector2(crew.get_center().x,crew.end.y-6.)
	w.x=Map.ground(covered).x
	w.z=Map.ground(covered).y
	check(app.wreck_at(covered+Vector2(0,10)).is_empty(),"No salvage through a covered control")
	w.x=Map.ground(Vector2(-2,370)).x
	w.z=Map.ground(Vector2(-2,370)).y
	w.owner=999
	var boss:Dictionary=app.game._make_enemy(app.game.convoy.h,1)
	boss.type="boss"
	boss.x=-12.
	boss.z=0.
	var rig:Dictionary=app.game._make_enemy(app.game.convoy.h,1)
	rig.distance=app.game.map.distances.back()-.1
	rig.x=-10.
	app.effects.append({"kind":"leak","x":-12.,"z":-2.})
	app.navigation.refresh()
	var seen:=[]
	for cue in app.navigation.calls:
		seen.append(cue.title)
		if cue.title=="HOOK":
			var control:Vector2=cue.rect.get_center()
			button(control,MOUSE_BUTTON_LEFT)
			button(control,MOUSE_BUTTON_LEFT,false)
	check(seen.has("BOSS") and seen.has("LEAK") and seen.has("DEPOT") and seen.has("HOOK"),"Separate boss, imminent leak, actual leak and disputed load cues")
	check(app.game.towers.size()==before and app.game.wrecks.size()==1 and lens.target_offset!=lens.offset,"Edge cue focuses without buying or selling")
	app.effects.clear()
	app.game.enemies.clear()
	app.game.wrecks.clear()
	key(KEY_HOME)
	settle()
	check(Map.magnification==1. and Map.translation==Vector2.ZERO and not app.navigation.calls,"Home restores full field")
	app.cancel()
	lens.goto(app.game.map.sites[2],1.8)
	settle()
	button(card,MOUSE_BUTTON_LEFT)
	var drop:Vector2=Map.screen(app.game.map.sites[2])
	button(drop,MOUSE_BUTTON_WHEEL_UP)
	app.prefs.shake=true
	app.kick_age=0.
	app._process(.015)
	check(app.layer.position.y==3,"Simulate a real kick during the drag")
	check(app.dragging and lens.zoom!=lens.target_zoom and Map.screen(app.game.map.sites[2]).distance_to(drop)<.1,"Wheel keeps the live drag over its chosen ground while easing")
	button(drop+app.layer.position,MOUSE_BUTTON_LEFT,false)
	var placed:Dictionary=app.game.towers.back()
	check(app.game.towers.size()==before+1 and Vector2(placed.x,placed.z).distance_to(app.game.map.sites[2])<.01,"Card drop uses transformed position even mid-recoil")
	app.action("pause")
	app._update_pref("graphics0")
	app._process(.1)
	check(app.rigs.plate==null and is_equal_approx(app.rigs.stage_camera.size,1280./Map.pixels().x),"Changing presets while paused and zoomed cannot restore a stale stage")
	app.action("resume")
	app.navigation.calls.append({"rect":Rect2(400,300,55,24)})
	app.prefs.zoom=165
	app.new_run()
	check(app.navigation.calls.is_empty(),"New runs cannot inherit a previous edge target even before redraw")
	check(Map.magnification==Surveyor.PLAY_ZOOM and Map.translation==app.rigs.play_offset,"New runs reset to the local play view")
	for stop in Map.MAPS.size():
		app.prefs.zoom=165
		app.new_run(false,[stop,1,0])
		app.tutor.finish()
		app.prefs.scale=[90,100,115,100][stop]
		app._process(0.)
		check(is_equal_approx(Map.magnification,Surveyor.PLAY_ZOOM),"Local play camera")
		_pitch_check()
		var home:Vector2=app.surveyor.offset
		var starter:=Map.screen(app.game.map.start_site)
		var cue:=Map.screen(app.tutor.first_site(app.game.map))
		var field:=Rect2(16,82,1248,536)
		check(field.has_point(starter) and field.has_point(cue),"Visible starter and training target on stop "+str(stop))
		var hardware:Rect2=app.navigation._frame
		button(hardware.get_center(),MOUSE_BUTTON_LEFT)
		settle()
		check(app.surveyor.zoom==1.,"Percent opens the full map")
		_pitch_check()
		_fringe_check()
		button(hardware.get_center(),MOUSE_BUTTON_LEFT)
		settle()
		check(app.surveyor.offset==home and Map.magnification==Surveyor.PLAY_ZOOM,"Click again for the same site")
		key(KEY_HOME)
		settle()
		button(hardware.end-Vector2(10,10),MOUSE_BUTTON_LEFT)
		settle()
		check(is_equal_approx(Map.magnification,1.25),"Zoom widget at UI scale "+str(app.prefs.scale))
		var watch:Vector2=app.game.map.road[app.game.map.road.size()/2]
		lens.goto(watch,2.2)
		settle()
		var projected:Vector2=app.rigs.stage_camera.unproject_position(Map.stage(Vector3(watch.x,0.,watch.y)))
		var canvas:=projected*Surveyor.FRAME/Vector2(app.rigs.size)
		check(canvas.distance_to(Map.screen(watch))<.1 and Map.ground(canvas).distance_to(watch)<.01,"Match camera and map projection at stop "+str(stop))
		button(hardware.get_center(),MOUSE_BUTTON_LEFT)
		settle()
		check(Map.magnification==1. and (app.rigs.sun.shadow_enabled or app.rigs.plate!=null),"Widget fits and restores the appropriate stage")
	# The Works is the last stop. Put two loads on different levels of
	# the same crossing, then inspect the upper one at maximum zoom.
	var g=app.game
	# This part of the approach projects under the forward lip of the deck.
	for index in [317,117]:
		var cab:Dictionary=g._make_enemy(g.convoy.h,1)
		cab.distance=g.map.distances[index]
		g._position(cab)
		g._kill(cab)
	var upper:Dictionary=g.wrecks[0]
	var lower:Dictionary=g.wrecks[1]
	var crossing:=Vector2(upper.x,upper.z)
	var between:=Map.actor(upper).lerp(Map.actor(lower),.45)
	check(between.distance_to(Map.actor(lower))<22. and between.distance_to(Map.actor(upper))<22.,"Test both deck and approach hit circles")
	check(app.wreck_at(between)==upper,"Overlapping circles select the closest deck")
	check(app.wreck_at(Map.actor(upper).lerp(Map.actor(lower),.55))==lower,"A click nearer the approach collects the lower wreck")
	lens.goto(crossing,3.)
	settle()
	_pitch_check()
	var deck:Vector2=app.rigs.stage_camera.unproject_position(Vector3(crossing.x,upper.height,crossing.y))
	check(Map.actor(upper).distance_to(deck*Surveyor.FRAME/Vector2(app.rigs.size))<.1,"Deck height follows the camera")
	button(Map.actor(upper),MOUSE_BUTTON_LEFT)
	check(g.wrecks.size()==1 and g.wrecks.front()==lower,"Deck salvage leaves the lower bank intact")
	# Let the last pickup voice leave the mixer before retiring the scene.
	app.sound.mute(true)
	await create_timer(.3).timeout
	app.queue_free()
	await process_frame
	await process_frame
	print("Camera controls: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
